import 'package:material_ui/material_ui.dart';

/// Shared navy blue, indigo, purple, and white visual system for Wordiva.
class WordivaPalette {
  const WordivaPalette._();

  static const Color deepNavy = Color(0xFF0E1A3D);
  static const Color navy = Color(0xFF16275A);
  static const Color indigo = Color(0xFF3447B8);
  static const Color royalBlue = Color(0xFF4254D0);
  static const Color purple = Color(0xFF7552F2);
  static const Color lavender = Color(0xFFEEE9FF);
  static const Color iceSurface = Color(0xFFF6F7FC);

  static const Color success = Color(0xFF158A68);
  static const Color successLightContainer = Color(0xFFE3F6EF);
  static const Color onSuccessLightContainer = Color(0xFF0D4E3B);
  static const Color successDarkContainer = Color(0xFF153D33);
  static const Color onSuccessDarkContainer = Color(0xFF9DEFD4);

  static Color successContainer(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? successDarkContainer
      : successLightContainer;

  static Color onSuccessContainer(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? onSuccessDarkContainer
      : onSuccessLightContainer;

  static Color successAccent(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? onSuccessDarkContainer
      : success;
}

class WordivaGradients {
  const WordivaGradients._();

  static const LinearGradient hero = LinearGradient(
    colors: [
      WordivaPalette.deepNavy,
      WordivaPalette.indigo,
      WordivaPalette.purple,
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardAccent = LinearGradient(
    colors: [
      WordivaPalette.navy,
      WordivaPalette.royalBlue,
      WordivaPalette.purple,
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient subtleSurface(ColorScheme scheme) => LinearGradient(
    colors: [
      scheme.surface,
      scheme.primaryContainer.withValues(alpha: 0.16),
      scheme.secondaryContainer.withValues(alpha: 0.16),
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static LinearGradient softTint(ColorScheme scheme) => LinearGradient(
    colors: [
      scheme.primaryContainer.withValues(alpha: 0.72),
      scheme.secondaryContainer.withValues(alpha: 0.68),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class WordivaScaffoldBackdrop extends StatelessWidget {
  const WordivaScaffoldBackdrop({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: WordivaGradients.subtleSurface(Theme.of(context).colorScheme),
    ),
    child: child,
  );
}

class WordivaHeroBanner extends StatelessWidget {
  const WordivaHeroBanner({
    required this.title,
    required this.subtitle,
    this.eyebrow,
    this.icon,
    this.trailing,
    this.bottom,
    this.padding = const EdgeInsets.all(22),
    this.radius = 24,
    super.key,
  });

  final String title;
  final String subtitle;
  final String? eyebrow;
  final IconData? icon;
  final Widget? trailing;
  final Widget? bottom;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        gradient: WordivaGradients.hero,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: WordivaPalette.indigo.withValues(alpha: 0.24),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Stack(
          children: [
            Positioned(
              right: -28,
              top: -32,
              child: _DecorativeGlow(
                size: 140,
                color: Colors.white.withValues(alpha: 0.09),
              ),
            ),
            Positioned(
              left: -24,
              bottom: -44,
              child: _DecorativeGlow(
                size: 120,
                color: const Color(0xFFB59DFF).withValues(alpha: 0.14),
              ),
            ),
            Padding(
              padding: padding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (icon != null) ...[
                        Container(
                          width: 44,
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.22),
                            ),
                          ),
                          child: Icon(icon, color: Colors.white, size: 22),
                        ),
                        const SizedBox(width: 14),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (eyebrow != null) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  eyebrow!,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.9,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                            ],
                            Text(
                              title,
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              subtitle,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: Colors.white.withValues(alpha: 0.88),
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (trailing != null) ...[
                        const SizedBox(width: 10),
                        trailing!,
                      ],
                    ],
                  ),
                  if (bottom != null) ...[
                    const SizedBox(height: 16),
                    bottom!,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WordivaElevatedCard extends StatelessWidget {
  const WordivaElevatedCard({
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.radius = 22,
    this.onTap,
    this.borderColor,
    this.color,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final Color? borderColor;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: color ?? scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: borderColor ?? scheme.outlineVariant.withValues(alpha: 0.5),
        ),
        boxShadow: dark
            ? null
            : [
                BoxShadow(
                  color: WordivaPalette.deepNavy.withValues(alpha: 0.045),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(radius),
        clipBehavior: Clip.antiAlias,
        child: onTap == null
            ? Padding(padding: padding, child: child)
            : InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(radius),
                child: Padding(padding: padding, child: child),
              ),
      ),
    );
  }
}

class WordivaPillBadge extends StatelessWidget {
  const WordivaPillBadge({
    required this.label,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    super.key,
  });

  final String label;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fg = foregroundColor ?? scheme.onPrimaryContainer;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor ?? scheme.primaryContainer,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _DecorativeGlow extends StatelessWidget {
  const _DecorativeGlow({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}
