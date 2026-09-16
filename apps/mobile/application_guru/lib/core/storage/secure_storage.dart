import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Singleton FlutterSecureStorage untuk dipakai di seluruh aplikasi guru.
const secureStorage = FlutterSecureStorage(
  aOptions: AndroidOptions(
    resetOnError: true,
  ),
);

/// Key constants untuk menghindari typo saat baca/tulis token.
class StorageKeys {
  static const String teacherJwt = 'teacher_jwt';
  static const String teacherId = 'teacher_id';
  static const String schoolId = 'school_id';
  static const String teacherName = 'teacher_name';
  static const String teacherEmail = 'teacher_email';
}
