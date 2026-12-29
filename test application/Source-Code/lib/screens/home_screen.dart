import 'package:material_ui/material_ui.dart';

import '../data/learning_progress.dart';
import '../data/learning_topics.dart';
import '../data/local_word_store.dart';
import '../models/word_entry.dart';
import '../services/dictionary_service.dart';
import '../widgets/word_detail_card.dart';
import '../widgets/wordiva_brand.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    required this.store,
    required this.dictionary,
    required this.progress,
    required this.onSearch,
    required this.onOpenLearn,
    required this.onOpenPractice,
    this.displayName,
    super.key,
  });

  final LocalWordStore store;
  final DictionaryService dictionary;
  final LearningProgressStore progress;
  final ValueChanged<String?> onSearch;
  final VoidCallback onOpenLearn;
  final VoidCallback onOpenPractice;
  final String? displayName;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final Future<WordEntry> _dailyWord;
  final TextEditingController _quickController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final day = DateTime.now().difference(DateTime(2024)).inDays;
    _dailyWord = widget.dictionary
        .lookup(dailyWords[day % dailyWords.length]);
  }

  @override
  void dispose() {
    _quickController.dispose();
    super.dispose();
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final recent = widget.store.recentWords;
    final favorites = widget.store.favorites.length;
    final name = widget.displayName;

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 940;
        final mainColumn = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DashboardHeader(
              greeting: _greeting(),
              name: name,
              streak: widget.progress.streakDays,
              wide: wide,
            ),
            const SizedBox(height: 18),
            _QuickSearchBar(
              controller: _quickController,
              onSubmit: _quickLookup,
              onExplore: () => widget.onSearch(null),
            ),
            const SizedBox(height: 26),
            Row(
              children: [
                Icon(Icons.auto_awesome, color: scheme.primary, size: 20),
                const SizedBox(width: 8),
                Text('Your daily word', style: theme.textTheme.titleLarge),
                const Spacer(),
                TextButton(
                  onPressed: () => widget.onSearch(
                    dailyWords[DateTime.now()
                        .difference(DateTime(2024))
                        .inDays %
                        dailyWords.length],
                  ),
                  child: const Text('Explore'),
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
                    onRetry: () => setState(() {
                      final day =
                          DateTime.now().difference(DateTime(2024)).inDays;
                      _dailyWord = widget.dictionary
                          .lookup(dailyWords[day % dailyWords.length]);
                    }),
                  );
                }
                if (!snapshot.hasData) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  );
                }
                final entry = snapshot.data!;
                return WordDetailCard(
                  entry: entry,
                  isFavorite: widget.store.isFavorite(entry.word),
                  onFavoritePressed: () async {
                    await widget.store.toggleFavorite(entry);
                    if (mounted) setState(() {});
                  },
                );
              },
            ),
          ],
        );

        final sideColumn = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _StatsGrid(
              explored: widget.progress.wordsLookedUp + recent.length,
              saved: favorites,
              streak: widget.progress.streakDays,
              bestQuiz: widget.progress.bestQuizPercent,
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Explore by topic', style: theme.textTheme.titleLarge),
                TextButton(
                  onPressed: widget.onOpenLearn,
                  child: const Text('See all'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _TopicShortcuts(onTap: widget.onOpenLearn),
            const SizedBox(height: 22),
            Text('Pick up where you left off',
                style: theme.textTheme.titleLarge),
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
            _PracticeBanner(onTap: widget.onOpenPractice),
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
  });

  final String greeting;
  final String? name;
  final int streak;
  final bool wide;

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
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'A little better every day. Build your vocabulary.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: scheme.tertiaryContainer,
            borderRadius: BorderRadius.circular(99),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.local_fire_department,
                  size: 17, color: scheme.onTertiaryContainer),
              const SizedBox(width: 5),
              Text(
                '$streak day streak',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onTertiaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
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
  });

  final TextEditingController controller;
  final VoidCallback onSubmit;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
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
                  color: scheme.onPrimaryContainer.withValues(alpha: 0.75),
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
              ),
              style: TextStyle(color: scheme.onPrimaryContainer),
            ),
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
      ('Words explored', '$explored', Icons.menu_book_outlined,
          theme.colorScheme.primary),
      ('Saved words', '$saved', Icons.bookmarks_outlined,
          theme.colorScheme.tertiary),
      ('Best quiz', '$bestQuiz%', Icons.quiz_outlined,
          theme.colorScheme.secondary),
      ('Day streak', '$streak', Icons.local_fire_department_outlined,
          theme.colorScheme.error),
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
            childAspectRatio: crossAxisCount == 4 ? 1.15 : 1.45,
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
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.$2,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          item.$1,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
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
  const _PracticeBanner({required this.onTap});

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
                child: Icon(Icons.chat_bubble_outline,
                    color: scheme.onPrimary),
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
                  ],
                ),
              ),
              Icon(Icons.arrow_forward,
                  color: scheme.onSecondaryContainer),
            ],
          ),
        ),
      ),
    );
  }
}

class _DailyWordUnavailable extends StatelessWidget {
  const _DailyWordUnavailable({
    required this.message,
    required this.onRetry,
  });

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
