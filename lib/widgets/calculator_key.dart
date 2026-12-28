import 'package:material_ui/material_ui.dart';

import '../calculator/theme.dart';

enum KeyRole { number, functionKey, operator, equals, shortcut }

class CalculatorKey extends StatelessWidget {
  const CalculatorKey({
    super.key,
    required this.label,
    required this.onPressed,
    this.role = KeyRole.number,
    this.caption,
    this.fontSize = 26,
    this.flex = 1,
    this.icon,
  });

  final String label;
  final String? caption;
  final KeyRole role;
  final VoidCallback onPressed;
  final double fontSize;
  final int flex;
  final IconData? icon;

  ({Color background, Color foreground}) _colors(CalculatorColors palette) {
    switch (role) {
      case KeyRole.number:
        return (background: palette.numberKey, foreground: palette.onNumberKey);
      case KeyRole.functionKey:
        return (
          background: palette.functionKey,
          foreground: palette.onFunctionKey
        );
      case KeyRole.operator:
        return (
          background: palette.operatorKey,
          foreground: palette.onOperatorKey
        );
      case KeyRole.equals:
        return (background: palette.equalsKey, foreground: palette.onEqualsKey);
      case KeyRole.shortcut:
        return (
          background: palette.surface,
          foreground: palette.displayText
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<CalculatorColors>()!;
    final colors = _colors(palette);

    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Semantics(
          button: true,
          label: caption == null ? label : '$label ($caption)',
          child: Material(
            color: colors.background,
            borderRadius: BorderRadius.circular(18),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              borderRadius: BorderRadius.circular(18),
              child: Center(
                child: caption == null
                    ? icon == null
                        ? FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              label,
                              style: TextStyle(
                                fontSize: fontSize,
                                fontWeight:
                                    role == KeyRole.equals ? FontWeight.w800 : FontWeight.w600,
                                color: colors.foreground,
                              ),
                            ),
                          )
                        : Icon(icon, size: fontSize, color: colors.foreground)
                    : FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              label,
                              style: TextStyle(
                                fontSize: fontSize * 0.82,
                                fontWeight: FontWeight.w700,
                                color: colors.foreground,
                              ),
                            ),
                            Text(
                              caption!,
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w500,
                                color:
                                    colors.foreground.withValues(alpha: 0.72),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
