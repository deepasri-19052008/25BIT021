import 'package:shared_preferences/shared_preferences.dart';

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

  int get wordsLookedUp => _getInt(_lookupsKey);

  int get quizzesCompleted => _getInt(_quizzesKey);

  int get bestQuizPercent => _getInt(_bestQuizKey);

  int get practiceSessions => _getInt(_practiceKey);

  int get streakDays => _getInt(_activeDaysKey) == 0 ? 1 : _getInt(_activeDaysKey);

  Future<void> _enqueue(Future<void> Function() action) {
    final next = _pendingWrites.then((_) => action());
    _pendingWrites = next.catchError((Object _) {});
    return next;
  }

  Future<void> recordLookup() =>
      _enqueue(() => _touch(const [_lookupsKey]));

  Future<void> recordQuiz(int correct, int total) => _enqueue(() async {
        final percent = total == 0 ? 0 : (correct * 100 ~/ total);
        await _setInt(_quizzesKey, quizzesCompleted + 1);
        if (percent > bestQuizPercent) {
          await _setInt(_bestQuizKey, percent);
        }
        await _touch(const []);
      });

  Future<void> recordPractice() =>
      _enqueue(() => _touch(const [_practiceKey]));

  Future<void> _touch(List<String> counters) async {
    for (final key in counters) {
      await _setInt(key, _getInt(key) + 1);
    }
    final today = _dayKey(DateTime.now());
    final last = _getString(_lastActiveKey);
    if (last != today) {
      final yesterday = _dayKey(
        DateTime.now().subtract(const Duration(days: 1)),
      );
      final streak = last == yesterday ? streakDays + 1 : 1;
      await _setInt(_activeDaysKey, streak);
      await _setString(_lastActiveKey, today);
    }
  }

  static String _dayKey(DateTime date) =>
      '${date.year}-${date.month}-${date.day}';
}
