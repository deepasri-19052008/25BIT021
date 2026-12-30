import 'dart:async';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/interview_prep.dart';
import '../../data/learning_progress.dart';
import '../../services/pronunciation_service.dart';
import '../../widgets/wordiva_ui.dart';

class SpeakingScreen extends StatefulWidget {
  const SpeakingScreen({
    required this.progress,
    this.initialText,
    this.initialTitle,
    this.onSearch,
    super.key,
  });

  final LearningProgressStore progress;
  final String? initialText;
  final String? initialTitle;
  final ValueChanged<String>? onSearch;

  @override
  State<SpeakingScreen> createState() => _SpeakingScreenState();
}

class _SpeakingScreenState extends State<SpeakingScreen> {
  String _category = 'All';
  int _promptIndex = 0;
  bool _listening = false;
  bool _loadingMic = false;
  String _partial = '';
  String? _transcript;
  String? _error;
  double _rate = 0.86;

  List<SpeakingPrompt> get _prompts {
    if (widget.initialText != null && widget.initialText!.isNotEmpty) {
      return [
        SpeakingPrompt(
          id: 'custom',
          category: 'Custom',
          title: widget.initialTitle ?? 'Your practice phrase',
          text: widget.initialText!,
          tip: 'Listen to the model, then say the phrase out loud clearly.',
        ),
      ];
    }
    if (_category == 'All') return speakingPrompts;
    return speakingPrompts
        .where((prompt) => prompt.category == _category)
        .toList();
  }

  SpeakingPrompt get _current => _prompts[_promptIndex % _prompts.length];

  @override
  void dispose() {
    unawaited(PronunciationService.instance.stopListening());
    unawaited(PronunciationService.instance.stopSpeaking());
    super.dispose();
  }

  Future<void> _listenModel() async {
    await PronunciationService.instance.stopSpeaking();
    await PronunciationService.instance.speak(_current.text, rate: _rate);
  }

  Future<void> _startListening() async {
    setState(() {
      _partial = '';
      _transcript = null;
      _error = null;
      _listening = true;
      _loadingMic = true;
    });
    final result = await PronunciationService.instance.listenOnce(
      onPartial: (partial) {
        if (!mounted) return;
        setState(() => _partial = partial);
      },
    );
    if (!mounted) return;
    setState(() {
      _loadingMic = false;
      _listening = false;
      _partial = '';
    });
    if (result.unavailable || result.error != null) {
      setState(() => _error = result.error ?? 'Could not start the microphone.');
      return;
    }
    final accuracy = PronunciationService.accuracy(
      _current.text,
      result.text,
    );
    setState(() => _transcript = result.text);
    await widget.progress.recordSpeaking(accuracy);
  }

  void _cancelListening() {
    unawaited(PronunciationService.instance.stopListening());
    setState(() {
      _listening = false;
      _loadingMic = false;
      _partial = '';
    });
  }

  void _selectCategory(String category) {
    unawaited(PronunciationService.instance.stopListening());
    setState(() {
      _category = category;
      _promptIndex = 0;
      _transcript = null;
      _partial = '';
      _error = null;
    });
  }

  void _nextPrompt() {
    if (widget.initialText != null) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _promptIndex = (_promptIndex + 1) % _prompts.length;
      _transcript = null;
      _partial = '';
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final prompt = _current;
    final matches = _transcript == null
        ? const <bool>[]
        : PronunciationService.wordMatches(prompt.text, _transcript!);
    final accuracy = matches.isEmpty
        ? 0.0
        : matches.where((matched) => matched).length / matches.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Text(
          'Speaking practice',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'Listen, speak, and get instant word-by-word feedback.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        if (widget.initialText == null) ...[
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: speakingCategories
                  .map(
                    (category) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(category),
                        selected: _category == category,
                        onSelected: (_) => _selectCategory(category),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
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
                      label: Text(prompt.category),
                      visualDensity: VisualDensity.compact,
                    ),
                    const Spacer(),
                    Text(
                      '${(_promptIndex % _prompts.length) + 1}/${_prompts.length}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  prompt.title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: WordivaGradients.softTint(scheme),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: scheme.primary.withValues(alpha: 0.16),
                    ),
                  ),
                  child: Text(
                    prompt.text,
                    style: theme.textTheme.titleMedium?.copyWith(
                      height: 1.5,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.lightbulb_outlined, size: 17),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        prompt.tip,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                if (prompt.keyWords.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 7,
                    children: prompt.keyWords
                        .map(
                          (word) => ActionChip(
                            label: Text(word),
                            visualDensity: VisualDensity.compact,
                            onPressed: widget.onSearch == null
                                ? null
                                : () => widget.onSearch!(word),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ],
            ),
          ),
        ).animate().fade(duration: 280.ms).slideY(begin: 0.04, end: 0),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _listenModel,
                icon: const Icon(Icons.volume_up_outlined),
                label: const Text('Listen'),
              ),
            ),
            const SizedBox(width: 8),
            SegmentedButton<double>(
              segments: const [
                ButtonSegment(value: 0.68, label: Text('Slow')),
                ButtonSegment(value: 0.86, label: Text('Normal')),
              ],
              selected: {_rate},
              onSelectionChanged: (value) => setState(() => _rate = value.first),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Center(
          child: Column(
            children: [
              GestureDetector(
                onTap: _loadingMic
                    ? null
                    : _listening
                    ? _cancelListening
                    : _startListening,
                child: Semantics(
                  button: true,
                  label: _listening ? 'Stop recording' : 'Start speaking',
                  child: Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      gradient: _listening ? null : WordivaGradients.hero,
                      color: _listening ? scheme.error : null,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: (_listening
                                  ? scheme.error
                                  : WordivaPalette.indigo)
                              .withValues(alpha: 0.34),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Icon(
                      _listening ? Icons.stop_rounded : Icons.mic_rounded,
                      color: Colors.white,
                      size: 34,
                    ),
                  ),
                ),
                )
                    .animate(target: _listening ? 1 : 0)
                    .scale(
                      duration: 800.ms,
                      begin: const Offset(1, 1),
                      end: const Offset(1.09, 1.09),
                      curve: Curves.easeInOut,
                    ),
              const SizedBox(height: 12),
              Text(
                _loadingMic
                    ? 'Preparing microphone…'
                    : _listening
                    ? 'Listening… tap to stop'
                    : 'Tap the mic and say the phrase',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (_partial.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  '"$_partial"',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.primary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: scheme.errorContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(Icons.mic_off_outlined,
                    color: scheme.onErrorContainer),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _error!,
                    style: TextStyle(color: scheme.onErrorContainer),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (_transcript != null) ...[
          const SizedBox(height: 20),
          Card(
            margin: EdgeInsets.zero,
            color: scheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.graphic_eq,
                          color: scheme.onSecondaryContainer),
                      const SizedBox(width: 8),
                      Text(
                        '${(accuracy * 100).round()}% word match',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.onSecondaryContainer,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: accuracy,
                      minHeight: 8,
                      color: accuracy >= 0.7
                          ? scheme.primary
                          : scheme.tertiary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'We heard: "$_transcript"',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Word-by-word feedback',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onSecondaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (var i = 0; i < matches.length; i++)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: matches[i]
                                ? scheme.primary.withValues(alpha: 0.22)
                                : scheme.error.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            PronunciationService.normalizeWords(prompt.text)[i],
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: matches[i]
                                  ? scheme.onSecondaryContainer
                                  : scheme.error,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    accuracy >= 0.85
                        ? 'Fantastic pronunciation and clarity!'
                        : accuracy >= 0.55
                        ? 'Good try! Listen once more and focus on the highlighted words.'
                        : 'Listen to the model at slow speed, then try again.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSecondaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          ).animate().fade(duration: 300.ms).slideY(begin: 0.05, end: 0),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      _transcript = null;
                      _error = null;
                    });
                    _startListening();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try again'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _nextPrompt,
                  icon: const Icon(Icons.arrow_forward),
                  label: Text(widget.initialText == null
                      ? 'Next phrase'
                      : 'Done'),
                ),
              ),
            ],
          ),
        ] else ...[
          const SizedBox(height: 20),
          Center(
            child: TextButton.icon(
              onPressed: _nextPrompt,
              icon: const Icon(Icons.skip_next),
              label: Text(widget.initialText == null
                  ? 'Skip to next phrase'
                  : 'Done'),
            ),
          ),
        ],
      ],
    );
  }
}
