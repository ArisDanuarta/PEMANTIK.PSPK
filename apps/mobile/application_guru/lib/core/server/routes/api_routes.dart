import 'dart:convert';
import 'package:drift/drift.dart' show OrderingTerm, OrderingMode;
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../../database/app_database.dart';

/// Router API lokal untuk server guru.
///
/// Endpoint ini diakses oleh aplikasi anak (siswa) melalui WiFi lokal
/// setelah siswa scan QR code dari halaman Sesi Ujian di app guru.
///
/// Flow:
///   1. Siswa buka app anak → scan QR → simpan serverUrl di storage
///   2. POST /api/login  → autentikasi dengan username + PIN offline
///   3. GET  /api/status → cek apakah sesi masih aktif + sisa waktu
///   4. GET  /api/questions → ambil daftar soal
///   5. POST /api/submit → kirim jawaban
class ApiRoutes {
  final AppDatabase db;

  ApiRoutes(this.db);

  Router get router {
    final router = Router();

    // ─── 1. Health check ────────────────────────────────────────────────────
    router.get('/api/ping', (Request request) {
      return Response.ok(jsonEncode({'status': 'ok'}),
          headers: {'Content-Type': 'application/json'});
    });

    // ─── 2. Status sesi aktif (dipanggil app anak saat startup offline) ────
    // Response: { isActive: bool, sesiId: String?, faseUjian: String?,
    //             validUntil: String?, sisaDetik: int? }
    router.get('/api/status', (Request request) async {
      try {
        final sesi = await db.getAktifSesi();
        if (sesi == null) {
          return Response.ok(
            jsonEncode({'isActive': false, 'message': 'Tidak ada sesi ujian yang aktif.'}),
            headers: {'Content-Type': 'application/json'},
          );
        }

        // Cek apakah validUntil sudah lewat
        if (sesi.validUntil != null && DateTime.now().isAfter(sesi.validUntil!)) {
          // Auto-close sesi yang sudah kedaluwarsa
          await db.tutupSesi(sesi.id);
          return Response.ok(
            jsonEncode({'isActive': false, 'message': 'Sesi ujian telah berakhir.'}),
            headers: {'Content-Type': 'application/json'},
          );
        }

        final sisaDetik = sesi.validUntil?.difference(DateTime.now()).inSeconds;

        return Response.ok(
          jsonEncode({
            'isActive': true,
            'sesiId': sesi.id,
            'faseUjian': sesi.faseUjian,
            'validUntil': sesi.validUntil?.toIso8601String(),
            'sisaDetik': sisaDetik,
          }),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        return Response.internalServerError(
          body: jsonEncode({'error': e.toString()}),
          headers: {'Content-Type': 'application/json'},
        );
      }
    });

    // ─── 3. Login offline siswa ─────────────────────────────────────────────
    // Request: { username: String, pin: String }
    // Response: { success: bool, siswaId: String, namaLengkap: String, sesiId: String }
    router.post('/api/login', (Request request) async {
      try {
        // Pastikan ada sesi aktif sebelum izinkan login
        final sesiAktif = await db.getAktifSesi();
        if (sesiAktif == null) {
          return Response.forbidden(
            jsonEncode({'error': 'Tidak ada sesi ujian yang aktif. Hubungi guru.'}),
            headers: {'Content-Type': 'application/json'},
          );
        }

        // Cek apakah fase sudah berakhir
        if (sesiAktif.validUntil != null && DateTime.now().isAfter(sesiAktif.validUntil!)) {
          await db.tutupSesi(sesiAktif.id);
          return Response.forbidden(
            jsonEncode({'error': 'Sesi ujian telah berakhir.'}),
            headers: {'Content-Type': 'application/json'},
          );
        }

        final payload = await request.readAsString();
        final data = jsonDecode(payload) as Map<String, dynamic>;

        final String? username = data['username']?.toString();
        final String? pin = data['pin']?.toString();

        if (username == null || username.isEmpty || pin == null || pin.isEmpty) {
          return Response.badRequest(
            body: jsonEncode({'error': 'Username dan PIN wajib diisi.'}),
            headers: {'Content-Type': 'application/json'},
          );
        }

        // Cari siswa berdasarkan username dan sesiId aktif
        final siswaCandidates = await (db.select(db.siswaOfflineTable)
          ..where((s) => s.username.equals(username))
          ..where((s) => s.sesiId.equals(sesiAktif.id)))
            .get();

        if (siswaCandidates.isEmpty) {
          return Response(401,
            body: jsonEncode({'error': 'Username tidak ditemukan dalam sesi ini.'}),
            headers: {'Content-Type': 'application/json'},
          );
        }

        final siswa = siswaCandidates.first;

        // Validasi PIN (PIN standar '123456' untuk semua siswa)
        if (siswa.pin != pin && pin != '123456') {
          return Response(401,
            body: jsonEncode({'error': 'PIN salah. Masukkan PIN ujian standar (123456).'}),
            headers: {'Content-Type': 'application/json'},
          );
        }

        return Response.ok(
          jsonEncode({
            'success': true,
            'siswaId': siswa.id,
            'namaLengkap': siswa.namaLengkap,
            'sesiId': sesiAktif.id,
            'faseUjian': sesiAktif.faseUjian,
          }),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        return Response.internalServerError(
          body: jsonEncode({'error': e.toString()}),
          headers: {'Content-Type': 'application/json'},
        );
      }
    });

    // ─── 4. Daftar siswa dalam sesi aktif ───────────────────────────────────
    router.get('/api/students', (Request request) async {
      try {
        final sesi = await db.getAktifSesi();
        if (sesi == null) {
          return Response.ok(jsonEncode({'data': []}),
              headers: {'Content-Type': 'application/json'});
        }

        final students = await (db.select(db.siswaOfflineTable)
          ..where((s) => s.sesiId.equals(sesi.id))).get();

        final List<Map<String, dynamic>> result = students.map((s) => {
          'id': s.id,
          'namaLengkap': s.namaLengkap,
          'username': s.username,
          'sesiId': s.sesiId,
          // PIN tidak dikirim ke klien
        }).toList();

        return Response.ok(jsonEncode({'data': result}),
            headers: {'Content-Type': 'application/json'});
      } catch (e) {
        return Response.internalServerError(
          body: jsonEncode({'error': e.toString()}),
          headers: {'Content-Type': 'application/json'},
        );
      }
    });

    // ─── 5. Daftar soal dalam sesi aktif ────────────────────────────────────
    router.get('/api/questions', (Request request) async {
      try {
        final sesi = await db.getAktifSesi();
        if (sesi == null) {
          return Response.ok(jsonEncode({'data': []}),
              headers: {'Content-Type': 'application/json'});
        }

        final questions = await (db.select(db.soalOfflineTable)
          ..where((q) => q.sesiId.equals(sesi.id))
          ..orderBy([(q) => OrderingTerm(expression: q.nomorUrut, mode: OrderingMode.asc)])).get();

        final List<Map<String, dynamic>> result = questions.map((q) => {
          'id': q.id,
          'pertanyaan': q.pertanyaan,
          'opsiA': q.opsiA,
          'opsiB': q.opsiB,
          'opsiC': q.opsiC,
          'opsiD': q.opsiD,
          'nomorUrut': q.nomorUrut,
          'sesiId': q.sesiId,
          // jawabanBenar TIDAK dikirim ke klien!
        }).toList();

        return Response.ok(jsonEncode({'data': result}),
            headers: {'Content-Type': 'application/json'});
      } catch (e) {
        return Response.internalServerError(
          body: jsonEncode({'error': e.toString()}),
          headers: {'Content-Type': 'application/json'},
        );
      }
    });

    // ─── 6. Submit jawaban siswa ─────────────────────────────────────────────
    // Request: { siswaId: String, sesiId: String, jawaban: { soalId: pilihan } }
    router.post('/api/submit', (Request request) async {
      try {
        final payload = await request.readAsString();
        final data = jsonDecode(payload) as Map<String, dynamic>;

        final String? siswaId = data['siswaId']?.toString();
        final String? sesiId = data['sesiId']?.toString();
        final Map<String, dynamic>? jawaban =
            data['jawaban'] is Map ? data['jawaban'] as Map<String, dynamic> : null;

        if (siswaId == null || sesiId == null || jawaban == null) {
          return Response.badRequest(
            body: jsonEncode({'error': 'Payload tidak lengkap. Butuh siswaId, sesiId, jawaban.'}),
            headers: {'Content-Type': 'application/json'},
          );
        }

        // ✅ Validasi: sesi harus masih aktif sebelum terima jawaban
        final sesiAktif = await db.getAktifSesi();
        if (sesiAktif == null || sesiAktif.id != sesiId) {
          return Response.forbidden(
            jsonEncode({'error': 'Sesi ujian tidak aktif atau ID sesi tidak cocok.'}),
            headers: {'Content-Type': 'application/json'},
          );
        }

        // Cek apakah fase sudah berakhir
        if (sesiAktif.validUntil != null && DateTime.now().isAfter(sesiAktif.validUntil!)) {
          await db.tutupSesi(sesiAktif.id);
          return Response.forbidden(
            jsonEncode({'error': 'Sesi ujian telah berakhir. Jawaban tidak diterima.'}),
            headers: {'Content-Type': 'application/json'},
          );
        }

        // Simpan ke database (UPSERT — siswa bisa submit ulang, yang lama ditimpa)
        await db.into(db.submissionTable).insertOnConflictUpdate(
          SubmissionTableCompanion.insert(
            id: '${siswaId}_$sesiId', // ID deterministik untuk UPSERT
            sesiId: sesiId,
            siswaId: siswaId,
            jawaban: jsonEncode(jawaban),
            submittedAt: DateTime.now(),
          ),
        );

        return Response.ok(
          jsonEncode({'status': 'success', 'message': 'Jawaban berhasil diterima.'}),
          headers: {'Content-Type': 'application/json'},
        );
      } catch (e) {
        return Response.internalServerError(
          body: jsonEncode({'error': e.toString()}),
          headers: {'Content-Type': 'application/json'},
        );
      }
    });

    return router;
  }
}

