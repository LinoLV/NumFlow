import 'package:material_ui/material_ui.dart';

enum ThemeKind { simple, gradient }

class CalculatorColors extends ThemeExtension<CalculatorColors> {
  const CalculatorColors({
    required this.numberKey,
    required this.functionKey,
    required this.operatorKey,
    required this.equalsKey,
    required this.onNumberKey,
    required this.onFunctionKey,
    required this.onOperatorKey,
    required this.onEqualsKey,
    required this.surface,
    required this.border,
    required this.displayText,
    required this.mutedText,
    required this.accent,
    required this.gradient,
  });

  final Color numberKey;
  final Color functionKey;
  final Color operatorKey;
  final Color equalsKey;
  final Color onNumberKey;
  final Color onFunctionKey;
  final Color onOperatorKey;
  final Color onEqualsKey;
  final Color surface;
  final Color border;
  final Color displayText;
  final Color mutedText;
  final Color accent;
  final List<Color> gradient;

  @override
  CalculatorColors copyWith({
    Color? numberKey,
    Color? functionKey,
    Color? operatorKey,
    Color? equalsKey,
    Color? onNumberKey,
    Color? onFunctionKey,
    Color? onOperatorKey,
    Color? onEqualsKey,
    Color? surface,
    Color? border,
    Color? displayText,
    Color? mutedText,
    Color? accent,
    List<Color>? gradient,
  }) => CalculatorColors(
        numberKey: numberKey ?? this.numberKey,
        functionKey: functionKey ?? this.functionKey,
        operatorKey: operatorKey ?? this.operatorKey,
        equalsKey: equalsKey ?? this.equalsKey,
        onNumberKey: onNumberKey ?? this.onNumberKey,
        onFunctionKey: onFunctionKey ?? this.onFunctionKey,
        onOperatorKey: onOperatorKey ?? this.onOperatorKey,
        onEqualsKey: onEqualsKey ?? this.onEqualsKey,
        surface: surface ?? this.surface,
        border: border ?? this.border,
        displayText: displayText ?? this.displayText,
        mutedText: mutedText ?? this.mutedText,
        accent: accent ?? this.accent,
        gradient: gradient ?? this.gradient,
      );

  @override
  CalculatorColors lerp(CalculatorColors? other, double t) {
    if (other == null) return this;
    return CalculatorColors(
      numberKey: Color.lerp(numberKey, other.numberKey, t)!,
      functionKey: Color.lerp(functionKey, other.functionKey, t)!,
      operatorKey: Color.lerp(operatorKey, other.operatorKey, t)!,
      equalsKey: Color.lerp(equalsKey, other.equalsKey, t)!,
      onNumberKey: Color.lerp(onNumberKey, other.onNumberKey, t)!,
      onFunctionKey: Color.lerp(onFunctionKey, other.onFunctionKey, t)!,
      onOperatorKey: Color.lerp(onOperatorKey, other.onOperatorKey, t)!,
      onEqualsKey: Color.lerp(onEqualsKey, other.onEqualsKey, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      border: Color.lerp(border, other.border, t)!,
      displayText: Color.lerp(displayText, other.displayText, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      gradient: gradient.length == other.gradient.length
          ? List<Color>.generate(
              gradient.length,
              (i) => Color.lerp(gradient[i], other.gradient[i], t)!,
            )
          : gradient,
    );
  }
}

class ThemePreset {
  const ThemePreset({
    required this.id,
    required this.name,
    required this.kind,
    required this.dark,
    required this.background,
    required this.surface,
    required this.numberKey,
    required this.functionKey,
    required this.operatorKey,
    required this.equalsKey,
    required this.accent,
  });

  final String id;
  final String name;
  final ThemeKind kind;
  final bool dark;
  final List<Color> background;
  final Color surface;
  final Color numberKey;
  final Color functionKey;
  final Color operatorKey;
  final Color equalsKey;
  final Color accent;

  Color get baseColor => background.first;

  ThemeData buildTheme() {
    final base = _average(background);
    final number = _blend(numberKey, base);
    final function = _blend(functionKey, base);
    final operator = _blend(operatorKey, base);
    final equals = _blend(equalsKey, base);
    final displayText = dark ? const Color(0xFFF8FAFC) : const Color(0xFF101828);
    final mutedText = dark ? Colors.white.withValues(alpha: 0.62) : Colors.black.withValues(alpha: 0.55);
    final border = dark ? Colors.white.withValues(alpha: 0.13) : Colors.black.withValues(alpha: 0.08);
    final surface = _blend(this.surface, base);

    final scheme = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: dark ? Brightness.dark : Brightness.light,
    ).copyWith(
      primary: accent,
      surface: surface,
      onSurface: displayText,
      outline: border,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: dark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: Colors.transparent,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        foregroundColor: displayText,
        titleTextStyle: TextStyle(
          color: displayText,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      textTheme: ThemeData(
        brightness: dark ? Brightness.dark : Brightness.light,
      ).textTheme.apply(bodyColor: displayText, displayColor: displayText),
      extensions: <ThemeExtension<dynamic>>[
        CalculatorColors(
          numberKey: numberKey,
          functionKey: functionKey,
          operatorKey: operatorKey,
          equalsKey: equalsKey,
          onNumberKey: _readableOn(number),
          onFunctionKey: _readableOn(function),
          onOperatorKey: _readableOn(operator),
          onEqualsKey: _readableOn(equals),
          surface: surface,
          border: border,
          displayText: displayText,
          mutedText: mutedText,
          accent: accent,
          gradient: background,
        ),
      ],
    );
  }
}

class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<CalculatorColors>();
    final gradient = colors?.gradient ?? const <Color>[Colors.black];

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: gradient.length > 1
            ? LinearGradient(
                colors: gradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: gradient.length == 1 ? gradient.first : null,
      ),
      child: child,
    );
  }
}

const List<ThemePreset> simpleThemes = <ThemePreset>[
  ThemePreset(
    id: 'midnight',
    name: 'Midnight',
    kind: ThemeKind.simple,
    dark: true,
    background: [Color(0xFF0F172A)],
    surface: Color(0xFF1E293B),
    numberKey: Color(0xFF273449),
    functionKey: Color(0xFF334155),
    operatorKey: Color(0xFF1D4ED8),
    equalsKey: Color(0xFF3B82F6),
    accent: Color(0xFF60A5FA),
  ),
  ThemePreset(
    id: 'graphite',
    name: 'Graphite',
    kind: ThemeKind.simple,
    dark: true,
    background: [Color(0xFF121212)],
    surface: Color(0xFF1E1E1E),
    numberKey: Color(0xFF2B2B2B),
    functionKey: Color(0xFF3D3D3D),
    operatorKey: Color(0xFF5A3A16),
    equalsKey: Color(0xFFFF9800),
    accent: Color(0xFFFFB74D),
  ),
  ThemePreset(
    id: 'daylight',
    name: 'Daylight',
    kind: ThemeKind.simple,
    dark: false,
    background: [Color(0xFFF4F7FC)],
    surface: Color(0xFFFFFFFF),
    numberKey: Color(0xFFFFFFFF),
    functionKey: Color(0xFFE7EEF9),
    operatorKey: Color(0xFFDBEAFE),
    equalsKey: Color(0xFF2563EB),
    accent: Color(0xFF2563EB),
  ),
  ThemePreset(
    id: 'sage',
    name: 'Sage',
    kind: ThemeKind.simple,
    dark: false,
    background: [Color(0xFFF1F5EE)],
    surface: Color(0xFFFFFFFF),
    numberKey: Color(0xFFFFFFFF),
    functionKey: Color(0xFFE3ECD9),
    operatorKey: Color(0xFFD3E5C8),
    equalsKey: Color(0xFF4F7942),
    accent: Color(0xFF4F7942),
  ),
  ThemePreset(
    id: 'blush',
    name: 'Blush Paper',
    kind: ThemeKind.simple,
    dark: false,
    background: [Color(0xFFFFF4F5)],
    surface: Color(0xFFFFFFFF),
    numberKey: Color(0xFFFFFFFF),
    functionKey: Color(0xFFFBE4E7),
    operatorKey: Color(0xFFF7CFD6),
    equalsKey: Color(0xFFD94F6A),
    accent: Color(0xFFD94F6A),
  ),
  ThemePreset(
    id: 'oceanic',
    name: 'Oceanic',
    kind: ThemeKind.simple,
    dark: true,
    background: [Color(0xFF0B2027)],
    surface: Color(0xFF12313B),
    numberKey: Color(0xFF17404C),
    functionKey: Color(0xFF205463),
    operatorKey: Color(0xFF0E7490),
    equalsKey: Color(0xFF14B8A6),
    accent: Color(0xFF2DD4BF),
  ),
];

const List<ThemePreset> gradientThemes = <ThemePreset>[
  ThemePreset(
    id: 'aurora',
    name: 'Aurora',
    kind: ThemeKind.gradient,
    dark: true,
    background: [Color(0xFF0B132B), Color(0xFF1C2541), Color(0xFF355C7D)],
    surface: Color(0x14FFFFFF),
    numberKey: Color(0x1AFFFFFF),
    functionKey: Color(0x2EFFFFFF),
    operatorKey: Color(0x7367E8F9),
    equalsKey: Color(0xFF22D3EE),
    accent: Color(0xFF67E8F9),
  ),
  ThemePreset(
    id: 'sunset',
    name: 'Sunset Glow',
    kind: ThemeKind.gradient,
    dark: true,
    background: [Color(0xFF2B1055), Color(0xFF7B2CBF), Color(0xFFE64A19)],
    surface: Color(0x18FFFFFF),
    numberKey: Color(0x1FFFFFFF),
    functionKey: Color(0x35FFFFFF),
    operatorKey: Color(0x80FF8A65),
    equalsKey: Color(0xFFFFD54F),
    accent: Color(0xFFFFAB91),
  ),
  ThemePreset(
    id: 'cosmic',
    name: 'Cosmic',
    kind: ThemeKind.gradient,
    dark: true,
    background: [Color(0xFF09051A), Color(0xFF241046), Color(0xFF4A148C)],
    surface: Color(0x14FFFFFF),
    numberKey: Color(0x18FFFFFF),
    functionKey: Color(0x2DFFFFFF),
    operatorKey: Color(0x807C4DFF),
    equalsKey: Color(0xFFEC407A),
    accent: Color(0xFFCE93D8),
  ),
  ThemePreset(
    id: 'mint',
    name: 'Mint Breeze',
    kind: ThemeKind.gradient,
    dark: false,
    background: [Color(0xFFE0F7FA), Color(0xFFE8F5E9), Color(0xFFF1F8E9)],
    surface: Color(0xC8FFFFFF),
    numberKey: Color(0xDCFFFFFF),
    functionKey: Color(0xFFD7ECE7),
    operatorKey: Color(0xFFB2DFDB),
    equalsKey: Color(0xFF00897B),
    accent: Color(0xFF00897B),
  ),
  ThemePreset(
    id: 'lavender',
    name: 'Lavender Mist',
    kind: ThemeKind.gradient,
    dark: false,
    background: [Color(0xFFEDE7F6), Color(0xFFE3F2FD), Color(0xFFFCE4EC)],
    surface: Color(0xC8FFFFFF),
    numberKey: Color(0xE0FFFFFF),
    functionKey: Color(0xFFE1D8F0),
    operatorKey: Color(0xFFD1C4E9),
    equalsKey: Color(0xFF7E57C2),
    accent: Color(0xFF7E57C2),
  ),
  ThemePreset(
    id: 'ember',
    name: 'Ember',
    kind: ThemeKind.gradient,
    dark: true,
    background: [Color(0xFF1A0B0B), Color(0xFF4A1414), Color(0xFF8C2D16)],
    surface: Color(0x16FFFFFF),
    numberKey: Color(0x1CFFFFFF),
    functionKey: Color(0x30FFFFFF),
    operatorKey: Color(0x80E64A19),
    equalsKey: Color(0xFFFFB300),
    accent: Color(0xFFFFCA28),
  ),
  ThemePreset(
    id: 'deepsea',
    name: 'Deep Sea',
    kind: ThemeKind.gradient,
    dark: true,
    background: [Color(0xFF031B2E), Color(0xFF073B4C), Color(0xFF0B6E75)],
    surface: Color(0x14FFFFFF),
    numberKey: Color(0x1AFFFFFF),
    functionKey: Color(0x2DFFFFFF),
    operatorKey: Color(0x7300ACC1),
    equalsKey: Color(0xFF26C6DA),
    accent: Color(0xFF4DD0E1),
  ),
  ThemePreset(
    id: 'golden',
    name: 'Golden Hour',
    kind: ThemeKind.gradient,
    dark: false,
    background: [Color(0xFFFFF8E1), Color(0xFFFFECB3), Color(0xFFFFCC80)],
    surface: Color(0xC4FFFFFF),
    numberKey: Color(0xDBFFFFFF),
    functionKey: Color(0xFFFFE0B2),
    operatorKey: Color(0xFFFFD54F),
    equalsKey: Color(0xFFE65100),
    accent: Color(0xFFEF6C00),
  ),
];

const List<ThemePreset> allThemes = <ThemePreset>[
  ...simpleThemes,
  ...gradientThemes,
];

ThemePreset themeById(String id) {
  for (final theme in allThemes) {
    if (theme.id == id) return theme;
  }
  return simpleThemes.first;
}

Color _rgb(double r, double g, double b) => Color.fromRGBO(
      (r.clamp(0, 1) * 255).round(),
      (g.clamp(0, 1) * 255).round(),
      (b.clamp(0, 1) * 255).round(),
      1,
    );

Color _average(List<Color> colors) {
  if (colors.isEmpty) return Colors.black;
  var r = 0.0;
  var g = 0.0;
  var b = 0.0;
  for (final c in colors) {
    r += c.r;
    g += c.g;
    b += c.b;
  }
  final n = colors.length.toDouble();
  return _rgb(r / n, g / n, b / n);
}

Color _blend(Color foreground, Color background) {
  final a = foreground.a;
  if (a >= 1) return foreground;
  if (a <= 0) return background;
  return _rgb(
    (foreground.r * a) + (background.r * (1 - a)),
    (foreground.g * a) + (background.g * (1 - a)),
    (foreground.b * a) + (background.b * (1 - a)),
  );
}

Color _readableOn(Color background) {
  final luminance =
      (0.299 * background.r) + (0.587 * background.g) + (0.114 * background.b);
  return luminance > 0.58
      ? const Color(0xFF111827)
      : const Color(0xFFFFFFFF);
}
