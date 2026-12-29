import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';

import '../models/word_entry.dart';
import 'curated_vocabulary.dart';

class OfflineDictionary {
  OfflineDictionary({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final Map<String, Map<String, dynamic>> _shards = {};

  Future<Map<String, dynamic>> _loadShard(String letter) async {
    final key = letter.toLowerCase();
    if (!RegExp(r'^[a-z]$').hasMatch(key)) return const {};
    final existing = _shards[key];
    if (existing != null) return existing;
    try {
      final data = await _bundle.load('assets/data/dict/$key.json');
      final raw = utf8.decode(Uint8List.sublistView(data));
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        _shards[key] = decoded;
        return decoded;
      }
    } catch (_) {
      // Asset bundle may be absent in minimal unit tests; curated words still apply.
    }
    _shards[key] = const {};
    return const {};
  }

  Future<WordEntry?> lookup(String query) async {
    final word = query.trim().toLowerCase();
    if (word.isEmpty) return null;

    final curated = curatedVocabulary[word];
    final shard = await _loadShard(word[0]);
    final raw = shard[word];

    if (curated != null && raw is Map<String, dynamic>) {
      final wordsetEntry = WordEntry.fromCompactJson(word, raw);
      return _mergeEntries(curated, wordsetEntry);
    }
    if (curated != null) return curated;
    if (raw is Map<String, dynamic>) {
      return WordEntry.fromCompactJson(word, raw);
    }
    return null;
  }

  WordEntry _mergeEntries(WordEntry primary, WordEntry secondary) {
    final seenPos = primary.meanings
        .map((m) => m.partOfSpeech.toLowerCase())
        .toSet();
    final extraMeanings = secondary.meanings
        .where((m) => !seenPos.contains(m.partOfSpeech.toLowerCase()))
        .toList();
    return primary.copyWith(
      meanings: [...primary.meanings, ...extraMeanings],
      extraSynonyms: {...primary.synonyms, ...secondary.synonyms}.toList(),
      isOffline: true,
    );
  }

  Future<List<String>> prefixSuggestions(String query, {int limit = 8}) async {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return const [];

    final exactPrefix = <String>[];
    final contains = <String>[];

    for (final word in curatedVocabulary.keys) {
      if (word.startsWith(normalized)) {
        exactPrefix.add(word);
      } else if (word.contains(normalized)) {
        contains.add(word);
      }
    }

    final shard = await _loadShard(normalized[0]);
    for (final word in shard.keys) {
      if (word.startsWith(normalized)) {
        exactPrefix.add(word);
        if (exactPrefix.length >= limit * 3) break;
      }
    }

    exactPrefix.sort((a, b) => a.length.compareTo(b.length));
    return <String>{...exactPrefix, ...contains}.take(limit).toList();
  }

  Future<List<String>> spellingSuggestions(
    String query, {
    int limit = 6,
  }) async {
    final normalized = query.trim().toLowerCase();
    if (normalized.length < 2) return const [];

    final candidates = <String>{...curatedVocabulary.keys};
    final shard = await _loadShard(normalized[0]);
    candidates.addAll(shard.keys);

    // Also include phonetic-neighbor first letters for common typos (f/ph, c/k/s, etc.).
    const neighborMap = <String, List<String>>{
      'f': ['p'],
      'p': ['f'],
      'k': ['c', 'q'],
      'c': ['k', 's'],
      's': ['c', 'z'],
      'z': ['s'],
      'j': ['g'],
      'g': ['j'],
      'e': ['a', 'i'],
      'a': ['e'],
      'i': ['e', 'y'],
      'w': ['v'],
      'v': ['w'],
    };
    for (final alt in neighborMap[normalized[0]] ?? const <String>[]) {
      final altShard = await _loadShard(alt);
      candidates.addAll(altShard.keys);
    }

    final maxDist = normalized.length <= 4
        ? 1
        : normalized.length <= 8
        ? 2
        : 3;

    final scored = <({String word, int dist})>[];
    for (final candidate in candidates) {
      if ((candidate.length - normalized.length).abs() > maxDist) continue;
      if (candidate.contains(' ') || candidate.contains('-')) continue;
      final dist = _levenshtein(normalized, candidate, maxDist);
      if (dist <= maxDist) {
        scored.add((word: candidate, dist: dist));
      }
    }

    scored.sort((a, b) {
      final byDist = a.dist.compareTo(b.dist);
      if (byDist != 0) return byDist;
      final aPrefix = a.word.startsWith(normalized[0]) ? 0 : 1;
      final bPrefix = b.word.startsWith(normalized[0]) ? 0 : 1;
      if (aPrefix != bPrefix) return aPrefix.compareTo(bPrefix);
      return a.word.length.compareTo(b.word.length);
    });

    return scored.map((e) => e.word).take(limit).toList();
  }

  static int _levenshtein(String a, String b, int limit) {
    final n = a.length;
    final m = b.length;
    if ((n - m).abs() > limit) return limit + 1;
    var prev = List<int>.generate(m + 1, (j) => j);
    var curr = List<int>.filled(m + 1, 0);
    for (var i = 1; i <= n; i++) {
      curr[0] = i;
      var rowMin = curr[0];
      final ca = a.codeUnitAt(i - 1);
      for (var j = 1; j <= m; j++) {
        final cost = ca == b.codeUnitAt(j - 1) ? 0 : 1;
        final val = math.min(
          math.min(curr[j - 1] + 1, prev[j] + 1),
          prev[j - 1] + cost,
        );
        curr[j] = val;
        if (val < rowMin) rowMin = val;
      }
      if (rowMin > limit) return limit + 1;
      final tmp = prev;
      prev = curr;
      curr = tmp;
    }
    return prev[m];
  }
}
