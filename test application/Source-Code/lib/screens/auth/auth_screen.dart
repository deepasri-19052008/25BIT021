import 'package:material_ui/material_ui.dart';

import '../../data/local_word_store.dart';
import '../../models/user_profile.dart';
import '../../widgets/wordiva_brand.dart';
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
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 900;
          final panel = ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: AuthPanel(
              store: store,
              initialMode: initialMode,
              onAuthenticated: onAuthenticated,
            ),
          );
          if (wide) {
            return Row(
              children: [
                Expanded(
                  flex: 45,
                  child: _AuthHero(onToggleTheme: onToggleTheme),
                ),
                Expanded(
                  flex: 55,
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
              16,
              16,
              24 + MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Column(
              children: [
                _CompactAuthHeader(onToggleTheme: onToggleTheme),
                const SizedBox(height: 16),
                panel,
              ],
            ),
          );
        },
      ),
    ),
  );
}

class _CompactAuthHeader extends StatelessWidget {
  const _CompactAuthHeader({this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(14),
          ),
          child: WordivaLogo(size: 38),
        ),
        const SizedBox(width: 10),
        Text(
          'Wordiva',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const Spacer(),
        if (onToggleTheme != null)
          IconButton(
            tooltip: 'Toggle theme',
            onPressed: onToggleTheme,
            icon: const Icon(Icons.dark_mode_outlined),
          ),
      ],
    );
  }
}

class _AuthHero extends StatelessWidget {
  const _AuthHero({this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary,
            theme.colorScheme.primary.withValues(alpha: 0.85),
            theme.colorScheme.tertiary,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -90,
            right: -70,
            child: _GlowCircle(size: 260, color: Colors.white.withValues(alpha: 0.09)),
          ),
          Positioned(
            bottom: -110,
            left: -60,
            child: _GlowCircle(size: 300, color: Colors.black.withValues(alpha: 0.08)),
          ),
          Padding(
            padding: const EdgeInsets.all(36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: WordivaLogo(size: 42),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Wordiva',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    if (onToggleTheme != null)
                      IconButton(
                        tooltip: 'Toggle theme',
                        color: Colors.white,
                        onPressed: onToggleTheme,
                        icon: const Icon(Icons.dark_mode_outlined),
                      ),
                  ],
                ),
                const Spacer(),
                Text(
                  'A little better\nevery day.',
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    height: 1.12,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Build your vocabulary, hear real pronunciation, and find your voice in English.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: Colors.white.withValues(alpha: 0.88),
                  ),
                ),
                const SizedBox(height: 28),
                for (final feature in [
                  (Icons.menu_book_outlined, 'Meanings in simple English'),
                  (Icons.headphones_outlined, 'Pronunciation & examples'),
                  (Icons.quiz_outlined, '8-question topic quizzes'),
                  (Icons.chat_bubble_outline, 'Everyday conversation practice'),
                ]) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(feature.$1, size: 18,
                              color: Colors.white),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          feature.$2,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const Spacer(),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    children: [
                      WordivaAppIcon(size: 44, radius: 12),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Word of the day',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            const Text(
                              'serendipity',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'A happy accident; finding something good by chance.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.86),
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
