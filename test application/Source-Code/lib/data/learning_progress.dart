import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ActivityEntry {
  const ActivityEntry({
    required this.kind,
    required this.title,
    required this.detail,
    required this.timestamp,
  });

  final String kind;
  final String title;
  final String detail;
  final int timestamp;

  DateTime get date => DateTime.fromMillisecondsSinceEpoch(timestamp);

  Map<String, dynamic> toJson() => {
    'kind': kind,
    'title': title,
    'detail': detail,
    'timestamp': timestamp,
  };

  factory ActivityEntry.fromJson(Map<String, dynamic> json) => ActivityEntry(
    kind: json['kind'] as String? ?? 'activity',
    title: json['title'] as String? ?? 'Practice',
    detail: json['detail'] as String? ?? '',
    timestamp: json['timestamp'] as int? ?? 0,
  );
}

class Achievement {
  const Achievement({
    required this.title,
    required this.description,
    required this.icon,
    required this.unlocked,
  });

  final String title;
  final String description;
  final IconData icon;
  final bool unlocked;
}

class LearningProgressStore {
  LearningProgressStore([this._preferences]);

  final SharedPreferences? _preferences;
  final Map<String, int> _intMemory = {};
  final Map<String, String> _stringMemory = {};
  Future<void> _pendingWrites = Future.value();

  static Future<LearningProgressStore> create() async =>
      LearningProgressStore(await SharedPreferences.getInstance());

  static const _lookupsKey = 'progress_lookups';
  static const _quizzesKey = 'progress_quizzes';
  static const _bestQuizKey = 'progress_best_quiz';
  static const _practiceKey = 'progress_practice';
  static const _activeDaysKey = 'progress_active_days';
  static const _lastActiveKey = 'progress_last_active';
  static const _xpKey = 'progress_xp';
  static const _gamesKey = 'progress_games';
  static const _speakingKey = 'progress_speaking';
  static const _dailyGoalKey = 'progress_daily_goal';
  static const _todayLookupsKey = 'progress_today_lookups';
  static const _todayDateKey = 'progress_today_date';
  static const _masteredKey = 'progress_mastered_words';
  static const _activityDaysKey = 'progress_activity_days';
  static const _historyKey = 'progress_history';
  static const _bestGameKey = 'progress_best_game_score';

  int _getInt(String key) =>
      _preferences?.getInt(key) ?? _intMemory[key] ?? 0;

  Future<void> _setInt(String key, int value) async {
    if (_preferences == null) {
      _intMemory[key] = value;
    } else {
      await _preferences.setInt(key, value);
    }
  }

  String? _getString(String key) =>
      _preferences?.getString(key) ?? _stringMemory[key];

  Future<void> _setString(String key, String value) async {
    if (_preferences == null) {
      _stringMemory[key] = value;
    } else {
      await _preferences.setString(key, value);
    }
  }

  String? getString(String key) => _getString(key);
  Future<void> setString(String key, String value) => _setString(key, value);

  int get wordsLookedUp => _getInt(_lookupsKey);
  int get quizzesCompleted => _getInt(_quizzesKey);
  int get bestQuizPercent => _getInt(_bestQuizKey);
  int get practiceSessions => _getInt(_practiceKey);
  int get gamesCompleted => _getInt(_gamesKey);
  int get speakingSessions => _getInt(_speakingKey);
  int get xp => _getInt(_xpKey);
  int get bestGamePercent => _getInt(_bestGameKey);

  int get dailyGoal => _getInt(_dailyGoalKey) == 0 ? 5 : _getInt(_dailyGoalKey);

  Future<void> setDailyGoal(int goal) =>
      _enqueue(() => _setInt(_dailyGoalKey, goal.clamp(1, 50)));

  int get todayLookups {
    if (_getString(_todayDateKey) != _dayKey(DateTime.now())) return 0;
    return _getInt(_todayLookupsKey);
  }

  double get dailyGoalProgress =>
      (todayLookups / dailyGoal).clamp(0.0, 1.0);

  int get streakDays => _getInt(_activeDaysKey);

  List<String> get masteredWords {
    final raw = _getString(_masteredKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) return decoded.whereType<String>().toList();
    } catch (_) {}
    return const [];
  }

  List<String> get activityDays {
    final raw = _getString(_activityDaysKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) return decoded.whereType<String>().toList();
    } catch (_) {}
    return const [];
  }

  List<ActivityEntry> get history {
    final raw = _getString(_historyKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map(ActivityEntry.fromJson)
            .toList();
      }
    } catch (_) {}
    return const [];
  }

  List<Achievement> get achievements {
    final days = activityDays.length;
    return [
      Achievement(
        title: 'Word Explorer',
        description: 'Look up your first 5 words',
        icon: Icons.explore_outlined,
        unlocked: wordsLookedUp >= 5,
      ),
      Achievement(
        title: 'Collector',
        description: 'Master 5 vocabulary words',
        icon: Icons.bookmarks_outlined,
        unlocked: masteredWords.length >= 5,
      ),
      Achievement(
        title: 'Quiz Champion',
        description: 'Score 80% or higher in a quiz',
        icon: Icons.emoji_events_outlined,
        unlocked: bestQuizPercent >= 80,
      ),
      Achievement(
        title: 'Game Master',
        description: 'Complete 3 word games',
        icon: Icons.games_outlined,
        unlocked: gamesCompleted >= 3,
      ),
      Achievement(
        title: 'On a Roll',
        description: 'Reach a 3-day learning streak',
        icon: Icons.local_fire_department_outlined,
        unlocked: streakDays >= 3,
      ),
      Achievement(
        title: 'Find Your Voice',
        description: 'Finish 2 speaking sessions',
        icon: Icons.mic_none,
        unlocked: speakingSessions >= 2,
      ),
      Achievement(
        title: 'Conversation Pro',
        description: 'Complete 3 conversations',
        icon: Icons.forum_outlined,
        unlocked: practiceSessions >= 3,
      ),
      Achievement(
        title: 'Dedicated Learner',
        description: 'Be active on 7 different days',
        icon: Icons.calendar_today_outlined,
        unlocked: days >= 7,
      ),
    ];
  }

  int get level => (xp ~/ 150) + 1;
  int get xpIntoLevel => xp % 150;

  Future<void> _enqueue(Future<void> Function() action) {
    final next = _pendingWrites.then((_) => action());
    _pendingWrites = next.catchError((Object _) {});
    return next;
  }

  Future<void> _addXp(int amount) async =>
      _setInt(_xpKey, _getInt(_xpKey) + amount);

  Future<void> _addHistory({
    required String kind,
    required String title,
    required String detail,
  }) async {
    final items = [
      ActivityEntry(
        kind: kind,
        title: title,
        detail: detail,
        timestamp: DateTime.now().millisecondsSinceEpoch,
      ),
      ...history,
    ].take(30).toList();
    await _setString(
      _historyKey,
      jsonEncode(items.map((item) => item.toJson()).toList()),
    );
  }

  Future<void> markMastered(String word) => _enqueue(() async {
    final normalized = word.trim().toLowerCase();
    if (normalized.isEmpty || masteredWords.contains(normalized)) return;
    final updated = [normalized, ...masteredWords].take(400).toList();
    await _setString(_masteredKey, jsonEncode(updated));
    await _addXp(10);
    await _touch(const []);
  });

  Future<void> recordLookup([String? word]) => _enqueue(() async {
    await _setInt(_lookupsKey, wordsLookedUp + 1);
    await _addXp(5);
    final today = _dayKey(DateTime.now());
    if (_getString(_todayDateKey) != today) {
      await _setString(_todayDateKey, today);
      await _setInt(_todayLookupsKey, 1);
    } else {
      await _setInt(_todayLookupsKey, todayLookups + 1);
    }
    if (word != null && word.trim().isNotEmpty) {
      await _addHistory(
        kind: 'lookup',
        title: 'Looked up ${word.trim()}',
        detail: 'Expanded your vocabulary',
      );
    }
    await _touch(const []);
  });

  Future<void> recordQuiz(int correct, int total) => _enqueue(() async {
        final percent = total == 0 ? 0 : (correct * 100 ~/ total);
        await _setInt(_quizzesKey, quizzesCompleted + 1);
        if (percent > bestQuizPercent) {
          await _setInt(_bestQuizKey, percent);
        }
        await _addXp(correct * 10 + 15);
        await _addHistory(
          kind: 'quiz',
          title: 'Quiz: $correct/$total correct',
          detail: '$percent% score',
        );
        await _touch(const []);
      });

  Future<void> recordGame(String mode, int correct, int total) =>
      _enqueue(() async {
        final percent = total == 0 ? 0 : (correct * 100 ~/ total);
        await _setInt(_gamesKey, gamesCompleted + 1);
        if (percent > bestGamePercent) {
          await _setInt(_bestGameKey, percent);
        }
        await _addXp(correct * 8 + 10);
        await _addHistory(
          kind: 'game',
          title: '$mode: $correct/$total',
          detail: '$percent% accuracy',
        );
        await _touch(const []);
      });

  Future<void> recordSpeaking(double accuracy) =>
      _enqueue(() async {
        await _setInt(_speakingKey, speakingSessions + 1);
        await _addXp((accuracy * 30).round() + 10);
        await _addHistory(
          kind: 'speaking',
          title: 'Speaking practice',
          detail: '${(accuracy * 100).round()}% word match',
        );
        await _touch(const []);
      });

  Future<void> recordPractice([String? title]) =>
      _enqueue(() async {
        await _setInt(_practiceKey, practiceSessions + 1);
        await _addXp(20);
        await _addHistory(
          kind: 'conversation',
          title: 'Conversation practice',
          detail: title ?? 'Completed a dialogue',
        );
        await _touch(const []);
      });

  Future<void> _touch(List<String> counters) async {
    for (final key in counters) {
      await _setInt(key, _getInt(key) + 1);
    }
    final now = DateTime.now();
    final today = _dayKey(now);
    final last = _getString(_lastActiveKey);
    if (last != today) {
      final yesterday = _dayKey(now.subtract(const Duration(days: 1)));
      final current = _getInt(_activeDaysKey);
      final streak = last == yesterday && current > 0 ? current + 1 : 1;
      await _setInt(_activeDaysKey, streak);
      await _setString(_lastActiveKey, today);
      final days = {...activityDays, today}.toList()..sort();
      await _setString(
        _activityDaysKey,
        jsonEncode(days.take(90).toList()),
      );
    }
  }

  static String _dayKey(DateTime date) =>
      '${date.year}-${date.month}-${date.day}';
}
