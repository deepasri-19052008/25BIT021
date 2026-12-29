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
        color: Theme.of(context).colorScheme.primary,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Text(
        'W',
        style: TextStyle(
          color: Theme.of(context).colorScheme.onPrimary,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.55,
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
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
          color: onDark ? Colors.white : theme.colorScheme.onSurface,
        );
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: onDark
                  ? Colors.white
                  : theme.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(logoSize * 0.3),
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
