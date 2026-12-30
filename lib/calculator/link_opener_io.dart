import 'dart:io';

import 'package:flutter/services.dart';

const MethodChannel _platformChannel = MethodChannel('com.linolv.numflow/platform');

Future<bool> openLink(String url) async {
  try {
    if (Platform.isAndroid) {
      final opened = await _platformChannel.invokeMethod<bool>(
        'openLink',
        <String, Object?>{'url': url},
      );
      return opened ?? false;
    }
    if (Platform.isWindows) {
      final result = await Process.run('cmd', ['/c', 'start', '', url]);
      return result.exitCode == 0;
    }
    if (Platform.isMacOS) {
      final result = await Process.run('open', [url]);
      return result.exitCode == 0;
    }
    final result = await Process.run('xdg-open', [url]);
    return result.exitCode == 0;
  } catch (_) {
    return false;
  }
}
