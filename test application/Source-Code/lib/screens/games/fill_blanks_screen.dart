import 'dart:async';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/game_bank.dart';
import '../../data/learning_progress.dart';
import '../../models/word_entry.dart';
import '../../services/pronunciation_service.dart';

class FillBlanksScreen extends StatefulWidget {
  const FillBlanksScreen({
    this.topic,
    this.extraWords,
    required this.progress,
    this.onSearch,
    super.key,
  });

  final String? topic;
  final List<WordEntry>? extraWords;
  final LearningProgressStore progress;
  final ValueChanged<String>? onSearch;

  @override
  State<FillBlanksScreen> createState() => _FillBlanksScreenState();
}

class _FillBlanksScreenState extends State<FillBlanksScreen> {
  late List<FillBlankQuestion> _questions;
  int _index = 0;
  int? _selected;
  String _typed = '';
  final TextEditingController _typedController = TextEditingController();
  bool _checked = false;
  bool _showResults = false;
  bool _typeMode = false;
  int _sessionSeed = 0;
  final List<bool> _results = [];

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  @override
  void dispose() {
    _typedController.dispose();
    unawaited(PronunciationService.instance.stopSpeaking());
    super.dispose();
  }

  void _loadQuestions() {
    _questions = buildFillBlankQuestions(
      topic: widget.topic,
      extraWords: widget.extraWords,
      count: 8,
      seed: _sessionSeed,
    );
    _index = 0;
    _selected = null;
    _typed = '';
    _checked = false;
    _showResults = false;
    _results.clear();
    _typedController.clear();
  }

  int get _score => _results.where((result) => result).length;

  bool get _currentCorrect => _checked && (_typeMode
      ? _typed.trim().toLowerCase() == _questions[_index].answer
      : _selected == _questions[_index].correctIndex);

  void _choose(int optionIndex) {
    if (_checked) return;
    setState(() {
      _selected = optionIndex;
      _checked = true;
      _results.add(optionIndex == _questions[_index].correctIndex);
    });
    unawaited(
      PronunciationService.instance.speak(_questions[_index].word),
    );
  }

  void _checkTyped() {
    if (_checked) return;
    final value = _typedController.text.trim();
    if (value.isEmpty) return;
    setState(() {
      _typed = value;
      _checked = true;
      _results.add(value.toLowerCase() == _questions[_index].answer);
    });
    unawaited(
      PronunciationService.instance.speak(_questions[_index].word),
    );
  }

  void _next() {
    if (_index == _questions.length - 1) {
      setState(() => _showResults = true);
      unawaited(
        widget.progress.recordGame(
          'Fill in the blanks',
          _score,
          _questions.length,
        ),
      );
      return;
    }
    setState(() {
      _index++;
      _selected = null;
      _typed = '';
      _checked = false;
      _typedController.clear();
    });
  }

  void _retry() {
    setState(() => _sessionSeed++);
    _loadQuestions();
  }

  void _speakSentence(FillBlankQuestion question) {
    unawaited(
      PronunciationService.instance.speak(
        question.sentence.replaceAll('____', question.answer),
        rate: 0.9,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.topic == null
        ? 'Fill in the Blanks'
        : '${widget.topic!} Blanks';
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Chip(
              avatar: const Icon(Icons.bolt, size: 16),
              label: Text('${widget.progress.xp} XP'),
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: _questions.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: Text('Not enough words available for this game.'),
                    ),
                  )
                : _showResults
                    ? _ResultsView(
                        score: _score,
                        total: _questions.length,
                        questions: _questions,
                        onRetry: _retry,
                        onDone: () => Navigator.of(context).pop(),
                        onSearch: widget.onSearch,
                      )
                    : _QuestionView(
                        question: _questions[_index],
                        index: _index,
                        total: _questions.length,
                        selected: _selected,
                        typedController: _typedController,
                        checked: _checked,
                        isCorrect: _currentCorrect,
                        typeMode: _typeMode,
                        score: _score,
                        onToggleMode: (value) => setState(() {
                          _typeMode = value;
                          _selected = null;
                          _typed = '';
                          _checked = false;
                          _typedController.clear();
                          if (_results.length > _index) _results.removeLast();
                        }),
                        onChoose: _choose,
                        onCheckTyped: _checkTyped,
                        onSpeak: () => _speakSentence(_questions[_index]),
                        onNext: _next,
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
    required this.question,
    required this.index,
    required this.total,
    required this.selected,
    required this.typedController,
    required this.checked,
    required this.isCorrect,
    required this.typeMode,
    required this.score,
    required this.onToggleMode,
    required this.onChoose,
    required this.onCheckTyped,
    required this.onSpeak,
    required this.onNext,
    required this.onSearch,
  });

  final FillBlankQuestion question;
  final int index;
  final int total;
  final int? selected;
  final TextEditingController typedController;
  final bool checked;
  final bool isCorrect;
  final bool typeMode;
  final int score;
  final ValueChanged<bool> onToggleMode;
  final ValueChanged<int> onChoose;
  final VoidCallback onCheckTyped;
  final VoidCallback onSpeak;
  final VoidCallback onNext;
  final ValueChanged<String>? onSearch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Row(
          children: [
            Text(
              'Question ${index + 1} of $total',
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            Text(
              '$score correct',
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: (index + 1) / total,
            minHeight: 8,
          ),
        ),
        const SizedBox(height: 14),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('Choose word')),
            ButtonSegment(value: true, label: Text('Type word')),
          ],
          selected: {typeMode},
          onSelectionChanged: (selection) => onToggleMode(selection.first),
        ),
        const SizedBox(height: 18),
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
                      label: const Text('Complete the sentence'),
                      visualDensity: VisualDensity.compact,
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Listen to the sentence',
                      onPressed: onSpeak,
                      icon: const Icon(Icons.volume_up_outlined),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                RichText(
                  text: TextSpan(
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                    ),
                    children: _highlightSentence(context, question.sentence, scheme),
                  ),
                ),
                if (question.phonetic != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    question.phonetic!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.primary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ).animate().fade(duration: 280.ms).slideY(begin: 0.06, end: 0),
        const SizedBox(height: 18),
        if (typeMode) ...[
          TextField(
            key: const ValueKey('blank-typed-input'),
            controller: typedController,
            enabled: !checked,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => onCheckTyped(),
            decoration: InputDecoration(
              labelText: 'Missing word',
              hintText: 'Type the word that fits best',
              prefixIcon: const Icon(Icons.edit_outlined),
            ),
          ),
          const SizedBox(height: 12),
          if (!checked)
            FilledButton.icon(
              onPressed: typedController.text.trim().isEmpty
                  ? null
                  : onCheckTyped,
              icon: const Icon(Icons.check),
              label: const Text('Check answer'),
            ),
        ] else
          for (var i = 0; i < question.options.length; i++) ...[
            _OptionTile(
              letter: String.fromCharCode(65 + i),
              label: question.options[i],
              isSelected: selected == i,
              isCorrect: checked && i == question.correctIndex,
              isWrong: checked && selected == i && !isCorrect,
              onTap: checked ? null : () => onChoose(i),
            ).animate(delay: (i * 45).ms).fade().slideX(begin: 0.05, end: 0),
            const SizedBox(height: 9),
          ],
        if (checked) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: isCorrect
                  ? scheme.primaryContainer
                  : scheme.errorContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isCorrect
                          ? Icons.check_circle
                          : Icons.tips_and_updates,
                      color: isCorrect
                          ? scheme.onPrimaryContainer
                          : scheme.onErrorContainer,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        isCorrect
                            ? 'Spot on! "${question.answer}" fits perfectly.'
                            : 'The answer is "${question.answer}".',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isCorrect
                              ? scheme.onPrimaryContainer
                              : scheme.onErrorContainer,
                        ),
                      ),
                    ),
                    if (onSearch != null)
                      IconButton(
                        tooltip: 'Look up ${question.answer}',
                        visualDensity: VisualDensity.compact,
                        color: isCorrect
                            ? scheme.onPrimaryContainer
                            : scheme.onErrorContainer,
                        onPressed: () => onSearch!(question.answer),
                        icon: const Icon(Icons.menu_book_outlined, size: 19),
                      ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  question.explanation,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: isCorrect
                        ? scheme.onPrimaryContainer
                        : scheme.onErrorContainer,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: onNext,
            icon: const Icon(Icons.arrow_forward),
            label: Text(
              index == total - 1 ? 'See results' : 'Next sentence',
            ),
          ),
        ],
      ],
    );
  }

  List<InlineSpan> _highlightSentence(
    BuildContext context,
    String sentence,
    ColorScheme scheme,
  ) {
    final parts = sentence.split('____');
    if (parts.length < 2) return [TextSpan(text: sentence)];
    return [
      TextSpan(text: parts.first),
      WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: scheme.primary.withValues(alpha: 0.5)),
          ),
          child: Text(
            checked ? question.answer : '?',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
      TextSpan(text: parts.sublist(1).join('____')),
    ];
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.letter,
    required this.label,
    required this.isSelected,
    required this.isCorrect,
    required this.isWrong,
    required this.onTap,
  });

  final String letter;
  final String label;
  final bool isSelected;
  final bool isCorrect;
  final bool isWrong;
  final VoidCallback? onTap;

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
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.all(14),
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
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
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
    );
  }
}

class _ResultsView extends StatelessWidget {
  const _ResultsView({
    required this.score,
    required this.total,
    required this.questions,
    required this.onRetry,
    required this.onDone,
    required this.onSearch,
  });

  final int score;
  final int total;
  final List<FillBlankQuestion> questions;
  final VoidCallback onRetry;
  final VoidCallback onDone;
  final ValueChanged<String>? onSearch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final percent = total == 0 ? 0 : (score * 100 ~/ total);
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
                Icon(Icons.edit_note, size: 42,
                    color: scheme.onPrimaryContainer),
                const SizedBox(height: 8),
                Text(
                  percent >= 75
                      ? 'Excellent recall!'
                      : 'Nice effort — keep going!',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$score of $total sentences completed ($percent%)',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : score / total,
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
        Text('Words practised', style: theme.textTheme.titleLarge),
        const SizedBox(height: 10),
        for (final question in questions)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: scheme.primaryContainer,
                child: Text(
                  question.answer.substring(0, 1).toUpperCase(),
                  style: TextStyle(color: scheme.onPrimaryContainer),
                ),
              ),
              title: Text(
                question.answer,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(question.explanation, maxLines: 2),
              trailing: onSearch == null
                  ? null
                  : IconButton(
                      tooltip: 'Look up ${question.answer}',
                      onPressed: () => onSearch!(question.answer),
                      icon: const Icon(Icons.search, size: 19),
                    ),
            ),
          ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onDone,
                icon: const Icon(Icons.arrow_back),
                label: const Text('Back'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Play again'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
