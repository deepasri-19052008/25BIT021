import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../data/game_bank.dart';
import '../data/learning_progress.dart';
import '../data/learning_topics.dart';
import '../data/local_word_store.dart';
import '../data/quiz_bank.dart';
import '../models/word_entry.dart';
import '../services/pronunciation_service.dart';
import '../widgets/wordiva_ui.dart';
import 'games/fill_blanks_screen.dart';
import 'games/matching_screen.dart';
import 'quiz_screen.dart';

class LearnScreen extends StatefulWidget {
  const LearnScreen({
    required this.progress,
    required this.store,
    required this.onSearch,
    required this.onOpenPractice,
    super.key,
  });

  final LearningProgressStore progress;
  final LocalWordStore store;
  final ValueChanged<String> onSearch;
  final VoidCallback onOpenPractice;

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  String? _selectedCategory;

  void _openQuiz(BuildContext context, String? topic, [List<WordEntry>? extra]) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QuizScreen(
          topic: topic,
          savedQuestions: topic == 'My saved words' && extra != null
              ? buildSavedWordsQuiz(extra)
              : null,
          progress: widget.progress,
          onSearch: widget.onSearch,
        ),
      ),
    );
  }

  void _openBlanks(
    BuildContext context,
    String? topic, [
    List<WordEntry>? extra,
  ]) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FillBlanksScreen(
          topic: topic,
          extraWords: extra,
          progress: widget.progress,
          onSearch: widget.onSearch,
        ),
      ),
    );
  }

  void _openMatching(
    BuildContext context,
    String? topic, [
    List<WordEntry>? extra,
  ]) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MatchingScreen(
          topic: topic,
          extraWords: extra,
          progress: widget.progress,
          onSearch: widget.onSearch,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final favorites = widget.store.favorites;
    final visibleTopics = _selectedCategory == null
        ? learningTopics
        : learningTopics
              .where((topic) => topic.title == _selectedCategory)
              .toList();

    return WordivaScaffoldBackdrop(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          WordivaHeroBanner(
            eyebrow: '8 QUESTIONS · ALL TOPICS',
            icon: Icons.auto_awesome,
            title: 'Mixed Challenge',
            subtitle:
                'Test yourself across Daily Life, Education, Technology, Business, Travel, Emotions & Communication · ${widget.progress.xp} XP earned',
            bottom: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: WordivaPalette.deepNavy,
              ),
              onPressed: () => _openQuiz(context, null),
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Start 8-question quiz'),
            ),
          ).animate().fade(duration: 300.ms).slideY(begin: 0.04, end: 0),
          const SizedBox(height: 22),
          Text(
            'Word games',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth >= 620 ? 2 : 1;
              final games = [
                (
                  'MCQ Quiz',
                  'Pick the right meaning from four choices',
                  Icons.quiz_rounded,
                  scheme.primary,
                  () => _openQuiz(context, null),
                ),
                (
                  'Fill in the Blanks',
                  'Choose or type the missing word in context',
                  Icons.edit_note_rounded,
                  scheme.secondary,
                  () => _openBlanks(context, null),
                ),
                (
                  'Word Matching',
                  'Connect each word with its real meaning',
                  Icons.view_agenda_rounded,
                  scheme.tertiary,
                  () => _openMatching(context, null),
                ),
                (
                  'My Saved Words Quiz',
                  favorites.length < 4
                      ? 'Save ${4 - favorites.length} more word${4 - favorites.length == 1 ? '' : 's'} to unlock personal quiz'
                      : '${favorites.length} saved words ready to test',
                  Icons.bookmarks_rounded,
                  WordivaPalette.purple,
                  () => favorites.length < 4
                      ? widget.onOpenPractice()
                      : _openQuiz(context, 'My saved words', favorites),
                ),
              ];
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: crossAxisCount == 2 ? 1.75 : 2.15,
                ),
                itemCount: games.length,
                itemBuilder: (context, index) {
                  final game = games[index];
                  return WordivaElevatedCard(
                    onTap: game.$5,
                    padding: const EdgeInsets.all(14),
                    radius: 20,
                    child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: game.$4.withValues(alpha: 0.13),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(game.$3, color: game.$4),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                game.$1,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                game.$2,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: scheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  )
                      .animate(delay: (index * 45).ms)
                      .fade()
                      .slideY(begin: 0.04, end: 0);
                },
              );
            },
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: widget.onOpenPractice,
            icon: const Icon(Icons.mic_none_rounded),
            label: const Text('Practise speaking & interviews'),
          ),
          const SizedBox(height: 22),
          Text(
            'Vocabulary categories',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('All topics'),
                  selected: _selectedCategory == null,
                  onSelected: (_) => setState(() => _selectedCategory = null),
                ),
                for (final topic in learningTopics) ...[
                  const SizedBox(width: 7),
                  ChoiceChip(
                    label: Text(topic.title),
                    selected: _selectedCategory == topic.title,
                    onSelected: (_) =>
                        setState(() => _selectedCategory = topic.title),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          for (final topic in visibleTopics)
            _TopicCard(
              topic: topic,
              questionCount: quizBank[topic.title]?.length ?? 8,
              onSearch: widget.onSearch,
              onQuiz: () => _openQuiz(context, topic.title),
              onBlanks: () => _openBlanks(context, topic.title),
              onMatch: () => _openMatching(context, topic.title),
              onSpeak: () => PronunciationService.instance.speak(
                topic.words.join(', '),
                rate: 0.82,
              ),
            ),
        ],
      ),
    );
  }
}

class _TopicCard extends StatelessWidget {
  const _TopicCard({
    required this.topic,
    required this.questionCount,
    required this.onSearch,
    required this.onQuiz,
    required this.onBlanks,
    required this.onMatch,
    required this.onSpeak,
  });

  final LearningTopic topic;
  final int questionCount;
  final ValueChanged<String> onSearch;
  final VoidCallback onQuiz;
  final VoidCallback onBlanks;
  final VoidCallback onMatch;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: WordivaElevatedCard(
        padding: const EdgeInsets.all(18),
        radius: 22,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: WordivaGradients.softTint(scheme),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    topic.icon,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        topic.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        topic.subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Listen to category words',
                  onPressed: onSpeak,
                  icon: Icon(
                    Icons.volume_up_outlined,
                    color: scheme.primary,
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 7,
              runSpacing: 4,
              children: topic.words
                  .map(
                    (word) => ActionChip(
                      label: Text(word),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => onSearch(word),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                FilledButton.tonalIcon(
                  onPressed: onQuiz,
                  icon: const Icon(Icons.quiz_outlined, size: 17),
                  label: Text('Quiz ($questionCount)'),
                ),
                OutlinedButton.icon(
                  onPressed: onBlanks,
                  icon: const Icon(Icons.edit_note_outlined, size: 17),
                  label: const Text('Blanks'),
                ),
                OutlinedButton.icon(
                  onPressed: onMatch,
                  icon: const Icon(Icons.view_agenda_outlined, size: 17),
                  label: const Text('Match'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
