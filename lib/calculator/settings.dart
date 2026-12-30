import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'engine.dart';
import 'storage.dart';
import 'theme.dart';

enum LayoutMode {
  traditional,
  keyboard,
}

class AppSettings {
  const AppSettings({
    this.themeId = 'midnight',
    this.layoutMode = LayoutMode.traditional,
    this.grouping = NumberGrouping.international,
    this.fontScale = 1.0,
    this.showShortcutBar = true,
    this.hapticFeedback = true,
  });

  final String themeId;
  final LayoutMode layoutMode;
  final NumberGrouping grouping;
  final double fontScale;
  final bool showShortcutBar;
  final bool hapticFeedback;

  ThemePreset get theme => themeById(themeId);

  AppSettings copyWith({
    String? themeId,
    LayoutMode? layoutMode,
    NumberGrouping? grouping,
    double? fontScale,
    bool? showShortcutBar,
    bool? hapticFeedback,
  }) => AppSettings(
        themeId: themeId ?? this.themeId,
        layoutMode: layoutMode ?? this.layoutMode,
        grouping: grouping ?? this.grouping,
        fontScale: fontScale ?? this.fontScale,
        showShortcutBar: showShortcutBar ?? this.showShortcutBar,
        hapticFeedback: hapticFeedback ?? this.hapticFeedback,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'themeId': themeId,
        'layoutMode': layoutMode.name,
        'grouping': grouping.name,
        'fontScale': fontScale,
        'showShortcutBar': showShortcutBar,
        'hapticFeedback': hapticFeedback,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        themeId: json['themeId'] is String ? json['themeId'] as String : 'midnight',
        layoutMode: LayoutMode.values.asNameMap()[json['layoutMode']] ??
            LayoutMode.traditional,
        grouping: NumberGrouping.values.asNameMap()[json['grouping']] ??
            NumberGrouping.international,
        fontScale: (json['fontScale'] as num?)?.toDouble().clamp(0.8, 1.4) ?? 1.0,
        showShortcutBar: json['showShortcutBar'] as bool? ?? true,
        hapticFeedback: json['hapticFeedback'] as bool? ?? true,
      );
}

const String _settingsKey = 'settings_v1';
const String _historyKey = 'history_v1';

class AppStore extends ChangeNotifier {
  AppStore({LocalPersistence? persistence}) : _provided = persistence;

  late final LocalPersistence _persistence;
  final LocalPersistence? _provided;
  AppSettings _settings = const AppSettings();
  List<HistoryEntry> _history = const <HistoryEntry>[];
  bool _loaded = false;

  AppSettings get settings => _settings;
  List<HistoryEntry> get history => _history;
  bool get loaded => _loaded;

  Future<void> init() async {
    if (_loaded) return;
    _persistence = _provided ?? await createPersistence();
    final rawSettings = await _persistence.read(_settingsKey);
    if (rawSettings != null) {
      try {
        final decoded = jsonDecode(rawSettings);
        if (decoded is Map<String, dynamic>) {
          _settings = AppSettings.fromJson(decoded);
        }
      } catch (_) {
        _settings = const AppSettings();
      }
    }
    final rawHistory = await _persistence.read(_historyKey);
    if (rawHistory != null) {
      try {
        final decoded = jsonDecode(rawHistory);
        if (decoded is List) {
          _history = decoded
              .whereType<Map<String, dynamic>>()
              .map(HistoryEntry.fromJson)
              .toList(growable: false);
        }
      } catch (_) {
        _history = const <HistoryEntry>[];
      }
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings next) async {
    _settings = next;
    notifyListeners();
    await _persistence.write(_settingsKey, jsonEncode(next.toJson()));
  }

  Future<void> saveHistory(List<HistoryEntry> entries) async {
    final trimmed = entries.length > 100 ? entries.sublist(0, 100) : entries;
    _history = List<HistoryEntry>.unmodifiable(trimmed);
    notifyListeners();
    await _persistence.write(
      _historyKey,
      jsonEncode(trimmed.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> clearHistory() => saveHistory(const <HistoryEntry>[]);
}

class HistoryEntry {
  const HistoryEntry({
    required this.expression,
    required this.result,
    required this.timestamp,
  });

  final String expression;
  final String result;
  final int timestamp;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'expression': expression,
        'result': result,
        'timestamp': timestamp,
      };

  factory HistoryEntry.fromJson(Map<String, dynamic> json) => HistoryEntry(
        expression: json['expression'] as String? ?? '',
        result: json['result'] as String? ?? '',
        timestamp: (json['timestamp'] as num?)?.toInt() ?? 0,
      );
}
