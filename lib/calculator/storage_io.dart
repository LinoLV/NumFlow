import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

import 'storage.dart';

const MethodChannel _platformChannel = MethodChannel('com.linolv.numflow/platform');

class IoPersistence implements LocalPersistence {
  IoPersistence(this._file);

  final File _file;
  Map<String, String> _cache = const <String, String>{};

  static Future<LocalPersistence> create() async {
    try {
      final directory = await _appDataDirectory();
      final instance = IoPersistence(
        File('${directory.path}${Platform.pathSeparator}numflow.json'),
      );
      await instance._load();
      return instance;
    } catch (_) {
      return _MemoryPersistence();
    }
  }

  static Future<Directory> _appDataDirectory() async {
    String? base;
    if (Platform.isAndroid) {
      base = await _platformChannel.invokeMethod<String>('getAppDataDir');
    } else if (Platform.isWindows) {
      base = Platform.environment['APPDATA'] ??
          Platform.environment['USERPROFILE'];
    } else {
      base = Platform.environment['HOME'];
    }
    final root = base != null && base.isNotEmpty
        ? Directory(base)
        : Directory.current;
    final dir = Directory(
      '${root.path}${Platform.pathSeparator}numflow',
    );
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<void> _load() async {
    try {
      if (!await _file.exists()) return;
      final decoded = jsonDecode(await _file.readAsString());
      if (decoded is Map<String, dynamic>) {
        _cache = decoded.map(
          (key, value) => MapEntry(key, value is String ? value : ''),
        );
      }
    } catch (_) {
      _cache = const <String, String>{};
    }
  }

  @override
  Future<String?> read(String key) async => _cache[key];

  @override
  Future<void> write(String key, String value) async {
    _cache = <String, String>{..._cache, key: value};
    try {
      if (!await _file.parent.exists()) {
        await _file.parent.create(recursive: true);
      }
      await _file.writeAsString(jsonEncode(_cache));
    } catch (_) {}
  }
}

class _MemoryPersistence implements LocalPersistence {
  final Map<String, String> _values = <String, String>{};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async {
    _values[key] = value;
  }
}

Future<LocalPersistence> createPersistence() => IoPersistence.create();
