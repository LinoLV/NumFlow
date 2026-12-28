// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use

import 'dart:html' as html;

import 'storage.dart';

class WebPersistence implements LocalPersistence {
  @override
  Future<String?> read(String key) async {
    try {
      return html.window.localStorage[key];
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(String key, String value) async {
    try {
      html.window.localStorage[key] = value;
    } catch (_) {}
  }
}

Future<LocalPersistence> createPersistence() async => WebPersistence();
