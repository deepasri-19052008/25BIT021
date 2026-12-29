import 'package:material_ui/material_ui.dart';

import '../data/learning_progress.dart';
import '../data/learning_topics.dart';
import '../data/quiz_bank.dart';
import 'quiz_screen.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({
    required this.progress,
    required this.onSearch,
    required this.onOpenPractice,
    super.key,
  });

  final LearningProgressStore progress;
  final ValueChanged<String> onSearch;
  final VoidCallback onOpenPractice;

  void _openQuiz(BuildContext context, String? topic) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QuizScreen(
          topic: topic,
          progress: progress,
          onSearch: onSearch,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Text('Learn by topic', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 5),
        Text(
          'Explore useful words for the moments that matter.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [scheme.primary, scheme.tertiary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mixed Challenge',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: scheme.onPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '8 questions across all topics',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onPrimary.withValues(alpha: 0.88),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: scheme.onPrimary,
                        foregroundColor: scheme.primary,
                      ),
                      onPressed: () => _openQuiz(context, null),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Start quiz'),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.auto_awesome,
                size: 58,
                color: Colors.white24,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: onOpenPractice,
          icon: const Icon(Icons.chat_bubble_outline),
          label: const Text('Practice everyday conversations'),
        ),
        const SizedBox(height: 20),
        Text('Vocabulary categories', style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        for (final topic in learningTopics)
          _TopicCard(
            topic: topic,
            questionCount: quizBank[topic.title]?.length ?? 8,
            onSearch: onSearch,
            onQuiz: () => _openQuiz(context, topic.title),
          ),
      ],
    );
  }
}

class _TopicCard extends StatelessWidget {
  const _TopicCard({
    required this.topic,
    required this.questionCount,
    required this.onSearch,
    required this.onQuiz,
  });

  final LearningTopic topic;
  final int questionCount;
  final ValueChanged<String> onSearch;
  final VoidCallback onQuiz;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    topic.icon,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: scheme.onSecondaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(topic.title, style: theme.textTheme.titleMedium),
                      Text(
                        topic.subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: onQuiz,
                  icon: const Icon(Icons.quiz_outlined, size: 18),
                  label: Text('$questionCount Qs'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 7,
              runSpacing: 2,
              children: topic.words
                  .map(
                    (word) => ActionChip(
                      label: Text(word),
                      onPressed: () => onSearch(word),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}
