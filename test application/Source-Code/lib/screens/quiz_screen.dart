import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../data/learning_progress.dart';
import '../data/quiz_bank.dart';
import '../services/pronunciation_service.dart';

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
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: _showResults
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
    final question = questions[index];
    final selected = answers[index];
    final answered = selected != null;
    final isCorrect = selected == question.correctIndex;
    final progress = (index + 1) / questions.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$title · ${questions.length} questions',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'Question ${index + 1} of ${questions.length}',
              style: theme.textTheme.labelLarge,
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
          ),
        ),
        const SizedBox(height: 14),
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
        const SizedBox(height: 22),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Chip(
                      label: Text(question.partOfSpeech),
                      visualDensity: VisualDensity.compact,
                    ),
                    if (question.phonetic != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        question.phonetic!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                    const Spacer(),
                    IconButton(
                      tooltip: 'Hear ${question.word}',
                      onPressed: () =>
                          PronunciationService.instance.speak(question.word),
                      icon: const Icon(Icons.volume_up_outlined),
                    ),
                    if (onSearch != null)
                      IconButton(
                        tooltip: 'Look up ${question.word}',
                        onPressed: () => onSearch!(question.word),
                        icon: const Icon(Icons.menu_book_outlined),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'What does “${question.word}” mean?',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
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
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isCorrect
                  ? theme.colorScheme.primaryContainer
                  : theme.colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  isCorrect ? Icons.check_circle : Icons.info_outline,
                  color: isCorrect
                      ? theme.colorScheme.onPrimaryContainer
                      : theme.colorScheme.onErrorContainer,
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
                          fontWeight: FontWeight.w700,
                          color: isCorrect
                              ? theme.colorScheme.onPrimaryContainer
                              : theme.colorScheme.onErrorContainer,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '“${question.example}”',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontStyle: FontStyle.italic,
                          color: isCorrect
                              ? theme.colorScheme.onPrimaryContainer
                              : theme.colorScheme.onErrorContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),
        Row(
          children: [
            OutlinedButton.icon(
              onPressed: onPrevious,
              icon: const Icon(Icons.arrow_back),
              label: const Text('Previous'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: onNext,
                icon: Icon(
                  index == questions.length - 1
                      ? Icons.emoji_events_outlined
                      : Icons.arrow_forward,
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
        ? scheme.surfaceContainerHighest
        : correct
        ? scheme.primary
        : scheme.error;
    return Semantics(
      button: true,
      label: 'Go to question ${index + 1}',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: Container(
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
    final color = isCorrect
        ? scheme.primaryContainer
        : isWrong
        ? scheme.errorContainer
        : isSelected
        ? scheme.secondaryContainer
        : scheme.surfaceContainerLow;
    final borderColor = isCorrect
        ? scheme.primary
        : isWrong
        ? scheme.error
        : isSelected
        ? scheme.secondary
        : scheme.outlineVariant.withValues(alpha: 0.5);
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  letter,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: scheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              if (isCorrect)
                Icon(Icons.check_circle, color: scheme.primary)
              else if (isWrong)
                Icon(Icons.cancel, color: scheme.error),
            ],
          ),
        ),
      ),
    ).wrapBorder(borderColor).animate().fade(duration: 220.ms);
  }
}

extension on Widget {
  Widget wrapBorder(Color color) => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: color),
    ),
    child: this,
  );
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
    final scheme = theme.colorScheme;
    final percent = (score * 100) ~/ questions.length;
    final message = percent >= 88
        ? 'Outstanding! Your vocabulary is sharp.'
        : percent >= 60
        ? 'Great progress — review the missed words below.'
        : 'Every attempt builds your vocabulary. Try again!';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      children: [
        Card(
          margin: EdgeInsets.zero,
          color: scheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                Icon(
                  Icons.emoji_events_outlined,
                  size: 40,
                  color: scheme.onPrimaryContainer,
                ),
                const SizedBox(height: 8),
                Text(
                  'Quiz complete',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$score out of ${questions.length} correct ($percent%)',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: score / questions.length,
                    minHeight: 9,
                    backgroundColor:
                        scheme.onPrimaryContainer.withValues(alpha: 0.2),
                    color: scheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Correct answers', style: theme.textTheme.titleLarge),
            Text(title, style: theme.textTheme.labelLarge),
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
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onDone,
                icon: const Icon(Icons.close),
                label: const Text('Done'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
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
    final chosen = selected == null
        ? 'No answer selected'
        : question.options[selected!];
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  correct ? Icons.check_circle : Icons.cancel_outlined,
                  color: correct ? scheme.primary : scheme.error,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '$number. ${question.word}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (onSearch != null)
                  IconButton(
                    tooltip: 'Look up ${question.word}',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => onSearch!(question.word),
                    icon: const Icon(Icons.search, size: 19),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            if (!correct) ...[
              Text(
                'Your answer: $chosen',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.error,
                ),
              ),
              const SizedBox(height: 3),
            ],
            Text(
              'Correct: ${question.correctAnswer}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: correct ? scheme.primary : scheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '“${question.example}”',
              style: theme.textTheme.bodySmall?.copyWith(
                fontStyle: FontStyle.italic,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
