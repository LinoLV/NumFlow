import 'package:material_ui/material_ui.dart';

import '../calculator/theme.dart';
import 'calculator_key.dart';

const Map<String, String> _shortcutCaptions = <String, String>{
  'k': '1,000',
  'l': '1L',
  'm': '1M',
  'c': '1Cr',
  'b': '1B',
  't': '1T',
};

class CalculatorKeypad extends StatelessWidget {
  const CalculatorKeypad({
    super.key,
    required this.onKey,
    required this.showShortcutBar,
    required this.fontScale,
  });

  final ValueChanged<String> onKey;
  final bool showShortcutBar;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    final scale = fontScale;

    return Column(
      children: [
        if (showShortcutBar) ...[
          Expanded(
            flex: 2,
            child: Row(
              children: [
                for (final token in const ['k', 'l', 'm', 'c', 'b'])
                  CalculatorKey(
                    label: token,
                    caption: _shortcutCaptions[token],
                    role: KeyRole.shortcut,
                    fontSize: 18 * scale,
                    onPressed: () => onKey(token),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            flex: 2,
            child: Row(
              children: [
                CalculatorKey(
                  label: 't',
                  caption: _shortcutCaptions['t'],
                  role: KeyRole.shortcut,
                  fontSize: 18 * scale,
                  onPressed: () => onKey('t'),
                ),
                for (final token in const ['(', ')', '^', '⌫'])
                  CalculatorKey(
                    label: token,
                    role: KeyRole.functionKey,
                    fontSize: 20 * scale,
                    onPressed: () => onKey(token),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
        ],
        Expanded(
          flex: 3,
          child: Row(
            children: [
              for (final key in const [
                ('AC', KeyRole.functionKey),
                ('±', KeyRole.functionKey),
                ('%', KeyRole.functionKey),
                ('÷', KeyRole.operator),
              ])
                CalculatorKey(
                  label: key.$1,
                  role: key.$2,
                  fontSize: (key.$2 == KeyRole.operator ? 26 : 22) * scale,
                  onPressed: () => onKey(key.$1),
                ),
            ],
          ),
        ),
        for (final row in const [
          ['7', '8', '9', '×'],
          ['4', '5', '6', '−'],
          ['1', '2', '3', '+'],
        ])
          Expanded(
            flex: 3,
            child: Row(
              children: [
                for (final key in row)
                  CalculatorKey(
                    label: key,
                    role: key.length == 1 && '×−+'.contains(key)
                        ? KeyRole.operator
                        : KeyRole.number,
                    fontSize: 26 * scale,
                    onPressed: () => onKey(key),
                  ),
              ],
            ),
          ),
        Expanded(
          flex: 3,
          child: Row(
            children: [
              CalculatorKey(
                label: '0',
                flex: 2,
                fontSize: 26 * scale,
                onPressed: () => onKey('0'),
              ),
              CalculatorKey(
                label: '.',
                fontSize: 26 * scale,
                onPressed: () => onKey('.'),
              ),
              CalculatorKey(
                label: '=',
                role: KeyRole.equals,
                fontSize: 28 * scale,
                onPressed: () => onKey('='),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class KeyboardLayoutWidget extends StatelessWidget {
  const KeyboardLayoutWidget({
    super.key,
    required this.onInsert,
    required this.onKey,
    required this.fontScale,
  });

  final ValueChanged<String> onInsert;
  final ValueChanged<String> onKey;
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<CalculatorColors>()!;
    final scale = fontScale;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(Icons.keyboard_alt_outlined,
                  size: 16, color: palette.mutedText),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Type expressions directly, or tap keys below',
                  style: TextStyle(fontSize: 12, color: palette.mutedText),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Column(
            children: [
              Expanded(
                child: Row(
                  children: [
                    for (final token in const [
                      'k', 'l', 'm', 'c', 'b', 't', '(', ')'
                    ])
                      CalculatorKey(
                        label: token,
                        caption: _shortcutCaptions[token],
                        role: _shortcutCaptions.containsKey(token)
                            ? KeyRole.shortcut
                            : KeyRole.functionKey,
                        fontSize: 18 * scale,
                        onPressed: () => token == '(' || token == ')'
                            ? onKey(token)
                            : onInsert(token),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Row(
                  children: [
                    for (final token in const [
                      '+', '−', '×', '÷', '^', '%', '⌫', '='
                    ])
                      CalculatorKey(
                        label: token,
                        role: token == '='
                            ? KeyRole.equals
                            : token == '⌫'
                                ? KeyRole.functionKey
                                : KeyRole.operator,
                        fontSize: 19 * scale,
                        onPressed: () => onKey(token),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Row(
                  children: [
                    for (final token in const [
                      '7', '8', '9', '4', '5', '6', '1', '2', '3', '0', '.'
                    ])
                      CalculatorKey(
                        label: token,
                        fontSize: 18 * scale,
                        onPressed: () => onInsert(token),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
