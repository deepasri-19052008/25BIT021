import 'package:material_ui/material_ui.dart';

import '../data/local_word_store.dart';
import '../models/word_entry.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({required this.store, required this.onSearch, super.key});

  final LocalWordStore store;
  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context) {
    final favorites = store.favorites;
    final recent = store.recentWords;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Your collection',
                          style: theme.textTheme.headlineSmall),
                      Text(
                        '${favorites.length} saved · ${recent.length} recent searches',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.bookmarks_outlined, color: scheme.primary),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TabBar(
              tabs: const [
                Tab(text: 'Favourites', icon: Icon(Icons.bookmark_outline)),
                Tab(text: 'History', icon: Icon(Icons.history)),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _SavedWordList(
                  emptyMessage:
                      'Words you save will be ready for you here, even offline.',
                  entries: favorites,
                  onTap: (entry) => onSearch(entry.word),
                  trailing: const Icon(Icons.bookmark, size: 19),
                ),
                _RecentWordList(words: recent, onTap: onSearch),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SavedWordList extends StatelessWidget {
  const _SavedWordList({
    required this.emptyMessage,
    required this.entries,
    required this.onTap,
    required this.trailing,
  });

  final String emptyMessage;
  final List<WordEntry> entries;
  final ValueChanged<WordEntry> onTap;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return _EmptyCollection(message: emptyMessage);
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
      itemCount: entries.length,
      separatorBuilder: (_, _) => const SizedBox(height: 6),
      itemBuilder: (context, index) {
        final entry = entries[index];
        final definitions = entry.meanings.expand(
          (meaning) => meaning.definitions,
        );
        final definition = definitions.isEmpty ? null : definitions.first.text;
        return Card(
          child: ListTile(
            title: Text(
              entry.word,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: definition == null ? null : Text(definition, maxLines: 2),
            trailing: trailing,
            onTap: () => onTap(entry),
          ),
        );
      },
    );
  }
}

class _RecentWordList extends StatelessWidget {
  const _RecentWordList({required this.words, required this.onTap});

  final List<String> words;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    if (words.isEmpty) {
      return const _EmptyCollection(
        message: 'Your searches will be listed here for a quick revisit.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
      itemCount: words.length,
      separatorBuilder: (_, _) => const SizedBox(height: 6),
      itemBuilder: (context, index) => Card(
        child: ListTile(
          leading: const Icon(Icons.history),
          title: Text(words[index]),
          trailing: const Icon(Icons.arrow_forward_ios, size: 15),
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
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    ),
  );
}
