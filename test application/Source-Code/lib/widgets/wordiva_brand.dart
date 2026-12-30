import 'package:material_ui/material_ui.dart';

class WordivaLogo extends StatelessWidget {
  const WordivaLogo({this.size = 40, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/icon/logo.png.png',
    width: size,
    height: size,
    fit: BoxFit.contain,
    filterQuality: FilterQuality.high,
    errorBuilder: (context, error, stackTrace) => Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF121F45), Color(0xFF3B4EC9), Color(0xFF7A5AF8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Text(
        'W',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.52,
        ),
      ),
    ),
  );
}

class WordivaAppIcon extends StatelessWidget {
  const WordivaAppIcon({this.size = 40, this.radius = 12, super.key});

  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: Image.asset(
      'assets/icon/app_icon.png',
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => WordivaLogo(size: size),
    ),
  );
}

class WordivaBrandMark extends StatelessWidget {
  const WordivaBrandMark({
    this.logoSize = 36,
    this.textStyle,
    this.gap = 10,
    this.onDark = false,
    super.key,
  });

  final double logoSize;
  final TextStyle? textStyle;
  final double gap;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style =
        textStyle ??
        TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
          color: onDark ? Colors.white : theme.colorScheme.onSurface,
        );
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: onDark ? Colors.white.withValues(alpha: 0.96) : theme.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(logoSize * 0.34),
              border: Border.all(
                color: onDark ? Colors.white.withValues(alpha: 0.25) : theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
              ),
              boxShadow: [
                BoxShadow(
                  color: (onDark ? Colors.black : theme.colorScheme.primary).withValues(alpha: 0.10),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: WordivaLogo(size: logoSize),
          ),
          SizedBox(width: gap),
          Text('Wordiva', style: style),
        ],
      ),
    );
  }
}
