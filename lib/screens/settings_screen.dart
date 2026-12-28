import 'package:material_ui/material_ui.dart';

import '../calculator/engine.dart';
import '../calculator/settings.dart';
import '../calculator/theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final settings = store.settings;
        return Scaffold(
          appBar: AppBar(title: const Text('Appearance & Settings')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
            children: [
              _SectionTitle('Simple themes', icon: Icons.palette_outlined),
              _ThemeGrid(
                themes: simpleThemes,
                selectedId: settings.themeId,
                onSelect: (id) =>
                    store.updateSettings(settings.copyWith(themeId: id)),
              ),
              const SizedBox(height: 18),
              _SectionTitle('Gradient themes', icon: Icons.gradient),
              _ThemeGrid(
                themes: gradientThemes,
                selectedId: settings.themeId,
                onSelect: (id) =>
                    store.updateSettings(settings.copyWith(themeId: id)),
              ),
              const SizedBox(height: 20),
              _SectionTitle('NumFlow', icon: Icons.tune),
              _Card(
                child: Column(
                  children: [
                    _ChoiceRow<NumberGrouping>(
                      label: 'Number grouping',
                      subtitle: '1,00,000 (Indian) or 100,000 (International)',
                      value: settings.grouping,
                      options: const [
                        (NumberGrouping.indian, 'Indian (1,00,000)'),
                        (NumberGrouping.international, 'International (1,000,000)'),
                      ],
                      onChanged: (value) => store.updateSettings(
                        settings.copyWith(grouping: value),
                      ),
                    ),
                    const Divider(height: 1),
                    _ChoiceRow<LayoutMode>(
                      label: 'Default layout',
                      subtitle: 'Switch anytime from the top bar',
                      value: settings.layoutMode,
                      options: const [
                        (LayoutMode.traditional, 'Traditional keypad'),
                        (LayoutMode.keyboard, 'Keyboard / expression'),
                      ],
                      onChanged: (value) => store.updateSettings(
                        settings.copyWith(layoutMode: value),
                      ),
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text('Display text size'),
                          ),
                          SizedBox(
                            width: 160,
                            child: Slider(
                              value: settings.fontScale,
                              min: 0.8,
                              max: 1.4,
                              divisions: 6,
                              label: '${(settings.fontScale * 100).round()}%',
                              onChanged: (value) => store.updateSettings(
                                settings.copyWith(fontScale: value),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text('Shortcut strip (k, l, m, c, b, t)'),
                      subtitle: const Text('Show quick shortcuts above the pad'),
                      value: settings.showShortcutBar,
                      onChanged: (value) => store.updateSettings(
                        settings.copyWith(showShortcutBar: value),
                      ),
                    ),
                    SwitchListTile(
                      title: const Text('Haptic feedback'),
                      subtitle: const Text('Light vibration on supported phones'),
                      value: settings.hapticFeedback,
                      onChanged: (value) => store.updateSettings(
                        settings.copyWith(hapticFeedback: value),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _SectionTitle('Data', icon: Icons.storage_outlined),
              _Card(
                child: Column(
                  children: [
                    const ListTile(
                      leading: Icon(Icons.lock_outline),
                      title: Text('Local only'),
                      subtitle: Text(
                          'No permissions, accounts, ads or network requests'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.delete_sweep_outlined),
                      title: Text(
                          'Clear history (${store.history.length} entries)'),
                      onTap: store.history.isEmpty
                          ? null
                          : () async {
                              await store.clearHistory();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text('History cleared')),
                                );
                              }
                            },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {required this.icon});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<CalculatorColors>()!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: palette.accent),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: palette.displayText,
            ),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<CalculatorColors>()!;
    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
      ),
      child: child,
    );
  }
}

class _ThemeGrid extends StatelessWidget {
  const _ThemeGrid({
    required this.themes,
    required this.selectedId,
    required this.onSelect,
  });

  final List<ThemePreset> themes;
  final String selectedId;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<CalculatorColors>()!;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.55,
      ),
      itemCount: themes.length,
      itemBuilder: (context, index) {
        final preset = themes[index];
        final selected = preset.id == selectedId;
        final darkText = preset.dark;

        return InkWell(
          onTap: () => onSelect(preset.id),
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: preset.background.length > 1
                  ? LinearGradient(
                      colors: preset.background,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              color: preset.background.length == 1
                  ? preset.background.first
                  : null,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: selected ? palette.accent : palette.border,
                width: selected ? 2.5 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        preset.name,
                        style: TextStyle(
                          color: darkText
                              ? const Color(0xFFFFFFFF)
                              : const Color(0xFF111827),
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    if (selected)
                      Icon(Icons.check_circle,
                          size: 18, color: palette.accent),
                  ],
                ),
                const Spacer(),
                Row(
                  children: [
                    _Swatch(preset.numberKey, darkText ? Colors.white54 : Colors.black12),
                    const SizedBox(width: 4),
                    _Swatch(preset.operatorKey, darkText ? Colors.white54 : Colors.black12),
                    const SizedBox(width: 4),
                    _Swatch(preset.equalsKey, darkText ? Colors.white54 : Colors.black12),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch(this.color, this.border);

  final Color color;
  final Color border;

  @override
  Widget build(BuildContext context) => Container(
        width: 26,
        height: 16,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: border),
        ),
      );
}

class _ChoiceRow<T> extends StatelessWidget {
  const _ChoiceRow({
    required this.label,
    required this.subtitle,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final String subtitle;
  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<CalculatorColors>()!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
                fontWeight: FontWeight.w600, color: palette.displayText),
          ),
          const SizedBox(height: 2),
          Text(subtitle,
              style: TextStyle(fontSize: 12, color: palette.mutedText)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final option in options)
                ChoiceChip(
                  label: Text(option.$2),
                  selected: value == option.$1,
                  onSelected: (_) => onChanged(option.$1),
                  selectedColor: palette.operatorKey,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    color: value == option.$1
                        ? palette.onOperatorKey
                        : palette.displayText,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
