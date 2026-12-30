import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/local_word_store.dart';
import '../../models/user_profile.dart';
import '../../widgets/wordiva_brand.dart';
import '../../widgets/wordiva_ui.dart';
import 'auth_panel.dart';

export 'auth_panel.dart' show AuthMode;

class AuthScreen extends StatelessWidget {
  const AuthScreen({
    required this.store,
    required this.onAuthenticated,
    this.initialMode = AuthMode.login,
    this.onToggleTheme,
    this.isDarkMode = false,
    super.key,
  });

  final LocalWordStore store;
  final ValueChanged<UserProfile> onAuthenticated;
  final AuthMode initialMode;
  final VoidCallback? onToggleTheme;
  final bool isDarkMode;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: WordivaGradients.subtleSurface(scheme),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 900;
              final panel = ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 470),
                child: AuthPanel(
                  store: store,
                  initialMode: initialMode,
                  onAuthenticated: onAuthenticated,
                ).animate().fade(duration: 320.ms).slideY(begin: 0.04, end: 0),
              );
              if (wide) {
                return Row(
                  children: [
                    Expanded(
                      flex: 46,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(22, 22, 0, 22),
                        child: _AuthHero(
                          onToggleTheme: onToggleTheme,
                          isDarkMode: isDarkMode,
                        ).animate().fade(duration: 340.ms),
                      ),
                    ),
                    Expanded(
                      flex: 54,
                      child: Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(32, 28, 32, 28),
                          child: panel,
                        ),
                      ),
                    ),
                  ],
                );
              }
              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  16,
                  14,
                  16,
                  24 + MediaQuery.viewInsetsOf(context).bottom,
                ),
                child: Column(
                  children: [
                    _CompactAuthBanner(
                      onToggleTheme: onToggleTheme,
                      isDarkMode: isDarkMode,
                    ).animate().fade(duration: 280.ms),
                    const SizedBox(height: 16),
                    panel,
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CompactAuthBanner extends StatelessWidget {
  const _CompactAuthBanner({this.onToggleTheme, this.isDarkMode = false});

  final VoidCallback? onToggleTheme;
  final bool isDarkMode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: WordivaGradients.hero,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: WordivaPalette.indigo.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.96),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const WordivaLogo(size: 38),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Wordiva',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Learn • Practice • Grow',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (onToggleTheme != null)
            IconButton.filled(
              tooltip: isDarkMode ? 'Switch to light mode' : 'Switch to dark mode',
              style: IconButton.styleFrom(
                backgroundColor: Colors.white.withValues(alpha: 0.16),
                foregroundColor: Colors.white,
              ),
              onPressed: onToggleTheme,
              icon: Icon(
                isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                size: 20,
              ),
            ),
        ],
      ),
    );
  }
}

class _AuthHero extends StatelessWidget {
  const _AuthHero({this.onToggleTheme, this.isDarkMode = false});

  final VoidCallback? onToggleTheme;
  final bool isDarkMode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: WordivaGradients.hero,
        boxShadow: [
          BoxShadow(
            color: WordivaPalette.indigo.withValues(alpha: 0.34),
            blurRadius: 36,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: Stack(
          children: [
            Positioned(
              top: -90,
              right: -70,
              child: _GlowCircle(
                size: 260,
                color: Colors.white.withValues(alpha: 0.10),
              ),
            ),
            Positioned(
              bottom: -110,
              left: -60,
              child: _GlowCircle(
                size: 300,
                color: Colors.black.withValues(alpha: 0.10),
              ),
            ),
            Positioned(
              top: 140,
              right: 30,
              child: _GlowCircle(
                size: 120,
                color: const Color(0xFFB9A7FF).withValues(alpha: 0.18),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(34),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.96),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.14),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const WordivaLogo(size: 42),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Wordiva',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const Spacer(),
                      if (onToggleTheme != null)
                        IconButton.filled(
                          tooltip: isDarkMode
                              ? 'Switch to light mode'
                              : 'Switch to dark mode',
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.white.withValues(alpha: 0.16),
                            foregroundColor: Colors.white,
                          ),
                          onPressed: onToggleTheme,
                          icon: Icon(
                            isDarkMode
                                ? Icons.light_mode_outlined
                                : Icons.dark_mode_outlined,
                          ),
                        ),
                    ],
                  ),
                  const Spacer(),
                  const WordivaPillBadge(
                    label: 'ENGLISH & COMMUNICATION',
                    icon: Icons.auto_awesome,
                    backgroundColor: Color(0x24FFFFFF),
                    foregroundColor: Colors.white,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'A little better\nevery day.',
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      height: 1.08,
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Text(
                      'Build your vocabulary, hear real pronunciation, and find your voice in English with a focused learning experience.',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: Colors.white.withValues(alpha: 0.88),
                        height: 1.48,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  for (final feature in [
                    (Icons.menu_book_rounded, 'Meanings in simple, clear English'),
                    (Icons.graphic_eq_rounded, 'Natural pronunciation & examples'),
                    (Icons.quiz_outlined, '8-question topic quizzes & review'),
                    (Icons.forum_outlined, 'Real-life communication practice'),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 11),
                      child: Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.16),
                              ),
                            ),
                            child: Icon(feature.$1, size: 17, color: Colors.white),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              feature.$2,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0.18),
                          Colors.white.withValues(alpha: 0.08),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        const WordivaAppIcon(size: 46, radius: 14),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'WORD OF THE DAY',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.75),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.9,
                                ),
                              ),
                              const SizedBox(height: 3),
                              const Text(
                                'serendipity',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'A happy accident; finding something good by chance.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.86),
                                  height: 1.38,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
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
