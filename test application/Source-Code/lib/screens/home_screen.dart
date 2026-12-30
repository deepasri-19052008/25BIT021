import 'dart:async';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../data/learning_progress.dart';
import '../data/learning_topics.dart';
import '../data/local_word_store.dart';
import '../data/offline_dictionary.dart';
import '../models/word_entry.dart';
import '../services/dictionary_service.dart';
import '../services/pronunciation_service.dart';
import '../widgets/wordiva_brand.dart';
import '../widgets/wordiva_ui.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    required this.store,
    required this.dictionary,
    required this.progress,
    required this.onSearch,
    required this.onOpenLearn,
    required this.onOpenPractice,
    this.onOpenQuiz,
    this.onOpenBlanks,
    this.onOpenMatch,
    this.onOpenSpeaking,
    this.onOpenInterview,
    this.onOpenProgress,
    this.onOpenSaved,
    this.displayName,
    super.key,
  });

  final LocalWordStore store;
  final DictionaryService dictionary;
  final LearningProgressStore progress;
  final ValueChanged<String?> onSearch;
  final VoidCallback onOpenLearn;
  final VoidCallback onOpenPractice;
  final VoidCallback? onOpenQuiz;
  final VoidCallback? onOpenBlanks;
  final VoidCallback? onOpenMatch;
  final VoidCallback? onOpenSpeaking;
  final VoidCallback? onOpenInterview;
  final VoidCallback? onOpenProgress;
  final VoidCallback? onOpenSaved;
  final String? displayName;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<WordEntry> _dailyWord;
  final TextEditingController _quickController = TextEditingController();
  bool _listening = false;

  @override
  void initState() {
    super.initState();
    _dailyWord = _loadDailyWord();
  }

  @override
  void dispose() {
    _quickController.dispose();
    unawaited(PronunciationService.instance.stopListening());
    super.dispose();
  }

  Future<WordEntry> _loadDailyWord() async {
    final word = _dailyWordName();
    final cached = widget.store.cachedWord(word);
    if (cached != null) return cached;
    try {
      return await widget.dictionary.lookup(word);
    } catch (_) {
      final offline = await OfflineDictionary().lookup(word);
      if (offline != null) return offline;
      rethrow;
    }
  }

  String _dailyWordName() {
    final day = DateTime.now().difference(DateTime(2024)).inDays;
    return dailyWords[day.abs() % dailyWords.length];
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Future<void> _quickLookup() async {
    final word = _quickController.text.trim();
    if (word.isEmpty) {
      widget.onSearch(null);
      return;
    }
    _quickController.clear();
    widget.onSearch(word);
  }

  Future<void> _voiceQuickLookup() async {
    if (_listening) {
      await PronunciationService.instance.stopListening();
      if (mounted) setState(() => _listening = false);
      return;
    }
    setState(() => _listening = true);
    final result = await PronunciationService.instance.listenOnce(
      timeout: const Duration(seconds: 7),
    );
    if (!mounted) return;
    setState(() => _listening = false);
    if (result.hasText) {
      final words = PronunciationService.normalizeWords(result.text);
      final spoken = words.isNotEmpty ? words.first : result.text.trim();
      widget.onSearch(spoken);
    } else if (mounted && result.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error!)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final recent = widget.store.recentWords;
    final favorites = widget.store.favorites.length;
    final name = widget.displayName;
    final progress = widget.progress;

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 940;
        final mainColumn = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DashboardHeader(
              greeting: _greeting(),
              name: name,
              streak: progress.streakDays,
              wide: wide,
              onProgress: widget.onOpenProgress,
            ),
            const SizedBox(height: 16),
            _QuickSearchBar(
              controller: _quickController,
              onSubmit: _quickLookup,
              onExplore: () => widget.onSearch(null),
              onVoice: _voiceQuickLookup,
              listening: _listening,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Icon(Icons.auto_awesome, color: scheme.primary, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Word of the day',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => widget.onSearch(_dailyWordName()),
                  icon: const Icon(Icons.open_in_new_rounded, size: 16),
                  label: const Text('Full entry'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            FutureBuilder<WordEntry>(
              future: _dailyWord,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _DailyWordUnavailable(
                    message: snapshot.error is DictionaryNetworkException
                        ? (snapshot.error as DictionaryNetworkException).message
                        : 'Could not load today’s word.',
                    onRetry: () => setState(() => _dailyWord = _loadDailyWord()),
                  );
                }
                if (!snapshot.hasData) {
                  return const WordivaElevatedCard(
                    padding: EdgeInsets.all(28),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                return _DailyWordHero(
                  entry: snapshot.data!,
                  isFavorite: widget.store.isFavorite(snapshot.data!.word),
                  onFavorite: () async {
                    await widget.store.toggleFavorite(snapshot.data!);
                    if (mounted) setState(() {});
                  },
                  onListen: () async {
                    final ok = await PronunciationService.instance
                        .playPronunciation(
                      audioUrl: snapshot.data!.audioUrl,
                      fallbackText: snapshot.data!.word,
                    );
                    if (!ok && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Pronunciation unavailable. Check volume or TTS settings.',
                          ),
                        ),
                      );
                    }
                  },
                  onSpeak: () => widget.onOpenSpeaking?.call(),
                  onExplore: () => widget.onSearch(snapshot.data!.word),
                );
              },
            ),
            const SizedBox(height: 24),
            Text(
              'Quick actions',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            _ActionGrid(
              onQuiz: widget.onOpenQuiz ?? widget.onOpenLearn,
              onBlanks: widget.onOpenBlanks ?? widget.onOpenLearn,
              onMatch: widget.onOpenMatch ?? widget.onOpenLearn,
              onSpeaking: widget.onOpenSpeaking ?? widget.onOpenPractice,
              onInterview: widget.onOpenInterview ?? widget.onOpenPractice,
              onProgress: widget.onOpenProgress ?? widget.onOpenLearn,
            ),
          ],
        );

        final sideColumn = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DailyGoalCard(
              progress: progress,
              onTap: widget.onOpenProgress ?? widget.onOpenLearn,
            ),
            const SizedBox(height: 16),
            _StatsGrid(
              explored: progress.wordsLookedUp + recent.length,
              saved: favorites,
              streak: progress.streakDays,
              bestQuiz: progress.bestQuizPercent,
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Explore by topic',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: widget.onOpenLearn,
                  child: const Text('See all'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _TopicShortcuts(onTap: widget.onOpenLearn),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Pick up where you left off',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (recent.isNotEmpty && widget.onOpenSaved != null)
                  TextButton(
                    onPressed: widget.onOpenSaved,
                    child: const Text('History'),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            if (recent.isEmpty)
              WordivaElevatedCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.history_rounded, color: scheme.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Your recent searches will show up here for offline review.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: recent
                    .take(8)
                    .map(
                      (word) => ActionChip(
                        avatar: Icon(
                          Icons.history_rounded,
                          size: 16,
                          color: scheme.primary,
                        ),
                        label: Text(word),
                        onPressed: () => widget.onSearch(word),
                      ),
                    )
                    .toList(),
              ),
            const SizedBox(height: 22),
            _PracticeBanner(
              onTap: widget.onOpenPractice,
              onInterview: widget.onOpenInterview ?? widget.onOpenPractice,
            ),
          ],
        );

        return WordivaScaffoldBackdrop(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 58, child: mainColumn),
                            const SizedBox(width: 24),
                            Expanded(flex: 42, child: sideColumn),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            mainColumn,
                            const SizedBox(height: 26),
                            sideColumn,
                          ],
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.greeting,
    required this.name,
    required this.streak,
    required this.wide,
    required this.onProgress,
  });

  final String greeting;
  final String? name;
  final int streak;
  final bool wide;
  final VoidCallback? onProgress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.55),
            ),
            boxShadow: [
              BoxShadow(
                color: WordivaPalette.indigo.withValues(alpha: 0.08),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: WordivaAppIcon(size: wide ? 46 : 40, radius: 11),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name == null || name!.isEmpty
                    ? '$greeting, learner'
                    : '$greeting, $name',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Build your vocabulary. Find your voice.',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          onTap: onProgress,
          borderRadius: BorderRadius.circular(99),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              gradient: WordivaGradients.cardAccent,
              borderRadius: BorderRadius.circular(99),
              boxShadow: [
                BoxShadow(
                  color: WordivaPalette.purple.withValues(alpha: 0.24),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.local_fire_department_rounded,
                  size: 16,
                  color: Colors.white,
                ),
                const SizedBox(width: 5),
                Text(
                  '$streak day${streak == 1 ? '' : 's'}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ).animate().fade(duration: 280.ms);
  }
}

class _QuickSearchBar extends StatelessWidget {
  const _QuickSearchBar({
    required this.controller,
    required this.onSubmit,
    required this.onExplore,
    required this.onVoice,
    required this.listening,
  });

  final TextEditingController controller;
  final VoidCallback onSubmit;
  final VoidCallback onExplore;
  final VoidCallback onVoice;
  final bool listening;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: scheme.primary.withValues(alpha: 0.22),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: WordivaPalette.indigo.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.search_rounded, color: scheme.primary, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              key: const ValueKey('home-search-input'),
              controller: controller,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => onSubmit(),
              decoration: InputDecoration(
                hintText: 'Look up any English word',
                hintStyle: theme.textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant.withValues(alpha: 0.78),
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          IconButton(
            tooltip: listening ? 'Stop voice search' : 'Voice search',
            color: listening ? scheme.error : scheme.primary,
            onPressed: onVoice,
            icon: Icon(listening ? Icons.stop_rounded : Icons.mic_none_rounded),
          ),
          IconButton.filled(
            tooltip: 'Look up word',
            style: IconButton.styleFrom(
              backgroundColor: scheme.primary,
              foregroundColor: scheme.onPrimary,
            ),
            onPressed: onSubmit,
            icon: const Icon(Icons.arrow_forward_rounded),
          ),
          IconButton(
            tooltip: 'Open dictionary',
            onPressed: onExplore,
            color: scheme.secondary,
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
    );
  }
}

class _DailyWordHero extends StatelessWidget {
  const _DailyWordHero({
    required this.entry,
    required this.isFavorite,
    required this.onFavorite,
    required this.onListen,
    required this.onSpeak,
    required this.onExplore,
  });

  final WordEntry entry;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final VoidCallback onListen;
  final VoidCallback? onSpeak;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final definition = entry.meanings
        .where((m) => m.definitions.isNotEmpty)
        .map((m) => m.definitions.first.text)
        .firstOrNull;
    final example = entry.meanings
        .expand((m) => m.definitions)
        .map((d) => d.example)
        .whereType<String>()
        .where((e) => e.trim().isNotEmpty)
        .firstOrNull;

    return Container(
      decoration: BoxDecoration(
        gradient: WordivaGradients.hero,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: WordivaPalette.indigo.withValues(alpha: 0.30),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          children: [
            Positioned(
              right: -24,
              top: -26,
              child: _GlowCircle(
                size: 165,
                color: Colors.white.withValues(alpha: 0.10),
              ),
            ),
            Positioned(
              right: 26,
              bottom: -44,
              child: _GlowCircle(
                size: 120,
                color: const Color(0xFFB59DFF).withValues(alpha: 0.16),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const WordivaPillBadge(
                        label: 'TODAY’S PICK',
                        icon: Icons.auto_awesome,
                        backgroundColor: Color(0x28FFFFFF),
                        foregroundColor: Colors.white,
                      ),
                      const Spacer(),
                      IconButton.filled(
                        tooltip: isFavorite
                            ? 'Remove from favourites'
                            : 'Save favourite',
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.16),
                          foregroundColor: Colors.white,
                        ),
                        onPressed: onFavorite,
                        icon: Icon(
                          isFavorite
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    entry.word,
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (entry.phonetic != null)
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
                            entry.phonetic!,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      for (final pos in entry.partsOfSpeech.take(2))
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.35),
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            pos,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.92),
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    definition ?? entry.effectiveSimpleExplanation,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: Colors.white.withValues(alpha: 0.96),
                      height: 1.45,
                    ),
                  ),
                  if (example != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      '“$example”',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.78),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: WordivaPalette.deepNavy,
                        ),
                        onPressed: onListen,
                        icon: const Icon(Icons.volume_up_rounded, size: 18),
                        label: const Text('Listen'),
                      ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.white.withValues(alpha: 0.10),
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.45),
                          ),
                        ),
                        onPressed: onExplore,
                        icon: const Icon(Icons.menu_book_outlined, size: 18),
                        label: const Text('Explore'),
                      ),
                      if (onSpeak != null)
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.10),
                            side: BorderSide(
                              color: Colors.white.withValues(alpha: 0.45),
                            ),
                          ),
                          onPressed: onSpeak,
                          icon: const Icon(Icons.mic_none_rounded, size: 18),
                          label: const Text('Speak'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fade(duration: 340.ms).slideY(begin: 0.04, end: 0);
  }
}

class _GlowCircle extends StatelessWidget {
  const _GlowCircle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

class _DailyGoalCard extends StatelessWidget {
  const _DailyGoalCard({
    required this.progress,
    required this.onTap,
  });

  final LearningProgressStore progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return WordivaElevatedCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      borderColor: scheme.primary.withValues(alpha: 0.22),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 56,
                height: 56,
                child: CircularProgressIndicator(
                  value: progress.dailyGoalProgress,
                  strokeWidth: 6,
                  strokeCap: StrokeCap.round,
                  backgroundColor: scheme.primaryContainer,
                  color: scheme.secondary,
                ),
              ),
              Text(
                '${(progress.dailyGoalProgress * 100).round()}%',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: scheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DAILY GOAL',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${progress.todayLookups} / ${progress.dailyGoal} words today',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Level ${progress.level} · ${progress.xp} XP',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: scheme.primary),
        ],
      ),
    ).animate().fade(duration: 300.ms);
  }
}

class _ActionGrid extends StatelessWidget {
  const _ActionGrid({
    required this.onQuiz,
    required this.onBlanks,
    required this.onMatch,
    required this.onSpeaking,
    required this.onInterview,
    required this.onProgress,
  });

  final VoidCallback onQuiz;
  final VoidCallback onBlanks;
  final VoidCallback onMatch;
  final VoidCallback onSpeaking;
  final VoidCallback onInterview;
  final VoidCallback onProgress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final actions = [
      ('Quiz', '8-question check', Icons.quiz_rounded, scheme.primary, onQuiz),
      (
        'Blanks',
        'Context sentences',
        Icons.edit_note_rounded,
        scheme.secondary,
        onBlanks,
      ),
      (
        'Match',
        'Pairs & meanings',
        Icons.view_agenda_rounded,
        scheme.tertiary,
        onMatch,
      ),
      (
        'Speak',
        'Voice fluency',
        Icons.mic_rounded,
        WordivaPalette.purple,
        onSpeaking,
      ),
      (
        'Interview',
        'STAR coaching',
        Icons.business_center_rounded,
        WordivaPalette.indigo,
        onInterview,
      ),
      (
        'Progress',
        'Streaks & XP',
        Icons.insights_rounded,
        scheme.primary,
        onProgress,
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 600 ? 3 : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: crossAxisCount == 3
                ? 1.48
                : (constraints.maxWidth < 360 ? 1.18 : 1.42),
          ),
          itemCount: actions.length,
          itemBuilder: (context, index) {
            final action = actions[index];
            return WordivaElevatedCard(
              onTap: action.$5,
              padding: const EdgeInsets.all(14),
              radius: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: action.$4.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(action.$3, size: 19, color: action.$4),
                      ),
                      Icon(
                        Icons.arrow_outward_rounded,
                        size: 16,
                        color: scheme.onSurfaceVariant.withValues(alpha: 0.65),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        action.$1,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        action.$2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
                .animate(delay: (index * 35).ms)
                .fade()
                .scale(
                  begin: const Offset(0.96, 0.96),
                  end: const Offset(1, 1),
                );
          },
        );
      },
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({
    required this.explored,
    required this.saved,
    required this.streak,
    required this.bestQuiz,
  });

  final int explored;
  final int saved;
  final int streak;
  final int bestQuiz;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final items = [
      ('Words explored', '$explored', Icons.menu_book_rounded, scheme.primary),
      ('Saved words', '$saved', Icons.bookmarks_rounded, scheme.secondary),
      ('Best quiz', '$bestQuiz%', Icons.quiz_rounded, scheme.tertiary),
      (
        'Day streak',
        '$streak',
        Icons.local_fire_department_rounded,
        WordivaPalette.purple,
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 520 ? 4 : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: crossAxisCount == 4
                ? 1.15
                : (constraints.maxWidth < 360 ? 1.2 : 1.45),
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return WordivaElevatedCard(
              padding: const EdgeInsets.all(14),
              radius: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: item.$4.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(item.$3, size: 17, color: item.$4),
                  ),
                  Flexible(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.$2,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.headlineSmall?.copyWith(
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
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _TopicShortcuts extends StatelessWidget {
  const _TopicShortcuts({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final topics = learningTopics.take(6).toList();
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: topics
          .map(
            (topic) => SizedBox(
              width: 152,
              child: WordivaElevatedCard(
                onTap: onTap,
                padding: const EdgeInsets.all(12),
                radius: 18,
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: WordivaGradients.softTint(scheme),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Text(
                        topic.icon,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        topic.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _PracticeBanner extends StatelessWidget {
  const _PracticeBanner({
    required this.onTap,
    required this.onInterview,
  });

  final VoidCallback onTap;
  final VoidCallback onInterview;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        gradient: WordivaGradients.cardAccent,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: WordivaPalette.indigo.withValues(alpha: 0.24),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.chat_bubble_outline_rounded,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Practise real conversations',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Cafés, interviews, travel & daily fluency.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: onInterview,
                        borderRadius: BorderRadius.circular(99),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.business_center_outlined,
                                size: 14,
                                color: Colors.white,
                              ),
                              SizedBox(width: 5),
                              Text(
                                'Interview prep',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_rounded, color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DailyWordUnavailable extends StatelessWidget {
  const _DailyWordUnavailable({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => WordivaElevatedCard(
    padding: const EdgeInsets.all(18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(message),
        const SizedBox(height: 8),
        TextButton(onPressed: onRetry, child: const Text('Try again')),
      ],
    ),
  );
}
