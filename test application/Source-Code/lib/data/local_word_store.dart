import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_profile.dart';
import '../models/word_entry.dart';

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

class LocalWordStore {
  LocalWordStore(this._preferences);

  final SharedPreferences _preferences;

  static Future<LocalWordStore> create() async =>
      LocalWordStore(await SharedPreferences.getInstance());

  List<String> get recentWords =>
      _preferences.getStringList('recent_words') ?? const [];

  List<String> searchLocalWords(String query, {int limit = 6}) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return const [];
    final cached = _preferences.getStringList('cached_words') ?? const [];
    final favoriteWords = favorites.map((entry) => entry.word.toLowerCase());
    final all = <String>{...recentWords, ...favoriteWords, ...cached};
    final prefixMatches = <String>[];
    final containsMatches = <String>[];
    for (final word in all) {
      if (word.startsWith(normalized)) {
        prefixMatches.add(word);
      } else if (word.contains(normalized)) {
        containsMatches.add(word);
      }
    }
    return [...prefixMatches, ...containsMatches].take(limit).toList();
  }

  bool get isDarkMode => _preferences.getBool('dark_mode') ?? false;

  Future<void> setDarkMode(bool enabled) =>
      _preferences.setBool('dark_mode', enabled);

  List<WordEntry> get favorites {
    final stored = _preferences.getStringList('favorite_words') ?? const [];
    return stored
        .map(
          (value) => WordEntry.fromCacheJson(
            jsonDecode(value) as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  List<WordEntry> get cachedEntries {
    final words = _preferences.getStringList('cached_words') ?? const [];
    final entries = <WordEntry>[];
    for (final word in words) {
      final entry = cachedWord(word);
      if (entry != null) entries.add(entry);
    }
    return entries;
  }

  WordEntry? cachedWord(String word) {
    final cache = _preferences.getString('word_cache_${word.toLowerCase()}');
    if (cache == null) return null;
    return WordEntry.fromCacheJson(jsonDecode(cache) as Map<String, dynamic>);
  }

  Future<void> cacheWord(WordEntry entry) async {
    final word = entry.word.toLowerCase();
    final words = _preferences.getStringList('cached_words') ?? const [];
    final updated = [word, ...words.where((item) => item != word)];
    for (final expired in updated.skip(120)) {
      await _preferences.remove('word_cache_$expired');
    }
    await _preferences.setStringList('cached_words', updated.take(120).toList());
    await _preferences.setString(
      'word_cache_$word',
      jsonEncode(entry.toJson()),
    );
  }

  Future<void> addRecent(String word) async {
    final normalized = word.trim().toLowerCase();
    if (normalized.isEmpty) return;
    final words = recentWords.where((item) => item != normalized).toList();
    await _preferences.setStringList(
      'recent_words',
      [normalized, ...words].take(20).toList(),
    );
  }

  Future<void> removeRecent(String word) async {
    final normalized = word.trim().toLowerCase();
    final updated = recentWords.where((item) => item != normalized).toList();
    await _preferences.setStringList('recent_words', updated);
  }

  Future<void> clearRecent() => _preferences.remove('recent_words');

  Future<void> toggleFavorite(WordEntry entry) async {
    final entries = favorites;
    if (isFavorite(entry.word)) {
      entries.removeWhere(
        (saved) => saved.word.toLowerCase() == entry.word.toLowerCase(),
      );
    } else {
      entries.insert(0, entry);
    }
    await _preferences.setStringList(
      'favorite_words',
      entries.map((word) => jsonEncode(word.toJson())).toList(),
    );
  }

  Future<void> removeFavorite(String word) async {
    final normalized = word.trim().toLowerCase();
    final entries = favorites
        .where((saved) => saved.word.toLowerCase() != normalized)
        .toList();
    await _preferences.setStringList(
      'favorite_words',
      entries.map((item) => jsonEncode(item.toJson())).toList(),
    );
  }

  bool isFavorite(String word) =>
      favorites.any((entry) => entry.word.toLowerCase() == word.toLowerCase());

  // Quiz progress storage
  Future<void> saveQuizScore(String topicTitle, int score, int total) async {
    final key = 'quiz_best_$topicTitle';
    final existing = _preferences.getInt(key) ?? -1;
    if (score > existing) {
      await _preferences.setInt(key, score);
    }
    await _preferences.setInt('quiz_total_$topicTitle', total);
  }

  int? bestQuizScore(String topicTitle) =>
      _preferences.getInt('quiz_best_$topicTitle');

  int get completedQuizzesCount => _preferences
      .getKeys()
      .where((key) => key.startsWith('quiz_best_'))
      .length;

  // Local authentication & learner profile
  UserProfile? get currentUser {
    final raw = _preferences.getString('current_user');
    if (raw == null) return null;
    try {
      final map = jsonDecode(raw);
      if (map is Map<String, dynamic>) return UserProfile.fromJson(map);
    } catch (_) {}
    return null;
  }

  bool get isSignedIn => currentUser != null;

  Map<String, dynamic> _readAccounts() {
    final raw = _preferences.getString('registered_accounts');
    if (raw == null) return {};
    try {
      final map = jsonDecode(raw);
      if (map is Map<String, dynamic>) return Map<String, dynamic>.from(map);
    } catch (_) {}
    return {};
  }

  static String _hashPassword(String email, String password) {
    // Deterministic local digest using FNV-1a style mixing so plain passwords are not stored.
    var hash = 0x811c9dc5;
    final input = '${email.toLowerCase()}:$password:wordiva';
    for (final unit in input.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }

  Future<UserProfile> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();
    if (cleanName.length < 2) {
      throw const AuthException('Please enter your full name.');
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(cleanEmail)) {
      throw const AuthException('Please enter a valid email address.');
    }
    if (password.length < 6) {
      throw const AuthException(
        'Password must be at least 6 characters long.',
      );
    }

    final accounts = _readAccounts();
    if (accounts.containsKey(cleanEmail)) {
      throw const AuthException(
        'An account with this email already exists. Try signing in.',
      );
    }

    accounts[cleanEmail] = {
      'name': cleanName,
      'email': cleanEmail,
      'passwordHash': _hashPassword(cleanEmail, password),
    };
    await _preferences.setString('registered_accounts', jsonEncode(accounts));

    final profile = UserProfile(name: cleanName, email: cleanEmail);
    await _preferences.setString('current_user', jsonEncode(profile.toJson()));
    return profile;
  }

  Future<UserProfile> signIn({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(cleanEmail)) {
      throw const AuthException('Please enter a valid email address.');
    }
    if (password.isEmpty) {
      throw const AuthException('Please enter your password.');
    }

    final accounts = _readAccounts();
    final record = accounts[cleanEmail];
    if (record is! Map<String, dynamic>) {
      throw const AuthException(
        'No account found for that email. Please sign up first.',
      );
    }
    final expectedHash = record['passwordHash'] as String?;
    if (expectedHash != _hashPassword(cleanEmail, password)) {
      throw const AuthException('Incorrect password. Please try again.');
    }

    final profile = UserProfile(
      name: record['name'] as String? ?? 'Learner',
      email: cleanEmail,
    );
    await _preferences.setString('current_user', jsonEncode(profile.toJson()));
    return profile;
  }

  Future<UserProfile> continueAsGuest() async {
    const profile = UserProfile(
      name: 'Guest Learner',
      email: 'guest@wordiva.local',
      isGuest: true,
    );
    await _preferences.setString('current_user', jsonEncode(profile.toJson()));
    return profile;
  }

  Future<void> signOut() => _preferences.remove('current_user');
}
