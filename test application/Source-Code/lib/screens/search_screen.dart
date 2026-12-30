import 'dart:async';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../data/learning_progress.dart';
import '../data/local_word_store.dart';
import '../models/word_entry.dart';
import '../services/dictionary_service.dart';
import '../services/pronunciation_service.dart';
import '../widgets/word_detail_card.dart';
import '../widgets/wordiva_ui.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    required this.store,
    required this.dictionary,
    this.initialQuery,
    this.autoFocus = false,
    this.progress,
    this.onPracticeSpeaking,
    super.key,
  });

  final LocalWordStore store;
  final DictionaryService dictionary;
  final String? initialQuery;
  final bool autoFocus;
  final LearningProgressStore? progress;
  final ValueChanged<String>? onPracticeSpeaking;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const _starterWords = [
    'eloquent',
    'resilient',
    'serendipity',
    'pragmatic',
    'empathy',
  ];

  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();
  Timer? _suggestionTimer;
  WordEntry? _entry;
  bool _isLoading = false;
  bool _showSuggestions = false;
  bool _loadingSuggestions = false;
  String? _errorMessage;
  String? _suggestionError;
  String? _lastQuery;
  bool _canRetry = false;
  List<String> _suggestions = [];
  bool _listening = false;
  String? _voiceError;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery ?? '');
    _focusNode.addListener(_onFocusChanged);
    if (widget.initialQuery?.isNotEmpty ?? false) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _lookup(widget.initialQuery!);
      });
    }
  }

  @override
  void dispose() {
    _suggestionTimer?.cancel();
    _focusNode.removeListener(_onFocusChanged);
    _controller.dispose();
    _focusNode.dispose();
    unawaited(PronunciationService.instance.stopListening());
    super.dispose();
  }

  void _onFocusChanged() {
    if (_focusNode.hasFocus) {
      setState(() => _showSuggestions = true);
    }
  }

  void _onTextChanged(String value) {
    _suggestionTimer?.cancel();
    final trimmed = value.trim();
    final localMatches = widget.store.searchLocalWords(trimmed);
    setState(() {
      _entry = null;
      _errorMessage = null;
      _suggestionError = null;
      _canRetry = false;
      _suggestions = localMatches;
      _showSuggestions = true;
    });
    if (trimmed.isEmpty) return;
    _suggestionTimer = Timer(
      Duration(milliseconds: trimmed.length == 1 ? 150 : 260),
      () => _loadSuggestions(trimmed),
    );
  }

  void _clearSearch() {
    _suggestionTimer?.cancel();
    setState(() {
      _controller.clear();
      _entry = null;
      _errorMessage = null;
      _suggestionError = null;
      _canRetry = false;
      _suggestions = [];
      _loadingSuggestions = false;
      _showSuggestions = true;
    });
    _focusNode.requestFocus();
  }

  Future<void> _voiceLookup() async {
    if (_listening) {
      await PronunciationService.instance.stopListening();
      if (mounted) setState(() => _listening = false);
      return;
    }
    setState(() {
      _listening = true;
      _voiceError = null;
    });
    final result = await PronunciationService.instance.listenOnce(
      timeout: const Duration(seconds: 8),
    );
    if (!mounted) return;
    setState(() => _listening = false);
    if (result.unavailable || result.error != null || !result.hasText) {
      setState(
        () => _voiceError = result.error ?? 'No word was recognised.',
      );
      return;
    }
    final words = PronunciationService.normalizeWords(result.text);
    final spoken = words.isNotEmpty ? words.first : result.text.trim();
    _controller.text = spoken;
    _lookup(spoken);
  }

  Future<void> _loadSuggestions(String query) async {
    setState(() {
      _loadingSuggestions = true;
      _suggestionError = null;
    });
    try {
      final combined = await widget.dictionary.suggestions(query);
      if (!mounted || _controller.text.trim() != query) return;
      setState(() => _suggestions = combined);
    } on DictionaryNetworkException catch (error) {
      if (!mounted || _controller.text.trim() != query) return;
      final local = widget.store.searchLocalWords(query);
      setState(() {
        _suggestions = local;
        _suggestionError = local.isEmpty ? error.message : null;
      });
    } finally {
      if (mounted && _controller.text.trim() == query) {
        setState(() => _loadingSuggestions = false);
      }
    }
  }

  Future<void> _lookup(String query) async {
    final word = query.trim();
    if (word.isEmpty) return;
    widget.progress?.recordLookup(word);
    _suggestionTimer?.cancel();
    FocusScope.of(context).unfocus();
    setState(() {
      _controller.text = word;
      _lastQuery = word;
      _isLoading = true;
      _showSuggestions = false;
      _entry = null;
      _errorMessage = null;
      _suggestionError = null;
      _canRetry = false;
      _suggestions = [];
    });
    try {
      final entry = await widget.dictionary.lookup(word);
      if (!mounted) return;
      setState(() => _entry = entry);
      if (entry.synonyms.isEmpty || entry.antonyms.isEmpty) {
        _enrichRelatedWords(entry, word);
      }
    } on DictionaryNotFoundException {
      var message = '“$word” wasn’t found in the dictionary.';
      try {
        final corrections = await widget.dictionary.spellingSuggestions(word);
        if (corrections.isNotEmpty) {
          message = 'No entry for “$word”. Did you mean one of these?';
          if (mounted) setState(() => _suggestions = corrections);
        }
      } on DictionaryNetworkException catch (error) {
        if (mounted) setState(() => _suggestionError = error.message);
      }
      if (mounted) setState(() => _errorMessage = message);
    } on DictionaryNetworkException catch (error) {
      if (mounted) {
        setState(() {
          _errorMessage = error.message;
          _canRetry = true;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Search failed: $error';
          _canRetry = true;
        });
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _enrichRelatedWords(WordEntry entry, String query) async {
    final related = await widget.dictionary.fetchRelatedWords(entry.word);
    if (!mounted || _lastQuery != query) return;
    if (related.synonyms.isEmpty && related.antonyms.isEmpty) return;
    final updated = entry.copyWith(
      extraSynonyms: {...entry.synonyms, ...related.synonyms}.toList(),
      extraAntonyms: {...entry.antonyms, ...related.antonyms}.toList(),
    );
    await widget.store.cacheWord(updated);
    if (mounted && _lastQuery == query) {
      setState(() => _entry = updated);
    }
  }

  Future<void> _toggleFavorite(WordEntry entry) async {
    await widget.store.toggleFavorite(entry);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return WordivaScaffoldBackdrop(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          const WordivaHeroBanner(
            eyebrow: 'SMART DICTIONARY',
            icon: Icons.travel_explore_rounded,
            title: 'Find your word',
            subtitle:
                'Search over 107,000 English words with simple meanings, phonetics, pronunciation, examples, and offline access.',
          ).animate().fade(duration: 280.ms).slideY(begin: 0.04, end: 0),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: Theme.of(context).brightness == Brightness.dark
                  ? null
                  : [
                      BoxShadow(
                        color: WordivaPalette.indigo.withValues(alpha: 0.07),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
            ),
            child: TextField(
              key: const ValueKey('word-search-input'),
              controller: _controller,
              focusNode: _focusNode,
              autofocus: widget.autoFocus,
              textInputAction: TextInputAction.search,
              onChanged: _onTextChanged,
              onSubmitted: _lookup,
              decoration: InputDecoration(
                hintText: 'Type any English word to explore',
                prefixIcon: Icon(Icons.search_rounded, color: scheme.primary),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      key: const ValueKey('word-search-voice'),
                      tooltip:
                          _listening ? 'Stop voice search' : 'Voice search',
                      color: _listening ? scheme.error : scheme.primary,
                      onPressed: _voiceLookup,
                      icon: Icon(
                        _listening ? Icons.stop_rounded : Icons.mic_none_rounded,
                      ),
                    ),
                    if (_controller.text.isNotEmpty)
                      IconButton(
                        key: const ValueKey('word-search-clear'),
                        tooltip: 'Clear search',
                        onPressed: _clearSearch,
                        icon: const Icon(Icons.close_rounded),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: IconButton.filled(
                        key: const ValueKey('word-search-submit'),
                        tooltip: 'Search word',
                        style: IconButton.styleFrom(
                          backgroundColor: scheme.primary,
                          foregroundColor: scheme.onPrimary,
                        ),
                        onPressed: () => _lookup(_controller.text),
                        icon: const Icon(Icons.arrow_forward_rounded, size: 19),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_voiceError != null) ...[
            const SizedBox(height: 8),
            Text(
              _voiceError!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.error,
              ),
            ),
          ],
          if (_isLoading) ...[
            const SizedBox(height: 26),
            const Center(child: CircularProgressIndicator()),
          ],
          if (_showSuggestions && !_isLoading) ...[
            const SizedBox(height: 16),
            if (_loadingSuggestions)
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: const LinearProgressIndicator(minHeight: 3),
              )
            else if (_suggestions.isNotEmpty)
              _SuggestionList(
                title: 'Suggestions',
                words: _suggestions,
                onSelected: _lookup,
              )
            else if (_suggestionError != null)
              Text(
                _suggestionError!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.error,
                ),
              )
            else if (_controller.text.trim().isEmpty &&
                widget.store.recentWords.isNotEmpty)
              _SuggestionList(
                title: 'Recent searches',
                words: widget.store.recentWords,
                onSelected: _lookup,
              ),
          ],
          if (_errorMessage != null) ...[
            const SizedBox(height: 18),
            WordivaElevatedCard(
              color: scheme.errorContainer,
              borderColor: scheme.error.withValues(alpha: 0.25),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        color: scheme.onErrorContainer,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onErrorContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_canRetry && _lastQuery != null) ...[
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () => _lookup(_lastQuery!),
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Retry'),
                    ),
                  ],
                ],
              ),
            ),
            if (_suggestions.isNotEmpty) ...[
              const SizedBox(height: 12),
              _SuggestionList(
                title: 'Did you mean?',
                words: _suggestions,
                onSelected: _lookup,
                highlight: true,
              ),
            ],
            if (_suggestionError != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _suggestionError!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.error,
                  ),
                ),
              ),
          ],
          if (_entry case final entry?) ...[
            const SizedBox(height: 20),
            WordDetailCard(
              entry: entry,
              isFavorite: widget.store.isFavorite(entry.word),
              onFavoritePressed: () => _toggleFavorite(entry),
              onWordSelected: _lookup,
              onPracticeSpeaking: widget.onPracticeSpeaking,
            ).animate().fade(duration: 280.ms).slideY(begin: 0.04, end: 0),
          ],
          if (!_isLoading && _entry == null && _errorMessage == null) ...[
            if (!_showSuggestions && _controller.text.trim().isEmpty) ...[
              const SizedBox(height: 18),
              _SuggestionList(
                title: widget.store.recentWords.isNotEmpty
                    ? 'Recent searches'
                    : 'Try searching',
                words: widget.store.recentWords.isNotEmpty
                    ? widget.store.recentWords
                    : _starterWords,
                onSelected: _lookup,
              ),
            ] else if (_showSuggestions &&
                _controller.text.trim().isEmpty &&
                widget.store.recentWords.isEmpty &&
                _suggestions.isEmpty) ...[
              const SizedBox(height: 6),
              _SuggestionList(
                title: 'Try searching',
                words: _starterWords,
                onSelected: _lookup,
              ),
            ],
            const SizedBox(height: 22),
            const _SearchHint(
              icon: Icons.menu_book_rounded,
              text:
                  'Simple explanations, phonetics, pronunciation, examples, synonyms, and offline dictionary support.',
            ),
          ],
        ],
      ),
    );
  }
}

class _SuggestionList extends StatelessWidget {
  const _SuggestionList({
    required this.title,
    required this.words,
    required this.onSelected,
    this.highlight = false,
  });

  final String title;
  final List<String> words;
  final ValueChanged<String> onSelected;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              Icon(
                highlight ? Icons.spellcheck_rounded : Icons.auto_awesome,
                size: 17,
                color: scheme.primary,
              ),
              const SizedBox(width: 7),
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: words
              .map(
                (word) => ActionChip(
                  avatar: Icon(
                    Icons.search_rounded,
                    size: 16,
                    color: scheme.primary,
                  ),
                  label: Text(word),
                  onPressed: () => onSelected(word),
                ),
              )
              .toList(),
        ),
      ],
    );
    return WordivaElevatedCard(
      padding: const EdgeInsets.all(16),
      radius: 20,
      color: highlight
          ? scheme.secondaryContainer.withValues(alpha: 0.55)
          : scheme.surfaceContainerLow,
      borderColor: highlight ? scheme.secondary.withValues(alpha: 0.35) : null,
      child: content,
    );
  }
}

class _SearchHint extends StatelessWidget {
  const _SearchHint({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return WordivaElevatedCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: WordivaGradients.softTint(scheme),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, size: 22, color: scheme.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
