import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../data/learning_progress.dart';
import '../data/quiz_bank.dart';
import '../services/pronunciation_service.dart';
import '../widgets/wordiva_ui.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({
    this.topic,
    required this.progress,
    this.savedQuestions,
    this.onSearch,
    super.key,
  });

  final String? topic;
  final LearningProgressStore progress;
  final List<QuizQuestion>? savedQuestions;
  final ValueChanged<String>? onSearch;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late final List<QuizQuestion> _questions = widget.savedQuestions != null
      ? widget.savedQuestions!
      : questionsForTopic(widget.topic);
  late final List<int?> _answers = List<int?>.filled(_questions.length, null);
  int _index = 0;
  bool _showResults = false;

  int get _score {
    var score = 0;
    for (var i = 0; i < _questions.length; i++) {
      if (_answers[i] == _questions[i].correctIndex) score++;
    }
    return score;
  }

  void _finish() {
    setState(() => _showResults = true);
    widget.progress.recordQuiz(_score, _questions.length);
  }

  void _restart() {
    setState(() {
      for (var i = 0; i < _answers.length; i++) {
        _answers[i] = null;
      }
      _index = 0;
      _showResults = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.topic ?? 'Mixed Challenge';
    return Scaffold(
      appBar: AppBar(title: Text('$title quiz')),
      body: WordivaScaffoldBackdrop(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 780),
              child: _questions.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'Not enough questions available for this quiz yet.',
                        ),
                      ),
                    )
                  : _showResults
                      ? _ResultsView(
                          title: title,
                          questions: _questions,
                          answers: _answers,
                          score: _score,
                          onRetry: _restart,
                          onDone: () => Navigator.of(context).pop(),
                          onSearch: widget.onSearch,
                        )
                      : _QuestionView(
                          title: title,
                          questions: _questions,
                          answers: _answers,
                          index: _index,
                          onSelect: (option) =>
                              setState(() => _answers[_index] = option),
                          onPrevious: _index > 0
                              ? () => setState(() => _index--)
                              : null,
                          onNext: _index == _questions.length - 1
                              ? _finish
                              : () => setState(() => _index++),
                          onJump: (index) => setState(() => _index = index),
                          onSearch: widget.onSearch,
                        ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuestionView extends StatelessWidget {
  const _QuestionView({
    required this.title,
    required this.questions,
    required this.answers,
    required this.index,
    required this.onSelect,
    required this.onPrevious,
    required this.onNext,
    required this.onJump,
    required this.onSearch,
  });

  final String title;
  final List<QuizQuestion> questions;
  final List<int?> answers;
  final int index;
  final ValueChanged<int> onSelect;
  final VoidCallback? onPrevious;
  final VoidCallback onNext;
  final ValueChanged<int> onJump;
  final ValueChanged<String>? onSearch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final question = questions[index];
    final selected = answers[index];
    final answered = selected != null;
    final isCorrect = selected == question.correctIndex;
    final progress = (index + 1) / questions.length;
    final answeredCount = answers.where((a) => a != null).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      children: [
        WordivaElevatedCard(
          padding: const EdgeInsets.all(16),
          radius: 20,
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '$title · ${questions.length} questions',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  WordivaPillBadge(
                    label: 'Question ${index + 1} of ${questions.length}',
                    backgroundColor: scheme.secondaryContainer,
                    foregroundColor: scheme.onSecondaryContainer,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: scheme.surfaceContainerHighest,
                  color: scheme.secondary,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (var i = 0; i < questions.length; i++) ...[
                    Expanded(
                      child: _QuestionDot(
                        index: i,
                        current: i == index,
                        answered: answers[i] != null,
                        correct: answers[i] == questions[i].correctIndex,
                        onTap: () => onJump(i),
                      ),
                    ),
                    if (i != questions.length - 1) const SizedBox(width: 6),
                  ],
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Container(
          key: ValueKey('quiz-card-$index'),
          decoration: BoxDecoration(
            gradient: WordivaGradients.hero,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: WordivaPalette.indigo.withValues(alpha: 0.25),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        question.partOfSpeech,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                    if (question.phonetic != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        question.phonetic!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.88),
                        ),
                      ),
                    ],
                    const Spacer(),
                    IconButton.filled(
                      tooltip: 'Hear ${question.word}',
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.18),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () =>
                          PronunciationService.instance.speak(question.word),
                      icon: const Icon(Icons.volume_up_rounded, size: 20),
                    ),
                    if (onSearch != null) ...[
                      const SizedBox(width: 6),
                      IconButton.filled(
                        tooltip: 'Look up ${question.word}',
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.18),
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () => onSearch!(question.word),
                        icon: const Icon(Icons.menu_book_outlined, size: 20),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'What does “${question.word}” mean?',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$answeredCount of ${questions.length} answered',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ).animate().fade(duration: 240.ms).slideY(begin: 0.03, end: 0),
        const SizedBox(height: 18),
        for (var i = 0; i < question.options.length; i++) ...[
          _QuizOption(
            letter: String.fromCharCode(65 + i),
            label: question.options[i],
            isSelected: selected == i,
            isCorrect: answered && i == question.correctIndex,
            isWrong: answered && selected == i && !isCorrect,
            onPressed: () => onSelect(i),
          ),
          const SizedBox(height: 10),
        ],
        if (answered) ...[
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: isCorrect
                  ? WordivaPalette.successContainer(context)
                  : scheme.errorContainer,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: (isCorrect
                        ? WordivaPalette.successAccent(context)
                        : scheme.error)
                    .withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  isCorrect ? Icons.check_circle_rounded : Icons.info_outline_rounded,
                  color: isCorrect
                      ? WordivaPalette.onSuccessContainer(context)
                      : scheme.onErrorContainer,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isCorrect
                            ? 'Correct! Nice work.'
                            : 'Not quite. ${question.correctAnswer}.',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: isCorrect
                              ? WordivaPalette.onSuccessContainer(context)
                              : scheme.onErrorContainer,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '“${question.example}”',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontStyle: FontStyle.italic,
                          color: isCorrect
                              ? WordivaPalette.onSuccessContainer(context)
                              : scheme.onErrorContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ).animate().fade(duration: 220.ms),
        ],
        const SizedBox(height: 20),
        Row(
          children: [
            OutlinedButton.icon(
              key: const ValueKey('quiz-prev-button'),
              onPressed: onPrevious,
              icon: const Icon(Icons.arrow_back_rounded),
              label: const Text('Previous'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                key: const ValueKey('quiz-next-button'),
                onPressed: onNext,
                icon: Icon(
                  index == questions.length - 1
                      ? Icons.emoji_events_outlined
                      : Icons.arrow_forward_rounded,
                ),
                label: Text(
                  index == questions.length - 1
                      ? 'See results'
                      : 'Next question',
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuestionDot extends StatelessWidget {
  const _QuestionDot({
    required this.index,
    required this.current,
    required this.answered,
    required this.correct,
    required this.onTap,
  });

  final int index;
  final bool current;
  final bool answered;
  final bool correct;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = !answered
        ? (current ? scheme.primary.withValues(alpha: 0.35) : scheme.surfaceContainerHighest)
        : correct
        ? WordivaPalette.successAccent(context)
        : scheme.error;
    return Semantics(
      button: true,
      label: 'Go to question ${index + 1}',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: current ? 10 : 7,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(99),
            border: current
                ? Border.all(color: scheme.primary, width: 2)
                : null,
          ),
        ),
      ),
    );
  }
}

class _QuizOption extends StatelessWidget {
  const _QuizOption({
    required this.letter,
    required this.label,
    required this.isSelected,
    required this.isCorrect,
    required this.isWrong,
    required this.onPressed,
  });

  final String letter;
  final String label;
  final bool isSelected;
  final bool isCorrect;
  final bool isWrong;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final successColor = WordivaPalette.successAccent(context);
    final color = isCorrect
        ? WordivaPalette.successContainer(context)
        : isWrong
        ? scheme.errorContainer
        : isSelected
        ? scheme.primaryContainer
        : scheme.surfaceContainerLow;
    final borderColor = isCorrect
        ? successColor
        : isWrong
        ? scheme.error
        : isSelected
        ? scheme.primary
        : scheme.outlineVariant.withValues(alpha: 0.55);
    return WordivaElevatedCard(
      onTap: onPressed,
      color: color,
      borderColor: borderColor,
      padding: const EdgeInsets.all(15),
      radius: 18,
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isCorrect
                  ? successColor
                  : isWrong
                  ? scheme.error
                  : isSelected
                  ? scheme.primary
                  : scheme.primaryContainer.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              letter,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: (isCorrect || isWrong || isSelected)
                    ? Colors.white
                    : scheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: isSelected || isCorrect ? FontWeight.w600 : null,
              ),
            ),
          ),
          if (isCorrect)
            Icon(Icons.check_circle_rounded, color: successColor)
          else if (isWrong)
            Icon(Icons.cancel_rounded, color: scheme.error),
        ],
      ),
    ).animate().fade(duration: 200.ms);
  }
}

class _ResultsView extends StatelessWidget {
  const _ResultsView({
    required this.title,
    required this.questions,
    required this.answers,
    required this.score,
    required this.onRetry,
    required this.onDone,
    required this.onSearch,
  });

  final String title;
  final List<QuizQuestion> questions;
  final List<int?> answers;
  final int score;
  final VoidCallback onRetry;
  final VoidCallback onDone;
  final ValueChanged<String>? onSearch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percent = (score * 100) ~/ questions.length;
    final message = percent >= 88
        ? 'Outstanding! Your vocabulary is sharp.'
        : percent >= 60
        ? 'Great progress — review the missed words below.'
        : 'Every attempt builds your vocabulary. Try again!';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      children: [
        WordivaHeroBanner(
          eyebrow: 'QUIZ COMPLETE',
          icon: Icons.emoji_events_rounded,
          title: '$score out of ${questions.length} correct ($percent%)',
          subtitle: message,
          bottom: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: score / questions.length,
                  minHeight: 9,
                  backgroundColor: Colors.white.withValues(alpha: 0.22),
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              WordivaPillBadge(
                label: '+${score * 10 + 15} XP earned · $title',
                icon: Icons.bolt_rounded,
                backgroundColor: const Color(0x28FFFFFF),
                foregroundColor: Colors.white,
              ),
            ],
          ),
        ).animate().fade(duration: 300.ms).slideY(begin: 0.04, end: 0),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Correct answers',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              title,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < questions.length; i++) ...[
          _ReviewItem(
            number: i + 1,
            question: questions[i],
            selected: answers[i],
            onSearch: onSearch,
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onDone,
                icon: const Icon(Icons.close_rounded),
                label: const Text('Done'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try again'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ReviewItem extends StatelessWidget {
  const _ReviewItem({
    required this.number,
    required this.question,
    required this.selected,
    required this.onSearch,
  });

  final int number;
  final QuizQuestion question;
  final int? selected;
  final ValueChanged<String>? onSearch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final correct = selected == question.correctIndex;
    final successColor = WordivaPalette.successAccent(context);
    final chosen = selected == null
        ? 'No answer selected'
        : question.options[selected!];
    return WordivaElevatedCard(
      padding: const EdgeInsets.all(16),
      radius: 18,
      borderColor: (correct ? successColor : scheme.error).withValues(alpha: 0.25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                correct ? Icons.check_circle_rounded : Icons.cancel_outlined,
                color: correct ? successColor : scheme.error,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$number. ${question.word}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Hear ${question.word}',
                visualDensity: VisualDensity.compact,
                onPressed: () =>
                    PronunciationService.instance.speak(question.word),
                icon: const Icon(Icons.volume_up_outlined, size: 19),
              ),
              if (onSearch != null)
                IconButton(
                  tooltip: 'Look up ${question.word}',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => onSearch!(question.word),
                  icon: const Icon(Icons.search_rounded, size: 19),
                ),
            ],
          ),
          const SizedBox(height: 6),
          if (!correct) ...[
            Text(
              'Your answer: $chosen',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 3),
          ],
          Text(
            'Correct: ${question.correctAnswer}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: correct ? successColor : scheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            '“${question.example}”',
            style: theme.textTheme.bodySmall?.copyWith(
              fontStyle: FontStyle.italic,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
