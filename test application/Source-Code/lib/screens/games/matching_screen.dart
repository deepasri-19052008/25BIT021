import 'dart:async';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/game_bank.dart';
import '../../data/learning_progress.dart';
import '../../models/word_entry.dart';
import '../../services/pronunciation_service.dart';

class MatchingScreen extends StatefulWidget {
  const MatchingScreen({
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
  State<MatchingScreen> createState() => _MatchingScreenState();
}

class _MatchingScreenState extends State<MatchingScreen> {
  late List<MatchPair> _pairs;
  late List<String> _wordOrder;
  late List<String> _meaningOrder;
  final Set<String> _matched = {};
  String? _selectedWord;
  String? _wrongWord;
  String? _wrongMeaning;
  int _mistakes = 0;
  int _sessionSeed = 0;
  bool _completed = false;
  DateTime? _startedAt;
  int _elapsedSeconds = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startGame();
  }

  @override
  void dispose() {
    _timer?.cancel();
    unawaited(PronunciationService.instance.stopSpeaking());
    super.dispose();
  }

  void _startGame() {
    _timer?.cancel();
    _pairs = buildMatchPairs(
      topic: widget.topic,
      extraWords: widget.extraWords,
      count: 6,
      seed: _sessionSeed,
    );
    _wordOrder = _pairs.map((pair) => pair.word).toList()..shuffle();
    _meaningOrder = _pairs.map((pair) => pair.meaning).toList()..shuffle();
    _matched.clear();
    _selectedWord = null;
    _wrongWord = null;
    _wrongMeaning = null;
    _mistakes = 0;
    _completed = false;
    _startedAt = DateTime.now();
    _elapsedSeconds = 0;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _startedAt == null) return;
      setState(
        () => _elapsedSeconds =
            DateTime.now().difference(_startedAt!).inSeconds,
      );
    });
  }

  MatchPair? _pairForWord(String word) =>
      _pairs.where((pair) => pair.word == word).firstOrNull;

  void _tapWord(String word) {
    if (_matched.contains(word)) return;
    unawaited(PronunciationService.instance.speak(word));
    setState(() {
      _selectedWord = _selectedWord == word ? null : word;
      _wrongWord = null;
      _wrongMeaning = null;
    });
  }

  void _tapMeaning(String meaning) {
    final word = _selectedWord;
    if (word == null || _matched.contains(meaning)) return;
    final pair = _pairForWord(word);
    if (pair?.meaning == meaning) {
      setState(() {
        _matched.add(word);
        _selectedWord = null;
        _wrongWord = null;
        _wrongMeaning = null;
      });
      if (_matched.length == _pairs.length) {
        _timer?.cancel();
        setState(() => _completed = true);
        unawaited(
          widget.progress.recordGame(
            'Word match',
            _pairs.length,
            _pairs.length,
          ),
        );
      }
      return;
    }
    setState(() {
      _mistakes++;
      _wrongWord = word;
      _wrongMeaning = meaning;
    });
    Timer(const Duration(milliseconds: 650), () {
      if (mounted) {
        setState(() {
          _wrongWord = null;
          _wrongMeaning = null;
        });
      }
    });
  }

  void _hint() {
    final word = _selectedWord ??
        _wordOrder.where((item) => !_matched.contains(item)).firstOrNull;
    if (word == null) return;
    final pair = _pairForWord(word);
    if (pair == null) return;
    setState(() => _selectedWord = word);
    unawaited(PronunciationService.instance.speak(word, rate: 0.72));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Hint: $word starts with ${word.substring(0, 1).toUpperCase()} — ${pair.meaning}',
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.topic == null
        ? 'Word Matching'
        : '${widget.topic!} Matching';
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: _pairs.isEmpty
                ? const Center(child: Text('Not enough words available.'))
                : _completed
                    ? _MatchComplete(
                        pairs: _pairs,
                        seconds: _elapsedSeconds,
                        mistakes: _mistakes,
                        onRetry: () {
                          setState(() => _sessionSeed++);
                          _startGame();
                        },
                        onDone: () => Navigator.of(context).pop(),
                        onSearch: widget.onSearch,
                      )
                    : _MatchBoard(
                        pairs: _pairs,
                        wordOrder: _wordOrder,
                        meaningOrder: _meaningOrder,
                        matched: _matched,
                        selectedWord: _selectedWord,
                        wrongWord: _wrongWord,
                        wrongMeaning: _wrongMeaning,
                        shakeTick: _mistakes,
                        elapsedSeconds: _elapsedSeconds,
                        onTapWord: _tapWord,
                        onTapMeaning: _tapMeaning,
                        onHint: _hint,
                      ),
          ),
        ),
      ),
    );
  }
}

class _MatchBoard extends StatelessWidget {
  const _MatchBoard({
    required this.pairs,
    required this.wordOrder,
    required this.meaningOrder,
    required this.matched,
    required this.selectedWord,
    required this.wrongWord,
    required this.wrongMeaning,
    required this.shakeTick,
    required this.elapsedSeconds,
    required this.onTapWord,
    required this.onTapMeaning,
    required this.onHint,
  });

  final List<MatchPair> pairs;
  final List<String> wordOrder;
  final List<String> meaningOrder;
  final Set<String> matched;
  final String? selectedWord;
  final String? wrongWord;
  final String? wrongMeaning;
  final int shakeTick;
  final int elapsedSeconds;
  final ValueChanged<String> onTapWord;
  final ValueChanged<String> onTapMeaning;
  final VoidCallback onHint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Tap a word, then its meaning',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Chip(
              avatar: const Icon(Icons.schedule, size: 15),
              label: Text('${elapsedSeconds}s'),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: matched.length / pairs.length,
            minHeight: 8,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Text(
              '${matched.length} of ${pairs.length} matched',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: onHint,
              icon: const Icon(Icons.lightbulb_outlined, size: 18),
              label: const Text('Hint'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 680;
            final wordsColumn = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 8, left: 4),
                  child: Text(
                    'WORDS',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                      color: scheme.primary,
                    ),
                  ),
                ),
                for (final word in wordOrder)
                  _Tile(
                    text: word,
                    matched: matched.contains(word),
                    selected: selectedWord == word,
                    wrong: wrongWord == word,
                    shakeTick: shakeTick,
                    isWord: true,
                    onTap: () => onTapWord(word),
                  ),
              ],
            );
            final meaningsColumn = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 8, left: 4),
                  child: Text(
                    'MEANINGS',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                      color: scheme.tertiary,
                    ),
                  ),
                ),
                for (final meaning in meaningOrder)
                  _Tile(
                    text: meaning,
                    matched: matched.contains(meaning),
                    selected: false,
                    wrong: wrongMeaning == meaning,
                    shakeTick: shakeTick,
                    isWord: false,
                    onTap: () => onTapMeaning(meaning),
                  ),
              ],
            );
            return wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: wordsColumn),
                      const SizedBox(width: 14),
                      Expanded(child: meaningsColumn),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      wordsColumn,
                      const SizedBox(height: 18),
                      meaningsColumn,
                    ],
                  );
          },
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.text,
    required this.matched,
    required this.selected,
    required this.wrong,
    required this.shakeTick,
    required this.isWord,
    required this.onTap,
  });

  final String text;
  final bool matched;
  final bool selected;
  final bool wrong;
  final int shakeTick;
  final bool isWord;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = matched
        ? scheme.primaryContainer.withValues(alpha: 0.55)
        : wrong
        ? scheme.errorContainer
        : selected
        ? scheme.secondaryContainer
        : scheme.surfaceContainerLow;
    final border = matched
        ? scheme.primary.withValues(alpha: 0.5)
        : selected
        ? scheme.primary
        : wrong
        ? scheme.error
        : scheme.outlineVariant.withValues(alpha: 0.45);
    final tile = Material(
      color: color,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: matched ? null : onTap,
        borderRadius: BorderRadius.circular(15),
        child: Opacity(
          opacity: matched ? 0.72 : 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Icon(
                  matched
                      ? Icons.check_circle
                      : isWord
                      ? Icons.headphones_outlined
                      : Icons.notes,
                  size: 17,
                  color: matched
                      ? scheme.primary
                      : isWord
                      ? scheme.primary
                      : scheme.tertiary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    text,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: isWord ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: border),
        ),
        child: wrong
            ? tile
                .animate(key: ValueKey('$text-$shakeTick'))
                .shake(
                  duration: 280.ms,
                  hz: 6,
                  offset: const Offset(6, 0),
                )
            : AnimatedContainer(
                duration: 180.ms,
                curve: Curves.easeOut,
                child: tile,
              ),
      ),
    );
  }
}

class _MatchComplete extends StatelessWidget {
  const _MatchComplete({
    required this.pairs,
    required this.seconds,
    required this.mistakes,
    required this.onRetry,
    required this.onDone,
    required this.onSearch,
  });

  final List<MatchPair> pairs;
  final int seconds;
  final int mistakes;
  final VoidCallback onRetry;
  final VoidCallback onDone;
  final ValueChanged<String>? onSearch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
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
                Icon(Icons.celebration_outlined, size: 42,
                    color: scheme.onPrimaryContainer),
                const SizedBox(height: 8),
                Text(
                  'All pairs matched!',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${pairs.length} words in ${seconds}s · $mistakes ${mistakes == 1 ? 'miss' : 'misses'}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text('Matched vocabulary', style: theme.textTheme.titleLarge),
        const SizedBox(height: 10),
        for (final pair in pairs)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text(
                pair.word,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(pair.meaning, maxLines: 2),
              trailing: onSearch == null
                  ? null
                  : IconButton(
                      tooltip: 'Look up ${pair.word}',
                      onPressed: () => onSearch!(pair.word),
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
