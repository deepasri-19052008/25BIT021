import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../data/local_word_store.dart';
import '../data/offline_dictionary.dart';
import '../models/word_entry.dart';

class DictionaryNotFoundException implements Exception {
  const DictionaryNotFoundException(this.word);

  final String word;
}

class DictionaryNetworkException implements Exception {
  const DictionaryNetworkException(this.message);

  final String message;
}

class DictionaryService {
  DictionaryService({
    required this.store,
    http.Client? client,
    OfflineDictionary? offlineDictionary,
  })  : _client = client ?? http.Client(),
        _offline = offlineDictionary ?? OfflineDictionary();

  final LocalWordStore store;
  final http.Client _client;
  final OfflineDictionary _offline;

  Future<WordEntry> lookup(String query) async {
    final word = query.trim().toLowerCase();
    if (word.isEmpty) {
      throw const DictionaryNotFoundException('');
    }

    final uri = Uri.parse(
      'https://api.dictionaryapi.dev/api/v2/entries/en/${Uri.encodeComponent(word)}',
    );
    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 404) {
        final offline = await _offline.lookup(word);
        if (offline != null) {
          await store.cacheWord(offline);
          await store.addRecent(offline.word);
          return offline;
        }
        throw DictionaryNotFoundException(word);
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return await _cachedOrOfflineOrThrow(
          word,
          'The dictionary service returned ${response.statusCode}. Please try again.',
        );
      }

      final payload = jsonDecode(response.body) as List<dynamic>;
      if (payload.isEmpty || payload.first is! Map<String, dynamic>) {
        throw const FormatException(
          'The dictionary returned an invalid response.',
        );
      }
      var entry = WordEntry.fromJsonList(payload);
      entry = await _enrichWithOffline(entry);
      await store.cacheWord(entry);
      await store.addRecent(entry.word);
      return entry;
    } on DictionaryNotFoundException {
      rethrow;
    } on TimeoutException {
      return await _cachedOrOfflineOrThrow(
        word,
        'You appear to be offline. Connect to the internet and try again.',
      );
    } on http.ClientException {
      return await _cachedOrOfflineOrThrow(
        word,
        'You appear to be offline. Connect to the internet and try again.',
      );
    } on FormatException {
      return await _cachedOrOfflineOrThrow(
        word,
        'The dictionary response could not be read. Please try again.',
      );
    }
  }

  Future<WordEntry> _enrichWithOffline(WordEntry entry) async {
    final offline = await _offline.lookup(entry.word);
    if (offline == null) return entry;
    return entry.copyWith(
      phonetic: entry.phonetic ?? offline.phonetic,
      simpleExplanation: entry.simpleExplanation ?? offline.simpleExplanation,
      extraSynonyms: {...entry.synonyms, ...offline.synonyms}.toList(),
      extraAntonyms: {...entry.antonyms, ...offline.antonyms}.toList(),
    );
  }

  Future<WordEntry> _cachedOrOfflineOrThrow(
    String word,
    String errorMessage,
  ) async {
    final cached = store.cachedWord(word.toLowerCase());
    if (cached != null) return cached;
    final offline = await _offline.lookup(word);
    if (offline != null) {
      await store.addRecent(offline.word);
      return offline;
    }
    throw DictionaryNetworkException(errorMessage);
  }

  Future<List<String>> suggestions(String query) async {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return const [];
    final local = store.searchLocalWords(normalized, limit: 6);
    final offline = await _offline.prefixSuggestions(normalized, limit: 8);

    final uri = Uri.https('api.datamuse.com', '/words', {
      'sp': '$normalized*',
      'max': '6',
    });
    try {
      final remote = await _getSuggestions(uri);
      return <String>{...remote, ...local, ...offline}.take(8).toList();
    } on DictionaryNetworkException {
      final combined = <String>{...local, ...offline}.take(8).toList();
      if (combined.isNotEmpty) return combined;
      rethrow;
    }
  }

  Future<List<String>> spellingSuggestions(String query) async {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return const [];
    final offline = await _offline.spellingSuggestions(normalized, limit: 6);
    final uri = Uri.https('api.datamuse.com', '/words', {
      'sp': normalized,
      'max': '6',
    });
    try {
      final remote = await _getSuggestions(uri);
      return <String>{...remote, ...offline}.take(6).toList();
    } on DictionaryNetworkException {
      if (offline.isNotEmpty) return offline;
      rethrow;
    }
  }

  /// Fetches additional synonyms and antonyms from Datamuse when online.
  /// Returns empty lists on offline/error so UI stays responsive.
  Future<({List<String> synonyms, List<String> antonyms})> fetchRelatedWords(
    String word,
  ) async {
    final normalized = word.trim().toLowerCase();
    if (normalized.isEmpty) {
      return (synonyms: const <String>[], antonyms: const <String>[]);
    }
    try {
      final results = await Future.wait([
        _getSuggestions(
          Uri.https('api.datamuse.com', '/words', {
            'rel_syn': normalized,
            'max': '6',
          }),
        ),
        _getSuggestions(
          Uri.https('api.datamuse.com', '/words', {
            'rel_ant': normalized,
            'max': '6',
          }),
        ),
      ]);
      return (synonyms: results[0], antonyms: results[1]);
    } catch (_) {
      return (synonyms: const <String>[], antonyms: const <String>[]);
    }
  }

  Future<List<String>> _getSuggestions(Uri uri) async {
    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 6));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw DictionaryNetworkException(
          'Suggestions are temporarily unavailable (${response.statusCode}).',
        );
      }
      final payload = jsonDecode(response.body) as List<dynamic>;
      return payload
          .whereType<Map<String, dynamic>>()
          .where((item) => !item.containsKey('meanings'))
          .map((item) => item['word'] as String?)
          .whereType<String>()
          .toList();
    } on TimeoutException {
      throw const DictionaryNetworkException(
        'Suggestions timed out. Check your connection.',
      );
    } on http.ClientException {
      throw const DictionaryNetworkException(
        'Suggestions are unavailable. Check your connection.',
      );
    } on FormatException {
      throw const DictionaryNetworkException('Suggestions could not be read.');
    }
  }

  void close() => _client.close();
}
