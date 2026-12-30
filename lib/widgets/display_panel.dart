import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../calculator/controller.dart';
import '../calculator/theme.dart';

class DisplayPanel extends StatefulWidget {
  const DisplayPanel({
    super.key,
    required this.calculator,
    required this.editable,
    required this.fontScale,
    this.onShortcutsTap,
    this.focusNode,
  });

  final CalculatorController calculator;
  final bool editable;
  final double fontScale;
  final VoidCallback? onShortcutsTap;
  final FocusNode? focusNode;

  @override
  State<DisplayPanel> createState() => _DisplayPanelState();
}

class _DisplayPanelState extends State<DisplayPanel> {
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.calculator.expression);
    widget.calculator.addListener(_syncFromCalculator);
  }

  @override
  void didUpdateWidget(DisplayPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.calculator != widget.calculator) {
      oldWidget.calculator.removeListener(_syncFromCalculator);
      widget.calculator.addListener(_syncFromCalculator);
      _textController.text = widget.calculator.expression;
    }
    if (oldWidget.editable != widget.editable) {
      _syncFromCalculator();
    }
  }

  @override
  void dispose() {
    widget.calculator.removeListener(_syncFromCalculator);
    _textController.dispose();
    super.dispose();
  }

  void _syncFromCalculator() {
    final calc = widget.calculator;
    final desired = calc.pinnedResult != null ? '' : calc.expression;
    if (_textController.text != desired) {
      _textController.value = TextEditingValue(
        text: desired,
        selection: TextSelection.collapsed(offset: desired.length),
      );
    }
    final cursor = calc.cursorPosition;
    if (cursor != null) {
      final clamped = cursor.clamp(0, desired.length);
      _textController.selection = TextSelection.collapsed(offset: clamped);
      calc.consumeCursorPosition();
    }
  }

  Future<void> _copyResult(BuildContext context, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Copied $value'),
          duration: const Duration(seconds: 1),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<CalculatorColors>()!;
    final calc = widget.calculator;
    final display = calc.display;
    final scale = widget.fontScale;

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 12, 12),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 34,
            child: Row(
              children: [
                Expanded(
                  child: widget.editable
                      ? TextField(
                          controller: _textController,
                          focusNode: widget.focusNode,
                          style: TextStyle(
                            color: palette.mutedText,
                            fontSize: 17 * scale,
                            fontFamily: 'monospace',
                          ),
                          decoration: InputDecoration(
                            hintText: 'Type e.g. 1l + 10l or 2m × 3',
                            hintStyle: TextStyle(
                              color: palette.mutedText.withValues(alpha: 0.65),
                              fontSize: 15 * scale,
                            ),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                          autocorrect: false,
                          enableSuggestions: false,
                          onChanged: calc.setExpression,
                          onSubmitted: (_) => calc.equals(),
                        )
                      : Align(
                          alignment: Alignment.centerRight,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              calc.expressionLine,
                              maxLines: 1,
                              style: TextStyle(
                                color: palette.mutedText,
                                fontSize: 17 * scale,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ),
                        ),
                ),
                IconButton(
                  tooltip: 'Backspace',
                  icon: Icon(Icons.backspace_outlined,
                      size: 19, color: palette.mutedText),
                  onPressed: calc.backspace,
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 60 * scale,
            child: GestureDetector(
              onTap: () => _copyResult(context, display),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        display,
                        maxLines: 1,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: calc.error != null
                              ? Colors.redAccent
                              : palette.displayText,
                          fontSize: (calc.hasComputedDisplay ? 44 : 32) * scale,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: 'Copy result',
                    icon: Icon(Icons.copy_outlined,
                        size: 18, color: palette.mutedText),
                    onPressed: () => _copyResult(context, display),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          InkWell(
            onTap: widget.onShortcutsTap,
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 14, color: palette.mutedText),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Shortcuts: k  l  m  c  b  t  •  tap for values',
                      style: TextStyle(fontSize: 11.5, color: palette.mutedText),
                    ),
                  ),
                  Icon(Icons.chevron_right, size: 15, color: palette.mutedText),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
