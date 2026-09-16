import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:synchronized/synchronized.dart';

/// Singleton FlutterSecureStorage untuk dipakai di seluruh aplikasi guru.
const _secureStorage = FlutterSecureStorage(
  aOptions: AndroidOptions(
    encryptedSharedPreferences: true,
    resetOnError: true,
  ),
);

final _storageLock = Lock();

/// Menulis data ke secure storage dengan lock untuk mencegah concurrent Keystore operations
Future<void> writeSecure(String key, String value) {
  return _storageLock.synchronized(() => _secureStorage.write(key: key, value: value));
}

/// Membaca data dari secure storage dengan lock
Future<String?> readSecure(String key) {
  return _storageLock.synchronized(() => _secureStorage.read(key: key));
}

/// Menghapus semua data dari secure storage dengan lock
Future<void> deleteAllSecure() {
  return _storageLock.synchronized(() => _secureStorage.deleteAll());
}

/// Key constants untuk menghindari typo saat baca/tulis token.
class StorageKeys {
  static const String teacherSession = 'teacher_session';
}
