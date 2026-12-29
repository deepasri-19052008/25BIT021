import 'package:material_ui/material_ui.dart';

import 'data/learning_progress.dart';
import 'data/local_word_store.dart';
import 'models/user_profile.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/home_screen.dart';
import 'screens/learn_screen.dart';
import 'screens/practice_screen.dart';
import 'screens/saved_screen.dart';
import 'screens/search_screen.dart';
import 'services/dictionary_service.dart';
import 'widgets/wordiva_brand.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const WordivaBootstrapper());
}

class WordivaBootstrapper extends StatefulWidget {
  const WordivaBootstrapper({super.key});

  @override
  State<WordivaBootstrapper> createState() => _WordivaBootstrapperState();
}

class _WordivaBootstrapperState extends State<WordivaBootstrapper> {
  late final Future<_BootstrapData> _data = _load();

  Future<_BootstrapData> _load() async {
    final store = await LocalWordStore.create();
    final progress = await LearningProgressStore.create();
    return _BootstrapData(store: store, progress: progress);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<_BootstrapData>(
    future: _data,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return MaterialApp(
          home: Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Wordiva could not start: ${snapshot.error}'),
              ),
            ),
          ),
        );
      }
      if (!snapshot.hasData) {
        return const MaterialApp(
          home: Scaffold(body: Center(child: CircularProgressIndicator())),
        );
      }
      final data = snapshot.data!;
      return WordivaApp(
        store: data.store,
        progress: data.progress,
        requireAuth: !data.store.isSignedIn,
      );
    },
  );
}

class _BootstrapData {
  const _BootstrapData({
    required this.store,
    required this.progress,
  });

  final LocalWordStore store;
  final LearningProgressStore progress;
}

class WordivaApp extends StatefulWidget {
  const WordivaApp({
    required this.store,
    this.dictionary,
    this.progress,
    this.requireAuth = false,
    this.initialAuthMode = AuthMode.login,
    super.key,
  });

  final LocalWordStore store;
  final DictionaryService? dictionary;
  final LearningProgressStore? progress;
  final bool requireAuth;
  final AuthMode initialAuthMode;

  @override
  State<WordivaApp> createState() => _WordivaAppState();
}

class _WordivaAppState extends State<WordivaApp> {
  late final DictionaryService _dictionary = widget.dictionary ??
      DictionaryService(store: widget.store);
  late final LearningProgressStore _progress =
      widget.progress ?? LearningProgressStore();
  late ThemeMode _themeMode = widget.store.isDarkMode
      ? ThemeMode.dark
      : ThemeMode.light;
  bool _showAuth = false;
  String? _displayName;
  int _selectedIndex = 0;
  int _searchKey = 0;
  String? _initialQuery;
  final List<ScrollController> _pageScrollControllers =
      List.generate(5, (_) => ScrollController());

  @override
  void initState() {
    super.initState();
    _showAuth = widget.requireAuth;
    _displayName = widget.store.currentUser?.name;
  }

  @override
  void dispose() {
    for (final controller in _pageScrollControllers) {
      controller.dispose();
    }
    if (widget.dictionary == null) _dictionary.close();
    super.dispose();
  }

  void _openSearch(String? word) {
    setState(() {
      _selectedIndex = 1;
      _initialQuery = word;
      _searchKey++;
    });
  }

  Future<void> _toggleTheme() async {
    final isDark = _themeMode != ThemeMode.dark;
    setState(() => _themeMode = isDark ? ThemeMode.dark : ThemeMode.light);
    await widget.store.setDarkMode(isDark);
  }

  Future<void> _signOut() async {
    await widget.store.signOut();
    setState(() {
      _showAuth = true;
      _selectedIndex = 0;
      _displayName = null;
    });
  }

  void _onAuthenticated(UserProfile profile) {
    setState(() {
      _showAuth = false;
      _displayName = profile.name;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lightScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF167D76),
      brightness: Brightness.light,
    );
    final darkScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF75D3C5),
      brightness: Brightness.dark,
    );
    final theme = _buildTheme(lightScheme);
    final darkTheme = _buildTheme(darkScheme);

    if (_showAuth) {
      return MaterialApp(
        title: 'Wordiva',
        debugShowCheckedModeBanner: false,
        themeMode: _themeMode,
        theme: theme,
        darkTheme: darkTheme,
        home: AuthScreen(
          store: widget.store,
          initialMode: widget.initialAuthMode,
          onAuthenticated: _onAuthenticated,
          onToggleTheme: _toggleTheme,
          isDarkMode: _themeMode == ThemeMode.dark,
        ),
      );
    }

    final pages = [
      HomeScreen(
        store: widget.store,
        dictionary: _dictionary,
        progress: _progress,
        onSearch: _openSearch,
        onOpenLearn: () => setState(() => _selectedIndex = 2),
        onOpenPractice: () => setState(() => _selectedIndex = 4),
        displayName: _displayName,
      ),
      SearchScreen(
        key: ValueKey(_searchKey),
        store: widget.store,
        dictionary: _dictionary,
        initialQuery: _initialQuery,
        progress: _progress,
      ),
      LearnScreen(
        progress: _progress,
        onSearch: (word) => _openSearch(word),
        onOpenPractice: () => setState(() => _selectedIndex = 4),
      ),
      PracticeScreen(
        progress: _progress,
        onSearch: (phrase) => _openSearch(phrase),
      ),
      SavedScreen(store: widget.store, onSearch: (word) => _openSearch(word)),
    ];

    return MaterialApp(
      title: 'Wordiva',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: theme,
      darkTheme: darkTheme,
      home: Scaffold(
        appBar: AppBar(
          titleSpacing: 16,
          title: WordivaBrandMark(logoSize: 28, gap: 9),
          actions: [
            IconButton(
              key: const ValueKey('appbar-search-button'),
              tooltip: 'Search words',
              onPressed: () => _openSearch(null),
              icon: const Icon(Icons.search_outlined),
            ),
            IconButton(
              tooltip: _themeMode == ThemeMode.dark
                  ? 'Switch to light mode'
                  : 'Switch to dark mode',
              onPressed: _toggleTheme,
              icon: Icon(
                _themeMode == ThemeMode.dark
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
              ),
            ),
            IconButton(
              tooltip: 'Sign out',
              onPressed: _signOut,
              icon: const Icon(Icons.logout_outlined),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: IndexedStack(
                index: _selectedIndex,
                children: [
                  for (var i = 0; i < pages.length; i++)
                    PrimaryScrollController(
                      key: ValueKey('page-$i'),
                      controller: _pageScrollControllers[i],
                      child: pages[i],
                    ),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            if (index == 1) {
              _openSearch(null);
            } else {
              setState(() => _selectedIndex = index);
            }
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Home',
            ),
            NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
            NavigationDestination(
              icon: Icon(Icons.auto_stories_outlined),
              selectedIcon: Icon(Icons.auto_stories),
              label: 'Learn',
            ),
            NavigationDestination(
              icon: Icon(Icons.chat_bubble_outline),
              selectedIcon: Icon(Icons.chat_bubble),
              label: 'Practice',
            ),
            NavigationDestination(
              icon: Icon(Icons.bookmarks_outlined),
              selectedIcon: Icon(Icons.bookmarks),
              label: 'Saved',
            ),
          ],
        ),
      ),
    );
  }

  ThemeData _buildTheme(ColorScheme scheme) => ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: scheme.surfaceContainerLow,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.45)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerLow,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.primary, width: 1.6),
      ),
    ),
  );
}
