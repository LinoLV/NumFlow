import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../calculator/controller.dart';
import '../calculator/link_opener.dart';
import '../calculator/settings.dart';
import '../calculator/theme.dart';
import '../widgets/calculator_keypad.dart';
import '../widgets/display_panel.dart';
import '../widgets/sheets.dart';
import 'settings_screen.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key, required this.store});

  final AppStore store;

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  late final CalculatorController _calculator;
  late final FocusNode _keyboardFocus;
  final FocusNode _expressionFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _calculator = CalculatorController(
      grouping: widget.store.settings.grouping,
      onEvaluate: (entry) =>
          widget.store.saveHistory([entry, ...widget.store.history]),
    );
    _keyboardFocus = FocusNode(debugLabel: 'calculator keyboard');
    widget.store.addListener(_onStoreChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.store.settings.layoutMode == LayoutMode.traditional) {
        _keyboardFocus.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    widget.store.removeListener(_onStoreChanged);
    _keyboardFocus.dispose();
    _expressionFocus.dispose();
    _calculator.dispose();
    super.dispose();
  }

  void _onStoreChanged() {
    _calculator.setGrouping(widget.store.settings.grouping);
  }

  void _onKey(String token) {
    if (widget.store.settings.hapticFeedback) {
      HapticFeedback.selectionClick();
    }
    _calculator.input(token);
  }

  KeyEventResult _onPhysicalKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final logical = event.logicalKey;
    final inTextField = FocusManager.instance.primaryFocus == _expressionFocus;

    if (logical == LogicalKeyboardKey.escape) {
      _calculator.clear();
      return KeyEventResult.handled;
    }
    if (logical == LogicalKeyboardKey.enter ||
        logical == LogicalKeyboardKey.numpadEnter) {
      return inTextField ? KeyEventResult.ignored : _runAndHandle('=');
    }
    if (inTextField) return KeyEventResult.ignored;

    if (logical == LogicalKeyboardKey.backspace) {
      return _runAndHandle('⌫');
    }
    if (logical == LogicalKeyboardKey.delete) {
      return _runAndHandle('AC');
    }
    final character = event.character;
    if (character != null) {
      final token = _mapPhysicalCharacter(character);
      if (token != null) return _runAndHandle(token);
    }
    return KeyEventResult.ignored;
  }

  KeyEventResult _runAndHandle(String token) {
    _calculator.input(token);
    return KeyEventResult.handled;
  }

  void _openHistory() {
    showHistorySheet(
      context,
      history: widget.store.history,
      onSelect: (entry) {
        _calculator.setExpression(entry.expression.replaceAll(' ', ''));
        if (widget.store.settings.layoutMode == LayoutMode.keyboard) {
          _expressionFocus.requestFocus();
        }
      },
      onClear: widget.store.clearHistory,
    );
  }

  Future<void> _openCoffeeLink() async {
    const url = 'https://buymeacoffee.com/linolv/';
    final opened = await openExternalLink(url);
    if (!mounted || opened) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not open browser')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final settings = widget.store.settings;
        return ListenableBuilder(
          listenable: _calculator,
          builder: (context, _) => Focus(
            focusNode: _keyboardFocus,
            autofocus: true,
            onKeyEvent: _onPhysicalKey,
            child: Scaffold(
              appBar: AppBar(
                leading: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 6, 0, 6),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset('icon.png', fit: BoxFit.contain),
                  ),
                ),
                title: const Text('NumFlow'),
                actions: [
                  IconButton(
                    tooltip: settings.layoutMode == LayoutMode.traditional
                        ? 'Switch to keyboard layout'
                        : 'Switch to traditional keypad',
                    icon: Icon(settings.layoutMode == LayoutMode.traditional
                        ? Icons.keyboard_outlined
                        : Icons.calculate_outlined),
                    onPressed: () => _setLayout(
                      settings.layoutMode == LayoutMode.traditional
                          ? LayoutMode.keyboard
                          : LayoutMode.traditional,
                    ),
                  ),
                  IconButton(
                    tooltip: 'History',
                    icon: const Icon(Icons.history),
                    onPressed: _openHistory,
                  ),
                  IconButton(
                    tooltip: 'Settings',
                    icon: const Icon(Icons.settings_outlined),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => SettingsScreen(store: widget.store),
                        ),
                      );
                    },
                  ),
                ],
              ),
              body: SafeArea(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: () {
                    if (settings.layoutMode == LayoutMode.traditional) {
                      _keyboardFocus.requestFocus();
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
                    child: Column(
                      children: [
                        DisplayPanel(
                          calculator: _calculator,
                          editable: settings.layoutMode == LayoutMode.keyboard,
                          fontScale: settings.fontScale,
                          focusNode:
                              settings.layoutMode == LayoutMode.keyboard
                                  ? _expressionFocus
                                  : null,
                          onShortcutsTap: () => showShortcutsSheet(context),
                        ),
                        const SizedBox(height: 12),
                        _LayoutSwitch(
                          mode: settings.layoutMode,
                          onChanged: _setLayout,
                        ),
                        const SizedBox(height: 12),
                        Expanded(
                          child: settings.layoutMode == LayoutMode.traditional
                              ? CalculatorKeypad(
                                  onKey: _onKey,
                                  showShortcutBar: settings.showShortcutBar,
                                  fontScale: settings.fontScale,
                                )
                              : KeyboardLayoutWidget(
                                  onInsert: (token) => _calculator.insertToken(
                                    token,
                                    _calculator.expression.length,
                                  ),
                                  onKey: _onKey,
                                  fontScale: settings.fontScale,
                                ),
                        ),
                        const SizedBox(height: 8),
                        _CoffeeButton(onPressed: _openCoffeeLink),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _setLayout(LayoutMode mode) {
    widget.store.updateSettings(
      widget.store.settings.copyWith(layoutMode: mode),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (mode == LayoutMode.traditional) {
        _keyboardFocus.requestFocus();
      } else {
        _expressionFocus.requestFocus();
      }
    });
  }
}

class _CoffeeButton extends StatelessWidget {
  const _CoffeeButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: Material(
          color: const Color(0xFFFFDD00),
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(14),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.coffee_rounded,
                      size: 18, color: Color(0xFF111111)),
                  SizedBox(width: 8),
                  Text(
                    'Buy me a coffee',
                    style: TextStyle(
                      color: Color(0xFF111111),
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _LayoutSwitch extends StatelessWidget {
  const _LayoutSwitch({required this.mode, required this.onChanged});

  final LayoutMode mode;
  final ValueChanged<LayoutMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<CalculatorColors>()!;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: [
          _ModeTab(
            label: 'Traditional',
            icon: Icons.calculate_outlined,
            active: mode == LayoutMode.traditional,
            palette: palette,
            onTap: () => onChanged(LayoutMode.traditional),
          ),
          _ModeTab(
            label: 'Keyboard',
            icon: Icons.keyboard_outlined,
            active: mode == LayoutMode.keyboard,
            palette: palette,
            onTap: () => onChanged(LayoutMode.keyboard),
          ),
        ],
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.icon,
    required this.active,
    required this.palette,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final CalculatorColors palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: active ? palette.operatorKey : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: active ? palette.onOperatorKey : palette.mutedText,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: active ? palette.onOperatorKey : palette.mutedText,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

String? _mapPhysicalCharacter(String character) {
  if (character.length != 1) return null;
  final c = character.toLowerCase();
  if (c.codeUnitAt(0) >= 48 && c.codeUnitAt(0) <= 57) return character;
  switch (c) {
    case '.':
    case ',':
    case '+':
    case '=':
    case '^':
    case '%':
    case '(':
    case ')':
      return character;
    case '-':
      return '−';
    case '*':
    case 'x':
      return '×';
    case '/':
      return '÷';
    case 'k':
    case 'l':
    case 'm':
    case 'c':
    case 'b':
    case 't':
      return c;
    default:
      return null;
  }
}
