import 'package:flutter_animate/flutter_animate.dart';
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
import 'widgets/wordiva_ui.dart';

final ColorScheme _lightColorScheme = ColorScheme.fromSeed(
  seedColor: WordivaPalette.indigo,
  brightness: Brightness.light,
).copyWith(
  primary: WordivaPalette.indigo,
  onPrimary: Colors.white,
  primaryContainer: const Color(0xFFE3E7FF),
  onPrimaryContainer: WordivaPalette.deepNavy,
  secondary: WordivaPalette.purple,
  onSecondary: Colors.white,
  secondaryContainer: WordivaPalette.lavender,
  onSecondaryContainer: const Color(0xFF28156B),
  tertiary: const Color(0xFF5640C7),
  onTertiary: Colors.white,
  tertiaryContainer: const Color(0xFFEAE5FF),
  onTertiaryContainer: const Color(0xFF1E1459),
  surface: WordivaPalette.iceSurface,
  onSurface: const Color(0xFF131B36),
  onSurfaceVariant: const Color(0xFF56607E),
  surfaceContainerLow: Colors.white,
  surfaceContainerHighest: const Color(0xFFE7EAF6),
  outline: const Color(0xFF838CA8),
  outlineVariant: const Color(0xFFD9DEF0),
  error: const Color(0xFFD64564),
  errorContainer: const Color(0xFFFFE5EB),
  onErrorContainer: const Color(0xFF691229),
);

final ColorScheme _darkColorScheme = ColorScheme.fromSeed(
  seedColor: const Color(0xFF9AA8FF),
  brightness: Brightness.dark,
).copyWith(
  primary: const Color(0xFFB5C2FF),
  onPrimary: const Color(0xFF0D1B4C),
  primaryContainer: const Color(0xFF233270),
  onPrimaryContainer: const Color(0xFFE3E7FF),
  secondary: const Color(0xFFCDBBFF),
  onSecondary: const Color(0xFF2B1763),
  secondaryContainer: const Color(0xFF3E2B70),
  onSecondaryContainer: const Color(0xFFEEE9FF),
  tertiary: const Color(0xFFB6A5FF),
  onTertiary: const Color(0xFF201259),
  tertiaryContainer: const Color(0xFF312569),
  onTertiaryContainer: const Color(0xFFE9E4FF),
  surface: const Color(0xFF0B1226),
  onSurface: const Color(0xFFEDF0FA),
  onSurfaceVariant: const Color(0xFFB0B8D4),
  surfaceContainerLow: const Color(0xFF141D38),
  surfaceContainerHighest: const Color(0xFF253052),
  outline: const Color(0xFF6B7596),
  outlineVariant: const Color(0xFF313D61),
  error: const Color(0xFFFF8AA0),
  errorContainer: const Color(0xFF591828),
  onErrorContainer: const Color(0xFFFFDDE4),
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
      body: Container(
        decoration: const BoxDecoration(gradient: WordivaGradients.hero),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.24),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.22),
                        blurRadius: 32,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  child: const WordivaLogo(size: 86),
                )
                    .animate()
                    .fade(duration: 380.ms)
                    .scale(
                      begin: const Offset(0.92, 0.92),
                      end: const Offset(1, 1),
                      curve: Curves.easeOutBack,
                    ),
                const SizedBox(height: 20),
                Text(
                  'Wordiva',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Learn • Practice • Grow',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: Colors.white.withValues(alpha: 0.86),
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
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

  void _onDestinationSelected(int index) {
    if (index == 1) {
      _openSearch(null);
    } else {
      setState(() => _selectedIndex = index);
    }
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
      home: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 920;
          final activeTheme = Theme.of(context);
          final scheme = activeTheme.colorScheme;
          final content = SafeArea(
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
          );

          return Scaffold(
            appBar: AppBar(
              titleSpacing: 16,
              backgroundColor: scheme.surfaceContainerLow.withValues(alpha: 0.9),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Divider(
                  height: 1,
                  color: scheme.outlineVariant.withValues(alpha: 0.45),
                ),
              ),
              title: const WordivaBrandMark(logoSize: 28, gap: 10),
              actions: [
                IconButton.filledTonal(
                  key: const ValueKey('appbar-search-button'),
                  tooltip: 'Search words',
                  style: IconButton.styleFrom(
                    backgroundColor: scheme.primaryContainer.withValues(
                      alpha: 0.7,
                    ),
                    foregroundColor: scheme.onPrimaryContainer,
                  ),
                  onPressed: () => _openSearch(null),
                  icon: const Icon(Icons.search_rounded, size: 20),
                ),
                const SizedBox(width: 6),
                IconButton.filledTonal(
                  tooltip: _themeMode == ThemeMode.dark
                      ? 'Switch to light mode'
                      : 'Switch to dark mode',
                  style: IconButton.styleFrom(
                    backgroundColor: scheme.secondaryContainer.withValues(
                      alpha: 0.7,
                    ),
                    foregroundColor: scheme.onSecondaryContainer,
                  ),
                  onPressed: _toggleTheme,
                  icon: Icon(
                    _themeMode == ThemeMode.dark
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 6),
                IconButton(
                  tooltip: 'Sign out',
                  onPressed: _signOut,
                  icon: const Icon(Icons.logout_rounded, size: 20),
                ),
                const SizedBox(width: 8),
              ],
            ),
            body: isDesktop
                ? Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerLow,
                          border: Border(
                            right: BorderSide(
                              color: scheme.outlineVariant.withValues(
                                alpha: 0.45,
                              ),
                            ),
                          ),
                        ),
                        child: NavigationRail(
                          selectedIndex: _selectedIndex,
                          onDestinationSelected: _onDestinationSelected,
                          backgroundColor: Colors.transparent,
                          indicatorColor: scheme.primaryContainer,
                          labelType: NavigationRailLabelType.all,
                          leading: const SizedBox(height: 8),
                          destinations: const [
                            NavigationRailDestination(
                              icon: Icon(Icons.dashboard_outlined),
                              selectedIcon: Icon(Icons.dashboard_rounded),
                              label: Text('Home'),
                            ),
                            NavigationRailDestination(
                              icon: Icon(Icons.search_rounded),
                              label: Text('Search'),
                            ),
                            NavigationRailDestination(
                              icon: Icon(Icons.auto_stories_outlined),
                              selectedIcon: Icon(Icons.auto_stories_rounded),
                              label: Text('Learn'),
                            ),
                            NavigationRailDestination(
                              icon: Icon(Icons.chat_bubble_outline_rounded),
                              selectedIcon: Icon(Icons.chat_bubble_rounded),
                              label: Text('Practice'),
                            ),
                            NavigationRailDestination(
                              icon: Icon(Icons.bookmarks_outlined),
                              selectedIcon: Icon(Icons.bookmarks_rounded),
                              label: Text('Saved'),
                            ),
                          ],
                        ),
                      ),
                      Expanded(child: content),
                    ],
                  )
                : content,
            bottomNavigationBar: isDesktop
                ? null
                : Container(
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLow,
                      border: Border(
                        top: BorderSide(
                          color: scheme.outlineVariant.withValues(alpha: 0.45),
                        ),
                      ),
                    ),
                    child: NavigationBar(
                      selectedIndex: _selectedIndex,
                      onDestinationSelected: _onDestinationSelected,
                      destinations: const [
                        NavigationDestination(
                          icon: Icon(Icons.dashboard_outlined),
                          selectedIcon: Icon(Icons.dashboard_rounded),
                          label: 'Home',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.search_rounded),
                          label: 'Search',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.auto_stories_outlined),
                          selectedIcon: Icon(Icons.auto_stories_rounded),
                          label: 'Learn',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.chat_bubble_outline_rounded),
                          selectedIcon: Icon(Icons.chat_bubble_rounded),
                          label: 'Practice',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.bookmarks_outlined),
                          selectedIcon: Icon(Icons.bookmarks_rounded),
                          label: 'Saved',
                        ),
                      ],
                    ),
                  ),
          );
        },
      ),
    );
  }
}

ThemeData _buildWordivaTheme(ColorScheme scheme) {
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  final text = base.textTheme.copyWith(
    headlineSmall: base.textTheme.headlineSmall?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.4,
      color: scheme.onSurface,
    ),
    headlineMedium: base.textTheme.headlineMedium?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
      color: scheme.onSurface,
    ),
    titleLarge: base.textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
      color: scheme.onSurface,
    ),
    titleMedium: base.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w600,
      color: scheme.onSurface,
    ),
    bodyLarge: base.textTheme.bodyLarge?.copyWith(height: 1.48),
    bodyMedium: base.textTheme.bodyMedium?.copyWith(height: 1.48),
  );
  return base.copyWith(
    textTheme: text,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: text.titleLarge?.copyWith(fontSize: 20),
      iconTheme: IconThemeData(color: scheme.onSurface),
    ),
    cardTheme: CardThemeData(
      color: scheme.surfaceContainerLow,
      elevation: 0,
      margin: EdgeInsets.zero,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.48)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerLow,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      hintStyle: TextStyle(color: scheme.onSurfaceVariant.withValues(alpha: 0.8)),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.8)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.primary, width: 1.7),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        side: BorderSide(color: scheme.outlineVariant),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      labelStyle: TextStyle(color: scheme.onSurface, fontWeight: FontWeight.w500),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.transparent,
      elevation: 0,
      height: 72,
      indicatorColor: scheme.primaryContainer,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 12,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          color: states.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.onSurfaceVariant,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.onSurfaceVariant,
        ),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      selectedIconTheme: IconThemeData(color: scheme.primary),
      unselectedIconTheme: IconThemeData(color: scheme.onSurfaceVariant),
      selectedLabelTextStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: scheme.primary,
      ),
      unselectedLabelTextStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: scheme.onSurfaceVariant,
      ),
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant.withValues(alpha: 0.6),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}
