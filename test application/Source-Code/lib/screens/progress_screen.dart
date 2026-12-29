import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../data/learning_progress.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({
    required this.progress,
    required this.favoritesCount,
    super.key,
  });

  final LearningProgressStore progress;
  final int favoritesCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final unlocked = progress.achievements.where((a) => a.unlocked).length;
    final level = progress.level;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Text(
          'Your progress',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'Every lookup, game, and conversation moves you forward.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [scheme.primary, scheme.tertiary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.local_fire_department,
                        color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${progress.streakDays} day streak',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Level $level · ${progress.xp} total XP',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: progress.xpIntoLevel / 150,
                  minHeight: 8,
                  backgroundColor: Colors.white.withValues(alpha: 0.25),
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${progress.xpIntoLevel}/150 XP to level ${level + 1}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.88),
                ),
              ),
            ],
          ),
        ).animate().fade().slideY(begin: 0.05, end: 0),
        const SizedBox(height: 16),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.flag_outlined, color: scheme.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Daily goal: ${progress.todayLookups} of ${progress.dailyGoal} words',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (progress.dailyGoalProgress >= 1)
                      Icon(Icons.check_circle, color: scheme.primary),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: progress.dailyGoalProgress,
                    minHeight: 10,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Set your daily word goal',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                StatefulBuilder(
                  builder: (context, setState) => Wrap(
                    spacing: 8,
                    children: [3, 5, 10, 15]
                        .map(
                          (goal) => ChoiceChip(
                            label: Text('$goal words'),
                            selected: progress.dailyGoal == goal,
                            onSelected: (_) async {
                              await progress.setDailyGoal(goal);
                              if (context.mounted) setState(() {});
                            },
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text('Last 7 days', style: theme.textTheme.titleLarge),
        const SizedBox(height: 10),
        _WeekStrip(activeDays: progress.activityDays),
        const SizedBox(height: 20),
        Text('Milestones', style: theme.textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          '$unlocked of ${progress.achievements.length} unlocked',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final crossAxisCount = constraints.maxWidth >= 620 ? 2 : 1;
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: crossAxisCount == 2 ? 2.7 : 3.4,
              ),
              itemCount: progress.achievements.length,
              itemBuilder: (context, index) {
                final achievement = progress.achievements[index];
                return Card(
                  margin: EdgeInsets.zero,
                  color: achievement.unlocked
                      ? scheme.primaryContainer.withValues(alpha: 0.45)
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: achievement.unlocked
                              ? scheme.primary
                              : scheme.surfaceContainerHighest,
                          child: Icon(
                            achievement.icon,
                            size: 18,
                            color: achievement.unlocked
                                ? scheme.onPrimary
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                achievement.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                achievement.description,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          achievement.unlocked
                              ? Icons.check_circle
                              : Icons.lock_outline,
                          size: 18,
                          color: achievement.unlocked
                              ? scheme.primary
                              : scheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
        const SizedBox(height: 20),
        Text('Activity', style: theme.textTheme.titleLarge),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final items = [
              ('Words looked up', '${progress.wordsLookedUp}', Icons.menu_book_outlined),
              ('Saved words', '$favoritesCount', Icons.bookmarks_outlined),
              ('Mastered words', '${progress.masteredWords.length}', Icons.verified_outlined),
              ('Quizzes completed', '${progress.quizzesCompleted}', Icons.quiz_outlined),
              ('Best quiz score', '${progress.bestQuizPercent}%', Icons.emoji_events_outlined),
              ('Games played', '${progress.gamesCompleted}', Icons.games_outlined),
              ('Conversations', '${progress.practiceSessions}', Icons.forum_outlined),
              ('Speaking sessions', '${progress.speakingSessions}', Icons.mic_none),
            ];
            final crossAxisCount = constraints.maxWidth >= 620 ? 4 : 2;
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: 9,
                crossAxisSpacing: 9,
                childAspectRatio: 1.55,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Icon(item.$3, size: 19, color: scheme.primary),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.$2,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              item.$1,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
        if (progress.history.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text('Recent activity', style: theme.textTheme.titleLarge),
          const SizedBox(height: 10),
          for (final item in progress.history.take(8))
            Card(
              margin: const EdgeInsets.only(bottom: 6),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: scheme.secondaryContainer,
                  child: Icon(
                    _iconFor(item.kind),
                    size: 17,
                    color: scheme.onSecondaryContainer,
                  ),
                ),
                title: Text(item.title),
                subtitle: Text(item.detail),
                trailing: Text(
                  _relativeTime(item.date),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }

  static IconData _iconFor(String kind) => switch (kind) {
    'lookup' => Icons.search,
    'quiz' => Icons.quiz_outlined,
    'game' => Icons.games_outlined,
    'speaking' => Icons.mic_none,
    'conversation' => Icons.forum_outlined,
    _ => Icons.bolt,
  };

  static String _relativeTime(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.activeDays});

  final List<String> activeDays;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final now = DateTime.now();
    final days = List.generate(7, (index) => now.subtract(Duration(days: 6 - index)));
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: days.map((day) {
            final key = '${day.year}-${day.month}-${day.day}';
            final active = activeDays.contains(key);
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: active
                        ? scheme.primary
                        : scheme.surfaceContainerHighest,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    active ? Icons.check : Icons.circle_outlined,
                    size: 17,
                    color: active
                        ? scheme.onPrimary
                        : scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _weekday(day.weekday),
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: active
                        ? scheme.primary
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  static String _weekday(int weekday) => const [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ][weekday - 1];
}
