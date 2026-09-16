import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../../database/app_database.dart';

class ApiRoutes {
  final AppDatabase db;

  ApiRoutes(this.db);

  Router get router {
    final router = Router();

    // 1. Ping route untuk mengecek konektivitas
    router.get('/api/ping', (Request request) {
      return Response.ok(jsonEncode({'status': 'ok'}),
          headers: {'Content-Type': 'application/json'});
    });

    // 2. Mendapatkan daftar siswa offline
    router.get('/api/students', (Request request) async {
      try {
        final students = await db.select(db.siswaOfflineTable).get();
        final List<Map<String, dynamic>> result = students.map((s) => {
              'id': s.id,
              'namaLengkap': s.namaLengkap,
              'username': s.username,
              'sesiId': s.sesiId,
              // PIN tidak dikirim ke klien demi keamanan, hanya untuk login
            }).toList();
        return Response.ok(jsonEncode({'data': result}),
            headers: {'Content-Type': 'application/json'});
      } catch (e) {
        return Response.internalServerError(
            body: jsonEncode({'error': e.toString()}),
            headers: {'Content-Type': 'application/json'});
      }
    });

    // 3. Mendapatkan daftar soal offline
    router.get('/api/questions', (Request request) async {
      try {
        final questions = await db.select(db.soalOfflineTable).get();
        final List<Map<String, dynamic>> result = questions.map((q) => {
              'id': q.id,
              'pertanyaan': q.pertanyaan,
              'opsiA': q.opsiA,
              'opsiB': q.opsiB,
              'opsiC': q.opsiC,
              'opsiD': q.opsiD,
              'nomorUrut': q.nomorUrut,
              'sesiId': q.sesiId,
              // Kunci jawaban tidak dikirim!
            }).toList();
        return Response.ok(jsonEncode({'data': result}),
            headers: {'Content-Type': 'application/json'});
      } catch (e) {
        return Response.internalServerError(
            body: jsonEncode({'error': e.toString()}),
            headers: {'Content-Type': 'application/json'});
      }
    });

    // 4. Submit jawaban
    router.post('/api/submit', (Request request) async {
      try {
        final payload = await request.readAsString();
        final data = jsonDecode(payload);

        final String? siswaId = data['siswaId'];
        final String? sesiId = data['sesiId'];
        final Map<String, dynamic>? jawaban = data['jawaban'];

        if (siswaId == null || sesiId == null || jawaban == null) {
          return Response.badRequest(
              body: jsonEncode({'error': 'Invalid payload'}),
              headers: {'Content-Type': 'application/json'});
        }

        // Simpan ke database
        await db.into(db.submissionTable).insertOnConflictUpdate(
              SubmissionTableCompanion.insert(
                id: DateTime.now().millisecondsSinceEpoch.toString(), // ID unik lokal
                sesiId: sesiId,
                siswaId: siswaId,
                jawaban: jsonEncode(jawaban),
                submittedAt: DateTime.now(),
              ),
            );

        return Response.ok(jsonEncode({'status': 'success'}),
            headers: {'Content-Type': 'application/json'});
      } catch (e) {
        return Response.internalServerError(
            body: jsonEncode({'error': e.toString()}),
            headers: {'Content-Type': 'application/json'});
      }
    });

    return router;
  }
}
