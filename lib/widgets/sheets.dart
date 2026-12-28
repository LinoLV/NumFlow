import 'package:material_ui/material_ui.dart';

import '../calculator/engine.dart';
import '../calculator/settings.dart';
import '../calculator/theme.dart';

Future<void> showShortcutsSheet(BuildContext context) {
  final palette = Theme.of(context).extension<CalculatorColors>()!;
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: palette.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Number shortcuts',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: palette.displayText,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Type a shortcut right after a number, or tap k / l / m / c / b / t.',
              style: TextStyle(fontSize: 13, color: palette.mutedText),
            ),
            const SizedBox(height: 14),
            for (final item in shortcutLegend)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Container(
                      width: 54,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: palette.operatorKey,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text(
                          item.$1,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: palette.onOperatorKey,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        item.$2,
                        style: TextStyle(
                          fontSize: 14,
                          color: palette.displayText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const Divider(height: 24),
            Text(
              'Also supported: +  −  ×  ÷  ^  ( )  %  and grouping commas.',
              style: TextStyle(fontSize: 12.5, color: palette.mutedText),
            ),
            const SizedBox(height: 4),
            Text(
              'Change Indian / International comma grouping in Appearance settings.',
              style: TextStyle(fontSize: 12.5, color: palette.mutedText),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> showHistorySheet(
  BuildContext context, {
  required List<HistoryEntry> history,
  required ValueChanged<HistoryEntry> onSelect,
  required VoidCallback onClear,
}) {
  final palette = Theme.of(context).extension<CalculatorColors>()!;
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: palette.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (context) => SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'History',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: palette.displayText,
                    ),
                  ),
                ),
                if (history.isNotEmpty)
                  TextButton.icon(
                    onPressed: onClear,
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Clear'),
                  ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close, color: palette.mutedText),
                ),
              ],
            ),
          ),
          Expanded(
            child: history.isEmpty
                ? Center(
                    child: Text(
                      'No calculations yet',
                      style: TextStyle(color: palette.mutedText),
                    ),
                  )
                : ListView.separated(
                    itemCount: history.length,
                    separatorBuilder: (_, _) =>
                        Divider(height: 1, color: palette.border),
                    itemBuilder: (context, index) {
                      final entry = history[index];
                      return ListTile(
                        onTap: () {
                          onSelect(entry);
                          Navigator.pop(context);
                        },
                        title: Text(
                          entry.expression,
                          style: TextStyle(
                            color: palette.mutedText,
                            fontSize: 13,
                          ),
                        ),
                        subtitle: Text(
                          '= ${entry.result}',
                          style: TextStyle(
                            color: palette.displayText,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        trailing: Icon(Icons.history,
                            size: 16, color: palette.mutedText),
                      );
                    },
                  ),
          ),
        ],
      ),
    ),
  );
}
