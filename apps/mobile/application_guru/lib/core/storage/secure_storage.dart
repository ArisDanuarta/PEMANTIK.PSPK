import 'package:shared_preferences/shared_preferences.dart';
import 'package:synchronized/synchronized.dart';

/// Menggunakan SharedPreferences untuk menghindari bug native Keystore di beberapa HP Android (misal Realme RMX2061).
final _prefs = SharedPreferencesAsync();

final _storageLock = Lock();

/// Menulis data ke storage dengan lock
Future<void> writeSecure(String key, String value) {
  return _storageLock.synchronized(() => _prefs.setString(key, value));
}

/// Membaca data dari storage dengan lock
Future<String?> readSecure(String key) {
  return _storageLock.synchronized(() => _prefs.getString(key));
}

/// Menghapus semua data dari storage dengan lock
Future<void> deleteAllSecure() {
  return _storageLock.synchronized(() => _prefs.clear());
}

/// Key constants untuk menghindari typo saat baca/tulis token.
class StorageKeys {
  static const String teacherSession = 'teacher_session';
}
