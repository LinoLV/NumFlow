import 'storage_io.dart' if (dart.library.html) 'storage_web.dart' as impl;

abstract class LocalPersistence {
  Future<String?> read(String key);

  Future<void> write(String key, String value);
}

Future<LocalPersistence> createPersistence() => impl.createPersistence();
