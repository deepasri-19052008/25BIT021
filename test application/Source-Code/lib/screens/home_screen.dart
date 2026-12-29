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
  late final Future<WordEntry> _dailyWord;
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
                TextButton(
                  onPressed: () => widget.onSearch(_dailyWordName()),
                  child: const Text('Full entry'),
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
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(28),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  );
                }
                return _DailyWordHero(
                  entry: snapshot.data!,
                  isFavorite: widget.store.isFavorite(snapshot.data!.word),
                  onFavorite: () async {
                    await widget.store.toggleFavorite(snapshot.data!);
                    if (mounted) setState(() {});
                  },
                  onListen: () => PronunciationService.instance.playPronunciation(
                    audioUrl: snapshot.data!.audioUrl,
                    fallbackText: snapshot.data!.word,
                  ),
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
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Your recent searches will show up here.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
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
                        avatar: const Icon(Icons.history, size: 16),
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

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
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
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.5),
            ),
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
                'A little better every day. Build your vocabulary.',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: ActionChip(
              avatar: Icon(
                Icons.local_fire_department,
                size: 17,
                color: scheme.onTertiaryContainer,
              ),
              label: Text(
                '$streak day streak',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onTertiaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
              backgroundColor: scheme.tertiaryContainer,
              side: BorderSide.none,
              onPressed: onProgress,
            ),
          ),
        ),
      ],
    );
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
      padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            scheme.primaryContainer,
            scheme.secondaryContainer,
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: scheme.primary.withValues(alpha: 0.14),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.search, color: scheme.onPrimaryContainer),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              key: const ValueKey('home-search-input'),
              controller: controller,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => onSubmit,
              decoration: InputDecoration(
                hintText: 'Look up any English word',
                hintStyle: theme.textTheme.bodyLarge?.copyWith(
                  color: scheme.onPrimaryContainer.withValues(alpha: 0.72),
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
              ),
              style: TextStyle(color: scheme.onPrimaryContainer),
            ),
          ),
          IconButton(
            tooltip: listening ? 'Stop voice search' : 'Voice search',
            color: listening ? scheme.error : scheme.onPrimaryContainer,
            onPressed: onVoice,
            icon: Icon(listening ? Icons.stop : Icons.mic_none),
          ),
          IconButton.filled(
            tooltip: 'Look up word',
            onPressed: onSubmit,
            icon: const Icon(Icons.arrow_forward),
          ),
          IconButton(
            tooltip: 'Open dictionary',
            onPressed: onExplore,
            color: scheme.onPrimaryContainer,
            icon: const Icon(Icons.tune),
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
    final scheme = theme.colorScheme;
    final definition = entry.meanings
        .where((m) => m.definitions.isNotEmpty)
        .map((m) => m.definitions.first.text)
        .firstOrNull;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [scheme.primary, scheme.tertiary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -24,
            top: -26,
            child: _GlowCircle(
              size: 150,
              color: Colors.white.withValues(alpha: 0.10),
            ),
          ),
          Positioned(
            right: 26,
            bottom: -40,
            child: _GlowCircle(
              size: 110,
              color: Colors.black.withValues(alpha: 0.06),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        'TODAY’S PICK',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: isFavorite
                          ? 'Remove from favourites'
                          : 'Save favourite',
                      color: Colors.white,
                      onPressed: onFavorite,
                      icon: Icon(
                        isFavorite ? Icons.bookmark : Icons.bookmark_border,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  entry.word,
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 10,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (entry.phonetic != null)
                      Text(
                        entry.phonetic!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                    for (final pos in entry.partsOfSpeech.take(2))
                      Text(
                        '· $pos',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  definition ?? entry.effectiveSimpleExplanation,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: Colors.white.withValues(alpha: 0.95),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: scheme.primary,
                      ),
                      onPressed: onListen,
                      icon: const Icon(Icons.volume_up_outlined, size: 18),
                      label: const Text('Listen'),
                    ),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.55),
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
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.55),
                          ),
                        ),
                        onPressed: onSpeak,
                        icon: const Icon(Icons.mic_none, size: 18),
                        label: const Text('Speak'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fade(duration: 350.ms).slideY(begin: 0.05, end: 0);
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
    return Material(
      color: scheme.secondaryContainer,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              SizedBox(
                width: 56,
                height: 56,
                child: CircularProgressIndicator(
                  value: progress.dailyGoalProgress,
                  strokeWidth: 6,
                  backgroundColor:
                      scheme.onSecondaryContainer.withValues(alpha: 0.18),
                  color: scheme.primary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily goal',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSecondaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${progress.todayLookups} / ${progress.dailyGoal} words today',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.onSecondaryContainer,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Level ${progress.level} · ${progress.xp} XP',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSecondaryContainer
                            .withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right,
                  color: scheme.onSecondaryContainer),
            ],
          ),
        ),
      ),
    );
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
      ('Quiz', Icons.quiz_outlined, scheme.primary, onQuiz),
      ('Blanks', Icons.edit_note_outlined, scheme.tertiary, onBlanks),
      ('Match', Icons.view_agenda_outlined, scheme.secondary, onMatch),
      ('Speak', Icons.mic_none, scheme.error, onSpeaking),
      ('Interview', Icons.business_center_outlined, scheme.primary, onInterview),
      ('Progress', Icons.insights_outlined, scheme.tertiary, onProgress),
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
                ? 1.55
                : (constraints.maxWidth < 360 ? 1.2 : 1.45),
          ),
          itemCount: actions.length,
          itemBuilder: (context, index) {
            final action = actions[index];
            return Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: action.$4,
                child: Padding(
                  padding: const EdgeInsets.all(13),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: action.$3.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(action.$2, size: 19, color: action.$3),
                      ),
                      Text(
                        action.$1,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
                .animate(delay: (index * 40).ms)
                .fade()
                .scale(begin: const Offset(0.96, 0.96), end: const Offset(1, 1));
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
    final items = [
      (
        'Words explored',
        '$explored',
        Icons.menu_book_outlined,
        theme.colorScheme.primary,
      ),
      (
        'Saved words',
        '$saved',
        Icons.bookmarks_outlined,
        theme.colorScheme.tertiary,
      ),
      (
        'Best quiz',
        '$bestQuiz%',
        Icons.quiz_outlined,
        theme.colorScheme.secondary,
      ),
      (
        'Day streak',
        '$streak',
        Icons.local_fire_department_outlined,
        theme.colorScheme.error,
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
            return Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(item.$3, size: 20, color: item.$4),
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
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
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
              width: 150,
              child: Card(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onTap,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: scheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            topic.icon,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: scheme.onSecondaryContainer,
                            ),
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            topic.title,
                            maxLines: 2,
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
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
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.secondaryContainer,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.chat_bubble_outline, color: scheme.onPrimary),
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
                        color: scheme.onSecondaryContainer,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Cafés, interviews, travel and more.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSecondaryContainer,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: onInterview,
                      style: TextButton.styleFrom(
                        foregroundColor: scheme.primary,
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(Icons.business_center_outlined, size: 16),
                      label: const Text('Interview prep'),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward, color: scheme.onSecondaryContainer),
            ],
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
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message),
          const SizedBox(height: 8),
          TextButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    ),
  );
}
