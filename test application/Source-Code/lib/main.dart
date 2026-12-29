import 'package:material_ui/material_ui.dart';

import 'data/learning_progress.dart';
import 'data/local_word_store.dart';
import 'models/user_profile.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/games/fill_blanks_screen.dart';
import 'screens/games/matching_screen.dart';
import 'screens/home_screen.dart';
import 'screens/learn_screen.dart';
import 'screens/practice/interview_screen.dart';
import 'screens/practice/speaking_screen.dart';
import 'screens/practice_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/saved_screen.dart';
import 'screens/search_screen.dart';
import 'services/dictionary_service.dart';
import 'widgets/wordiva_brand.dart';

final ColorScheme _lightColorScheme = ColorScheme.fromSeed(
  seedColor: const Color(0xFF167D76),
  brightness: Brightness.light,
);

final ColorScheme _darkColorScheme = ColorScheme.fromSeed(
  seedColor: const Color(0xFF75D3C5),
  brightness: Brightness.dark,
);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const WordivaBootstrapper());
}

class WordivaSplashScreen extends StatelessWidget {
  const WordivaSplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        child: Center(
          child: WordivaBrandMark(
            logoSize: 84,
            gap: 16,
            textStyle: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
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
          title: 'Wordiva',
          debugShowCheckedModeBanner: false,
          theme: _buildWordivaTheme(_lightColorScheme),
          darkTheme: _buildWordivaTheme(_darkColorScheme),
          home: Scaffold(
            body: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const WordivaLogo(size: 64),
                      const SizedBox(height: 16),
                      Text(
                        'Wordiva could not start: ${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }
      if (!snapshot.hasData) {
        return MaterialApp(
          title: 'Wordiva',
          debugShowCheckedModeBanner: false,
          theme: _buildWordivaTheme(_lightColorScheme),
          darkTheme: _buildWordivaTheme(_darkColorScheme),
          home: const WordivaSplashScreen(),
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
  const _BootstrapData({required this.store, required this.progress});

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
  late final DictionaryService _dictionary =
      widget.dictionary ?? DictionaryService(store: widget.store);
  late final LearningProgressStore _progress =
      widget.progress ?? LearningProgressStore();
  late ThemeMode _themeMode = widget.store.isDarkMode
      ? ThemeMode.dark
      : ThemeMode.light;
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  bool _showAuth = false;
  String? _displayName;
  int _selectedIndex = 0;
  int _searchKey = 0;
  String? _initialQuery;
  final List<ScrollController> _pageScrollControllers = List.generate(
    5,
    (_) => ScrollController(),
  );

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

  void _openQuiz([String? topic]) {
    _navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => QuizScreen(
          topic: topic,
          progress: _progress,
          onSearch: _openSearch,
        ),
      ),
    );
  }

  void _openBlanks([String? topic]) {
    _navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => FillBlanksScreen(
          topic: topic,
          progress: _progress,
          onSearch: _openSearch,
        ),
      ),
    );
  }

  void _openMatching([String? topic]) {
    _navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => MatchingScreen(
          topic: topic,
          progress: _progress,
          onSearch: _openSearch,
        ),
      ),
    );
  }

  void _openSpeaking({String? text, String? title}) {
    _navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => SpeakingScreen(
          progress: _progress,
          initialText: text,
          initialTitle: title,
          onSearch: _openSearch,
        ),
      ),
    );
  }

  void _openInterview() {
    _navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => InterviewScreen(
          progress: _progress,
          onSearch: _openSearch,
        ),
      ),
    );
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
    final theme = _buildWordivaTheme(_lightColorScheme);
    final darkTheme = _buildWordivaTheme(_darkColorScheme);

    if (_showAuth) {
      return MaterialApp(
        title: 'Wordiva',
        navigatorKey: _navigatorKey,
        debugShowCheckedModeBanner: false,
        initialRoute: '/',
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
        onOpenPractice: () => setState(() => _selectedIndex = 3),
        onOpenQuiz: () => _openQuiz(),
        onOpenBlanks: () => _openBlanks(),
        onOpenMatch: () => _openMatching(),
        onOpenSpeaking: () => _openSpeaking(),
        onOpenInterview: _openInterview,
        onOpenProgress: () => setState(() => _selectedIndex = 4),
        onOpenSaved: () => setState(() => _selectedIndex = 4),
        displayName: _displayName,
      ),
      SearchScreen(
        key: ValueKey(_searchKey),
        store: widget.store,
        dictionary: _dictionary,
        initialQuery: _initialQuery,
        progress: _progress,
        onPracticeSpeaking: (word) => _openSpeaking(text: word),
      ),
      LearnScreen(
        progress: _progress,
        store: widget.store,
        onSearch: (word) => _openSearch(word),
        onOpenPractice: () => setState(() => _selectedIndex = 3),
      ),
      PracticeScreen(
        progress: _progress,
        onSearch: (phrase) => _openSearch(phrase),
      ),
      SavedScreen(
        store: widget.store,
        progress: _progress,
        onSearch: (word) => _openSearch(word),
      ),
    ];

    return MaterialApp(
      title: 'Wordiva',
      navigatorKey: _navigatorKey,
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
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
}

ThemeData _buildWordivaTheme(ColorScheme scheme) => ThemeData(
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
