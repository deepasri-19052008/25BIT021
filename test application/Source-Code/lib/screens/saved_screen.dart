import 'package:material_ui/material_ui.dart';

import '../data/learning_progress.dart';
import '../data/local_word_store.dart';
import '../models/word_entry.dart';
import '../services/pronunciation_service.dart';
import '../widgets/wordiva_ui.dart';
import 'progress_screen.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({
    required this.store,
    required this.onSearch,
    this.progress,
    super.key,
  });

  final LocalWordStore store;
  final ValueChanged<String> onSearch;
  final LearningProgressStore? progress;

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  final TextEditingController _filterController = TextEditingController();
  String _filter = '';

  @override
  void dispose() {
    _filterController.dispose();
    super.dispose();
  }

  Future<void> _confirmClearHistory() async {
    final clear = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear recent searches?'),
        content: const Text(
          'This removes your search history from this device. Saved words stay untouched.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (clear == true && mounted) {
      await widget.store.clearRecent();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final favorites = widget.store.favorites;
    final recent = widget.store.recentWords;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return DefaultTabController(
      length: 3,
      child: WordivaScaffoldBackdrop(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your collection',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${favorites.length} saved · ${recent.length} recent searches',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: WordivaGradients.softTint(scheme),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      Icons.bookmarks_rounded,
                      color: scheme.primary,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: scheme.outlineVariant.withValues(alpha: 0.5),
                  ),
                ),
                child: TabBar(
                  dividerColor: Colors.transparent,
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicator: BoxDecoration(
                    gradient: WordivaGradients.cardAccent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: scheme.onSurfaceVariant,
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                  tabs: const [
                    Tab(
                      text: 'Favourites',
                      icon: Icon(Icons.bookmark_outline, size: 18),
                    ),
                    Tab(text: 'History', icon: Icon(Icons.history, size: 18)),
                    Tab(
                      text: 'Progress',
                      icon: Icon(Icons.insights_outlined, size: 18),
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: TabBarView(
              children: [
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                      child: TextField(
                        controller: _filterController,
                        onChanged: (value) =>
                            setState(() => _filter = value.trim().toLowerCase()),
                        decoration: InputDecoration(
                          hintText: 'Filter saved words',
                          isDense: true,
                          prefixIcon: const Icon(Icons.filter_list, size: 20),
                          suffixIcon: _filter.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Clear filter',
                                  onPressed: () {
                                    _filterController.clear();
                                    setState(() => _filter = '');
                                  },
                                  icon: const Icon(Icons.close, size: 18),
                                ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: _SavedWordList(
                        entries: favorites
                            .where(
                              (entry) =>
                                  _filter.isEmpty ||
                                  entry.word.toLowerCase().contains(_filter),
                            )
                            .toList(),
                        emptyMessage: _filter.isNotEmpty
                            ? 'No saved words match "$_filter".'
                            : 'Words you save will be ready for you here, even offline.',
                        onTap: (entry) => widget.onSearch(entry.word),
                        onRemove: (entry) async {
                          await widget.store.removeFavorite(entry.word);
                          if (mounted) setState(() {});
                        },
                        onListen: (entry) async {
                          final ok = await PronunciationService.instance
                              .playPronunciation(
                            audioUrl: entry.audioUrl,
                            fallbackText: entry.word,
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
                        onMaster: widget.progress == null
                            ? null
                            : (entry) async {
                                await widget.progress!.markMastered(entry.word);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        '${entry.word} marked as mastered (+10 XP)',
                                      ),
                                    ),
                                  );
                                }
                              },
                        mastered: widget.progress?.masteredWords ?? const [],
                      ),
                    ),
                  ],
                ),
                Column(
                  children: [
                    if (recent.isNotEmpty)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: _confirmClearHistory,
                          icon: const Icon(Icons.delete_outline, size: 18),
                          label: const Text('Clear history'),
                        ),
                      ),
                    Expanded(
                      child: _RecentWordList(
                        words: recent,
                        onTap: widget.onSearch,
                        onRemove: (word) async {
                          await widget.store.removeRecent(word);
                          if (mounted) setState(() {});
                        },
                      ),
                    ),
                  ],
                ),
                widget.progress == null
                    ? const Center(child: Text('Progress unavailable'))
                    : ProgressScreen(
                        progress: widget.progress!,
                        favoritesCount: favorites.length,
                      ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class _SavedWordList extends StatelessWidget {
  const _SavedWordList({
    required this.emptyMessage,
    required this.entries,
    required this.onTap,
    required this.onRemove,
    required this.onListen,
    required this.onMaster,
    required this.mastered,
  });

  final String emptyMessage;
  final List<WordEntry> entries;
  final ValueChanged<WordEntry> onTap;
  final ValueChanged<WordEntry> onRemove;
  final ValueChanged<WordEntry> onListen;
  final ValueChanged<WordEntry>? onMaster;
  final List<String> mastered;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return _EmptyCollection(message: emptyMessage);
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
      itemCount: entries.length,
      separatorBuilder: (_, _) => const SizedBox(height: 6),
      itemBuilder: (context, index) {
        final entry = entries[index];
        final definitions = entry.meanings.expand(
          (meaning) => meaning.definitions,
        );
        final definition = definitions.isEmpty ? null : definitions.first.text;
        final isMastered = mastered.contains(entry.word.toLowerCase());
        return Card(
          child: ListTile(
            leading: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                gradient: WordivaGradients.cardAccent,
                shape: BoxShape.circle,
              ),
              child: Text(
                entry.word.substring(0, 1).toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            title: Row(
              children: [
                Flexible(
                  child: Text(
                    entry.word,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                if (isMastered) ...[
                  const SizedBox(width: 6),
                  Icon(
                    Icons.verified,
                    size: 16,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ],
              ],
            ),
            subtitle: definition == null
                ? null
                : Text(definition, maxLines: 2, overflow: TextOverflow.ellipsis),
            onTap: () => onTap(entry),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Play pronunciation',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => onListen(entry),
                  icon: const Icon(Icons.volume_up_outlined, size: 19),
                ),
                if (onMaster != null && !isMastered)
                  IconButton(
                    tooltip: 'Mark as mastered',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => onMaster!(entry),
                    icon: const Icon(Icons.verified_outlined, size: 19),
                  ),
                IconButton(
                  tooltip: 'Remove from favourites',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => onRemove(entry),
                  icon: Icon(
                    Icons.bookmark,
                    size: 19,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RecentWordList extends StatelessWidget {
  const _RecentWordList({
    required this.words,
    required this.onTap,
    required this.onRemove,
  });

  final List<String> words;
  final ValueChanged<String> onTap;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    if (words.isEmpty) {
      return const _EmptyCollection(
        message: 'Your searches will be listed here for a quick revisit.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
      itemCount: words.length,
      separatorBuilder: (_, _) => const SizedBox(height: 6),
      itemBuilder: (context, index) => Card(
        child: ListTile(
          leading: const Icon(Icons.history),
          title: Text(words[index]),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Remove from history',
                visualDensity: VisualDensity.compact,
                onPressed: () => onRemove(words[index]),
                icon: const Icon(Icons.close, size: 18),
              ),
              const Icon(Icons.arrow_forward_ios, size: 15),
            ],
          ),
          onTap: () => onTap(words[index]),
        ),
      ),
    );
  }
}

class _EmptyCollection extends StatelessWidget {
  const _EmptyCollection({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.style_outlined,
              size: 46,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 280),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
