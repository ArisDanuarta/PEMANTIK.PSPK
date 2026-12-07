# Panduan Migrasi Total Sistem Pemantik dari Supabase dan Vercel ke PostgreSQL Murni dan VPS

Dokumen ini memetakan langkah teknis, daftar lengkap berkas yang wajib diubah, analisis risiko, estimasi pengerjaan, aturan penelusuran rantai ketergantungan sampai akar, serta konfigurasi server untuk memindahkan seluruh sistem Pemantik dari Supabase dan Vercel ke PostgreSQL murni di VPS Linux (spesifikasi acuan: 4 Core CPU, 4 GB RAM, 100 GB Main Storage, dan 100 GB Network Storage).

Seluruh inventaris berkas di bawah ini disusun dari audit langsung terhadap repositori monorepo Pemantik yang mencakup paket bersama (`packages/supabase`), portal web (`apps/web`), aplikasi siswa (`apps/mobile/application_anak`), aplikasi guru (`apps/mobile/application_guru`), 6 Supabase Edge Functions (`supabase/functions`), serta 62 berkas migrasi SQL (`supabase/migrations`).

## 1. Peta Penggantian Arsitektur dan Prinsip Keamanan Migrasi

Saat ini Pemantik memakai enam layanan Supabase sekaligus (PostgreSQL + Row Level Security, GoTrue Auth, PostgREST, Storage, Realtime, dan Deno Edge Functions) ditambah hosting Next.js di Vercel. Ketika beralih ke PostgreSQL murni di satu VPS, keenam layanan tersebut harus digantikan secara eksplisit agar tidak ada alur data yang terputus.

| Layanan Lama | Pemakaian Aktual di Kode Pemantik | Pengganti pada Arsitektur VPS + PostgreSQL Murni |
| :--- | :--- | :--- |
| **Supabase Database + PostgREST** | ~279 pemanggilan client di `apps/web` dan ~44 kueri langsung dari 2 aplikasi Flutter | **PostgreSQL 16** lokal (`127.0.0.1:5432`) + **PgBouncer** (`127.0.0.1:6432`) + driver `pg` / Drizzle ORM di Next.js + endpoint REST `/api/mobile/*` |
| **Supabase Row Level Security (RLS)** | Policy berbasis `auth.uid()`, `jwt_user_role()`, `jwt_school_id()`, `jwt_community_id()`, dan `jwt_student_id()` | Validasi otorisasi wajib di server aplikasi (helper terpusat `requireSessionContext` dan filter eksplisit `school_id` / `community_id` / `student_id` di setiap kueri) |
| **Supabase Auth (`auth.users`)** | Login akun portal & guru, `auth.admin.createUser`, `deleteUser`, `updateUserById`, `getUser`, `getSession` di 15 berkas web + 2 Edge Functions | Kolom `email` dan `password_hash` langsung pada `public.users`, verifikasi `bcryptjs`, serta penandatanganan JWT HS256 menggunakan pustaka `jose` |
| **Supabase Storage** | Bucket `question_media` (gambar, audio, video soal) dan `releases` (berkas APK hingga 200 MB) | Direktori disk lokal `/var/www/pemantik-storage/{question_media,releases}` yang disajikan langsung oleh **Nginx** dengan dukungan *byte-range* |
| **Supabase Realtime** | 3 kanal WebSocket di web: `realtime_system_logs`, `public:notifications`, dan `stage_timeline_changes` | *Polling* HTTP ringan (interval 15 sampai 30 detik) atau Server-Sent Events (SSE) dari Route Handler Next.js |
| **Supabase Edge Functions + `pg_cron`** | 4 fungsi autentikasi/data mobile (`authenticate-student`, `authenticate-teacher`, `refresh-student-profile`, `get-guru-data`) dan 2 fungsi terjadwal (`cron-auto-transition`, `deactivate-expired-access`) | Route Handler Next.js di `/api/mobile/*` dan `/api/internal/cron/*` yang dipicu oleh **Linux `crontab` / `systemd-timer`** |
| **Vercel Serverless** | Menjalankan `apps/web` (Next.js 16.2.9) | Proses Node.js 20 LTS yang dikelola **PM2** atau `systemd` di belakang *reverse proxy* **Nginx** + SSL Let's Encrypt |

### Aturan Emas Penelusuran Ketergantungan sampai Akar

Setiap kali Anda mengubah satu berkas pada proses migrasi ini, Anda dilarang menganggap pekerjaan selesai hanya karena berkas tersebut bebas garis merah TypeScript atau Dart. Anda wajib menelusuri dua arah:

1. Hulu (Sumber Data dan Kontrak Input) menuntut pemeriksaan asal nilai `user_id`, `role`, `school_id`, `community_id`, atau `student_id`. Pastikan nilai tersebut berasal dari JWT yang sudah diverifikasi tanda tangannya di server, bukan dari parameter request/body kiriman klien. Periksa pula kesesuaian tipe data kembalian driver `pg` (misalnya `numeric` PostgreSQL yang dikembalikan sebagai `string` oleh `node-postgres`, atau `timestamptz` sebagai objek `Date`) terhadap format JSON PostgREST yang sebelumnya diharapkan kode pemanggil.
2. Hilir (Seluruh Pemakai Data) menuntut pemeriksaan seluruh komponen UI, Server Action, Route Handler, View SQL (`v_assessment_report`), skrip ekspor Excel, hingga aplikasi Flutter yang membaca hasil fungsi ini. Jika struktur respons berubah satu kolom saja, perbarui semua pemakainya dalam satu perubahan yang sama.

## 2. Bagian I: Migrasi Database PostgreSQL Murni dan Penyimpanan Berkas

Bagian ini menyiapkan fondasi data sebelum kode Web dan Mobile disentuh.

### 2.1 Prasyarat Versi dan Ekstensi PostgreSQL

Wajib menginstal **PostgreSQL versi 15, 16, atau 17** (disarankan PostgreSQL 16). Jangan memakai PostgreSQL 14 atau lebih lama karena view `v_assessment_report` pada `supabase/migrations/20260903000004_fix_v_assessment_report.sql` menggunakan klausa `WITH (security_invoker = true)` yang baru didukung sejak PostgreSQL 15.

Ekstensi yang wajib diaktifkan pada database target sebelum mengimpor skema:

```sql
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";
```

### 2.2 Pelepasan Ketergantungan Skema `auth.users` tanpa Reset Password Pengguna

Pada skema awal (`supabase/migrations/20250613000001_initial_schema.sql` baris 101 sampai 103), tabel `public.users` memiliki *foreign key* langsung ke `auth.users(id)` milik GoTrue Supabase:

```sql
id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE
```

Agar seluruh pengguna lama (`super_admin`, `question_admin`, `community`, `school`, `teacher`, dan `peneliti`) tetap bisa masuk menggunakan password lama tanpa reset massal, jalankan prosedur berikut saat ekspor-impor:

1. Periksa algoritma hash password di Supabase sebelum ekspor melalui SQL Editor Supabase:
   ```sql
   SELECT LEFT(encrypted_password, 4) AS hash_prefix, COUNT(*)
   FROM auth.users
   GROUP BY 1;
   ```
   Jika seluruh baris berawalan `$2a$`, `$2b$`, atau `$2y$`, hash tersebut adalah **bcrypt** standar dan kompatibel langsung dengan `bcryptjs.compare()` di Node.js. Jika ditemukan awalan `$argon2`, tambahkan pustaka `@node-rs/argon2` pada helper verifikasi password untuk menangani dua format hash sekaligus.
2. Ekspor skema `public` dan tabel `auth.users` dari Supabase menggunakan `pg_dump` ke berkas cadangan sementara.
3. Transformasi tabel `public.users` di PostgreSQL VPS dengan menambahkan kolom kredensial, menyalin data dari `auth.users`, lalu melepas ketergantungan skema `auth`:
   ```sql
   ALTER TABLE public.users
     ALTER COLUMN id SET DEFAULT gen_random_uuid(),
     ADD COLUMN IF NOT EXISTS email TEXT UNIQUE,
     ADD COLUMN IF NOT EXISTS password_hash TEXT;

   UPDATE public.users u
   SET
     email = au.email,
     password_hash = au.encrypted_password
   FROM auth.users au
   WHERE u.id = au.id;

   ALTER TABLE public.users
     DROP CONSTRAINT IF EXISTS users_id_fkey;
   ```
   Setelah memverifikasi tidak ada baris `public.users` aktif yang memiliki `email IS NULL` atau `password_hash IS NULL`, skema `auth` sementara di PostgreSQL VPS dapat dihapus.

### 2.3 Objek SQL yang Wajib Dipertahankan vs Dihapus

Dari audit 62 berkas di `supabase/migrations/`, berikut perlakuan tiap kelompok objek SQL di PostgreSQL murni:

1. **Pertahankan 100% (Tabel, Enum, Trigger Bisnis, View, dan 10 Fungsi RPC):**
   * Seluruh tipe `ENUM` (`user_role`, `question_type`, `difficulty_level`, `subject_area`, `gender`, `ses_class`, `session_status`, `answer_status`, `sync_status`).
   * Seluruh trigger bisnis: `update_updated_at()`, `sync_package_question_count()`, `trg_auto_assign_package_questions()`, `calculate_student_ses_score()`, `recalculate_student_ses_on_variable_update()`, `handle_session_completion_for_retake()`, dan trigger `updated_at` pada `assessment_phase_requests` serta `app_releases`.
   * View pelaporan utama: `v_assessment_report` (versi terakhir pada `20260903000004_fix_v_assessment_report.sql`).
   * Kesepuluh fungsi RPC PL/pgSQL (hasil audit membuktikan tidak ada satu pun dari 10 fungsi ini yang memanggil `auth.uid()` atau `request.jwt.claims` di dalam badannya, sehingga semuanya berjalan langsung di PostgreSQL murni):
     * `advance_student_level(p_session_id, p_current_level_id)` (`20260811052503_fix_advance_level_case_a.sql`)
     * `insert_sandbox_school_data(...)` (`20260803171100_update_sandbox_rpc_multiple_categories.sql`)
     * `get_community_item_analysis(p_community_id, p_phase)` (`20260822000000_item_analysis_rpc.sql`)
     * `get_superadmin_dashboard_stats(...)` (`20260828045016_add_global_stats_rpc.sql`)
     * `get_peneliti_dashboard_stats()` (`20260903000000_peneliti_dashboard_rpc.sql`)
     * `get_peneliti_komparatif_stats(...)` (`20260903000001_peneliti_komparatif_rpc.sql`)
     * `get_peneliti_ses_stats()` (`20260903000002_peneliti_ses_rpc.sql`)
     * `get_peneliti_soal_stats()` (`20260903000003_peneliti_soal_rpc.sql`)
     * `get_peneliti_wilayah_stats()` (`20260911000001_peneliti_wilayah_rpc.sql`)
     * `get_capaian_perkembangan_data(p_scope, p_scope_id, p_category_id)` (`20261206000001_capaian_perkembangan_rpc.sql`)
2. **Hapus atau Nonaktifkan saat Migrasi ke PostgreSQL Murni:**
   * Berkas `ADD_STORAGE_BUCKET.sql` (merujuk ke `storage.buckets` dan `storage.objects` milik Supabase Storage).
   * Fungsi `public.custom_access_token_hook(event jsonb)` pada `20250613000003_auth_hook.sql` (khusus GoTrue Auth Hook).
   * Komentar/jadwal `cron.schedule(...)` dan `net.http_post(...)` pada `20260710170001_cron_auto_transition.sql` (digantikan oleh `crontab` Linux).
   * Seluruh `CREATE POLICY` dan `ENABLE ROW LEVEL SECURITY` beserta helper `jwt_user_role()`, `jwt_user_role_extended()`, `jwt_community_id()`, `jwt_school_id()`, `jwt_school_id_student()`, dan `jwt_student_id()`, karena aplikasi akan terhubung melalui satu *database role* terbatas milik backend (`pemantik_app`) dan otorisasi ditegakkan di kode server.

### 2.4 Migrasi Fisik Berkas Storage dan Penulisan Ulang URL di Database

Audit kode menunjukkan aplikasi menggunakan **dua bucket publik** di Supabase Storage:
1. `question_media` (diunggah melalui `apps/web/src/app/actions/questions.ts` ke path `uploads/<nama_file>`).
2. `releases` (diunggah melalui `apps/web/src/app/api/upload-apk/route.ts` dan `apps/web/src/app/actions/releases.ts` ke path `pemantik-<versi>-<timestamp>.apk`).

**Risiko Akar yang Sering Terlewat:** Tabel `questions` menyimpan URL penuh berdomain `supabase.co` pada tiga kolom teks (`question_image_url`, `question_audio_url`, `question_video_url`) **dan di dalam kolom JSONB `options`** (untuk tipe soal pilihan gambar atau seret-lepas, sebagaimana dibaca oleh `OfflineMediaDownloader` di `apps/mobile/application_guru/lib/features/asesmen/asesmen_provider.dart` baris 268 dan ditulis ulang oleh `api_routes.dart` baris 66). Tabel `app_releases` juga menyimpan URL penuh di `download_url`. Jika URL lama tidak ditulis ulang di database, semua gambar/audio/video soal lama dan tautan unduh APK akan mati begitu proyek Supabase dihentikan.

Prosedur migrasi storage:
1. Unduh seluruh isi bucket `question_media` dan `releases` dari Supabase ke VPS pada direktori:
   * `/var/www/pemantik-storage/question_media/uploads/...`
   * `/var/www/pemantik-storage/releases/...`
2. Siapkan blok lokasi statis di Nginx sehingga berkas dapat diakses publik lewat `https://domain-anda.id/storage/question_media/...` dan `https://domain-anda.id/storage/releases/...`.
3. Jalankan SQL penulisan ulang URL di dalam transaksi PostgreSQL:
   ```sql
   BEGIN;

   UPDATE public.questions
   SET
     question_image_url = REPLACE(question_image_url, 'https://bhrqorbjdmlewwmlajfg.supabase.co/storage/v1/object/public/', 'https://domain-anda.id/storage/'),
     question_audio_url = REPLACE(question_audio_url, 'https://bhrqorbjdmlewwmlajfg.supabase.co/storage/v1/object/public/', 'https://domain-anda.id/storage/'),
     question_video_url = REPLACE(question_video_url, 'https://bhrqorbjdmlewwmlajfg.supabase.co/storage/v1/object/public/', 'https://domain-anda.id/storage/'),
     options = REPLACE(options::text, 'https://bhrqorbjdmlewwmlajfg.supabase.co/storage/v1/object/public/', 'https://domain-anda.id/storage/')::jsonb
   WHERE
     question_image_url LIKE '%supabase.co%'
     OR question_audio_url LIKE '%supabase.co%'
     OR question_video_url LIKE '%supabase.co%'
     OR options::text LIKE '%supabase.co%';

   UPDATE public.app_releases
   SET download_url = REPLACE(download_url, 'https://bhrqorbjdmlewwmlajfg.supabase.co/storage/v1/object/public/', 'https://domain-anda.id/storage/')
   WHERE download_url LIKE '%supabase.co%';

   COMMIT;
   ```

### 2.5 Pemeriksaan Wajib Setelah Migrasi Database
* Pastikan jumlah baris (`COUNT(*)`) di setiap tabel pada PostgreSQL VPS sama persis dengan Supabase asal (`communities`, `schools`, `users`, `classes`, `class_teachers`, `students`, `ses_variables`, `ses_thresholds`, `question_categories`, `question_levels`, `questions`, `assessment_packages`, `assessment_access`, `assessment_phase_requests`, `school_assessment_stages`, `assessment_sessions`, `student_answers`, `assessment_retake_requests`, `interventions`, `intervention_tags`, `intervention_tag_links`, `notifications`, `system_logs`, `system_settings`, `app_releases`, `ai_analysis_jobs`, `ai_knowledge_nodes`, `ai_knowledge_edges`, `dapodik_import_batches`, `dapodik_parse_cache`).
* Jalankan `SELECT COUNT(*) FROM v_assessment_report;` dan pastikan hasilnya tidak kosong serta `current_level_id` pada sesi selesai tidak hilang (mengacu pada catatan di `Dokumen panduan migrasi.md`).
* Pastikan kueri `SELECT COUNT(*) FROM questions WHERE options::text LIKE '%supabase.co%' OR question_image_url LIKE '%supabase.co%';` menghasilkan `0`.
* Uji satu URL gambar soal dan satu URL APK melalui `curl -I https://domain-anda.id/storage/...` dan pastikan status HTTP `200 OK` serta header `Accept-Ranges: bytes` muncul.

## 3. Bagian II: Perbaikan Aplikasi Web dan Paket Bersama (`packages/supabase` & `apps/web`)

Bagian ini khusus membahas perubahan di sisi server dan portal web Next.js, terpisah dari perubahan kode Dart pada aplikasi mobile. Namun, endpoint REST API yang akan melayani aplikasi mobile dibuat di dalam `apps/web/src/app/api/mobile/...` pada tahap ini agar satu proses backend di VPS melayani Web dan Mobile sekaligus.

### 3.1 Strategi Lapisan Database untuk Memangkas Risiko pada 101 Berkas Web

Audit menemukan tepat **101 berkas** di `packages/supabase` dan `apps/web` yang mengimpor `@pemantik/supabase` atau `@supabase/supabase-js` (terdiri atas 1 berkas paket client, 28 Server Actions, 13 API Route Handlers, 1 pustaka kueri laporan, 52 Server Component Pages/Layouts, dan 5 Client Components).

Anda perlu menerapkan penggantian bertingkat yang bersih:
1. Pasang `pg` (`@types/pg`), `drizzle-orm` (opsional bila ingin *type-safe query builder* di atas `pg`), dan `jose` (untuk tanda tangan serta verifikasi JWT di Edge/Node runtime Next.js).
2. Buat modul koneksi terpusat di `packages/supabase/src/db.ts` (atau paket baru `packages/db`) yang memakai `Pool` dari `pg` dengan batas `max: 20` koneksi menuju PgBouncer (`DATABASE_URL=postgresql://pemantik_app:...@127.0.0.1:6432/pemantik`), serta simpan instance `Pool` pada `globalThis` saat mode development agar *hot-reload* Next.js tidak menghabiskan koneksi PostgreSQL.
3. Pertahankan ekspor semua tipe TypeScript di `packages/supabase/src/types.ts` dan `packages/supabase/src/index.ts` (`Database`, `UserRole`, `Community`, `School`, `Student`, `AssessmentSession`, dll.) agar ratusan import tipe di `apps/web` tidak rusak.

**Perhatian Khusus Konversi Tipe `node-postgres` (`pg`):**
PostgREST/Supabase sebelumnya mengubah beberapa tipe PostgreSQL secara otomatis ke JSON, sedangkan driver `pg` mengembalikan:
* `BIGINT` dan `NUMERIC` / `DECIMAL` (seperti `score`, `ses_score`, atau hasil `COUNT(*)` / `AVG(...)` pada SQL biasa) sebagai **`string`**, bukan `number`. Pastikan memakai `Number(...)` atau daftarkan parser OID `types.setTypeParser(1700, parseFloat)` dengan hati-hati, lalu cek semua grafik Recharts/D3 dan perhitungan rata-rata.
* `TIMESTAMPTZ` dan `DATE` dikembalikan oleh `pg` sebagai objek **`Date` JavaScript**, sementara komponen Client Next.js yang menerima *props* dari Server Component atau kode yang memanggil `.slice(0, 10)` / `.split("T")` mengharapkan **`string` ISO 8601**. Konversikan `Date` ke `.toISOString()` di lapisan query/mapper atau set parser tanggal agar kontrak data ke komponen UI tetap identik.

### 3.2 Daftar Lengkap Berkas Web yang Diubah per Subsistem, Risiko, Effort, dan Cek Akar

#### Subsistem W1: Paket Database dan Konfigurasi Build (`packages/supabase` & `apps/web`)
Estimasi pengerjaan subsistem ini berkisar 1 sampai 2 hari (tingkat usaha sedang). Berkas yang wajib diubah meliputi:
1. `packages/supabase/package.json` (ganti dependensi `@supabase/supabase-js` dengan `pg`, `@types/pg`, `jose`).
2. `packages/supabase/src/client.ts` (hapus `createBrowserClient` dan `createServerClient` berbasis Supabase; ganti dengan ekspor `dbPool`, helper `query()`, dan helper `withTransaction()`).
3. `packages/supabase/src/helpers/rls.ts` (ganti dekode base64 mentah dengan helper verifikasi JWT terverifikasi `verifyAccessToken()` berbasis `jose`).
4. `packages/supabase/src/index.ts` (perbarui ekspor client ke helper DB baru, pertahankan seluruh ekspor tipe dari `./types`).
5. `apps/web/package.json` (hapus `@supabase/supabase-js`, tambahkan `jose`, pastikan `bcryptjs` tetap ada).
6. `apps/web/next.config.ts` (tambahkan `output: "standalone"` jika ingin ukuran produksi hemat memori di VPS, pertahankan `serverActions.bodySizeLimit: "200mb"` dan `transpilePackages`).
7. `.env.local` dan `apps/web/.env.local` (hapus `NEXT_PUBLIC_SUPABASE_URL`, `NEXT_PUBLIC_SUPABASE_ANON_KEY`, `SUPABASE_SERVICE_ROLE_KEY`; ganti dengan `DATABASE_URL`, `JWT_SECRET`, `STUDENT_JWT_SECRET`, `CRON_SECRET`, `STORAGE_ROOT_DIR`, `PUBLIC_STORAGE_BASE_URL`, dan `GEMINI_API_KEY`).

Risiko dan pemeriksaan akar pada subsistem W1:
* Pastikan tidak ada satu pun variabel berawalan `NEXT_PUBLIC_` yang memuat rahasia database atau `JWT_SECRET`.
* Pastikan `createBrowserClient` benar-benar dihapus sehingga tidak ada kode client browser yang mencoba membuka koneksi TCP `pg` (yang akan menyebabkan gagal build Webpack di Next.js karena modul `net`/`tls`/`fs` Node.js tidak tersedia di browser).

#### Subsistem W2: Autentikasi Web, Middleware, JWT, dan Manajemen Pengguna (18 Berkas)
Estimasi pengerjaan subsistem ini adalah 2 sampai 3 hari (tingkat usaha tinggi) karena menyentuh keamanan seluruh pintu masuk aplikasi.

Temuan keamanan akar pada kode saat ini yang wajib diperbaiki: pada `apps/web/src/roleMiddleware.ts` baris 19 sampai 26 (`decodeJwtPayload`) dan `apps/web/src/proxy.ts` baris 16 (`student_jwt`), middleware saat ini **hanya memeriksa keberadaan cookie atau men-decode Base64 payload JWT tanpa memverifikasi tanda tangan kriptografi (`HMAC-SHA256`)**, lalu menyuntikkan header `x-user-role`, `x-user-id`, `x-community-id`, dan `x-school-id` ke request. Di PostgreSQL murni tanpa RLS Supabase sebagai jaring pengaman kedua, celah ini berbahaya karena siapa pun yang memalsukan cookie JWT buatan sendiri bisa menyamar menjadi `super_admin`.

Perbaikan wajib pada middleware dan autentikasi:
* Gunakan `jwtVerify(token, secretKey)` dari pustaka `jose` di dalam `proxy.ts` dan `roleMiddleware.ts`.
* Hapus paksa (`requestHeaders.delete(...)`) header `x-user-role`, `x-user-id`, `x-community-id`, `x-school-id`, dan `x-student-id` yang datang dari luar sebelum menyetel nilai hasil verifikasi JWT, sehingga klien eksternal tidak bisa menyuntikkan header palsu ke API Route atau Server Action.
* Ganti nama cookie hardcoded `sb-bhrqorbjdmlewwmlajfg-auth-token` di `roleMiddleware.ts` dan `auth.ts` menjadi nama cookie aplikasi sendiri (misalnya `pemantik_session`), dan baca klaim `sub`, `user_role`, `community_id`, serta `school_id` langsung dari payload JWT terverifikasi (tanpa mempercayai cookie terpisah `sb-user-role`, `sb-community-id`, `sb-school-id` yang tidak bertanda tangan).

Daftar lengkap 18 berkas yang diubah pada subsistem W2:
1. `apps/web/src/proxy.ts`: Verifikasi tanda tangan `student_jwt` memakai `jose` (`STUDENT_JWT_SECRET`) dan teruskan `x-student-id`, `x-school-id`, `x-class-id` ke request header.
2. `apps/web/src/roleMiddleware.ts`: Verifikasi tanda tangan cookie sesi portal memakai `jose` (`JWT_SECRET`), bersihkan header `x-user-*` bawaan request, dan teruskan klaim terverifikasi.
3. `apps/web/src/app/actions/auth.ts`: Ganti lookup `admin.auth.admin.getUserById` + `anonClient.auth.signInWithPassword` menjadi satu kueri `SELECT id, role, username, email, password_hash, community_id, school_id, is_active FROM public.users WHERE username = $1`, cek `maintenance_mode` di `system_settings`, verifikasi `bcrypt.compare(password, user.password_hash)`, tanda tangani JWT dengan `SignJWT` (`jose`), set cookie `httpOnly`, dan perbarui `last_login_at`. Perbarui juga `requireAuth()` agar memverifikasi JWT dari cookie dan hapus pembacaan langsung cookie teks `sb-user-role`.
4. `apps/web/src/app/actions/studentAuth.ts`: Hapus `supabase.functions.invoke('authenticate-student')`; ganti dengan fungsi server bersama `authenticateStudentCore(username, pin)` yang mencari siswa di `public.students` (beserta join `schools`, `classes`, `ses_variables`), memverifikasi `bcrypt.compare(pin, student.pin_hash)`, memperbarui `students.last_login_at`, menandatangani `student_jwt` (klaim `sub`, `user_role: 'student'`, `student_id`, `school_id`, `class_id`, `community_id`), dan menyetel cookie `student_jwt` serta `student_data`.
5. `apps/web/src/app/actions/communities.ts`: Ganti `supabase.auth.admin.createUser`, `updateUserById`, dan `deleteUser` (baris 94, 123, 257, 358, 384, 532) dengan `bcrypt.hash(password, 10)` dan operasi `INSERT` / `UPDATE` / `DELETE` langsung pada `public.users` di dalam satu transaksi database (`BEGIN ... COMMIT`) bersama tabel `communities`.
6. `apps/web/src/app/actions/schools.ts`: Ganti 10 titik pemanggilan `supabase.auth.admin.*` (baris 160, 188, 337, 474, 501, 565, 932, 955, 974, 1259) dengan transaksi SQL langsung ke `public.users` dan `public.schools`. Pastikan penghapusan `interventions` sebelum menghapus `users` (baris 328, karena `ON DELETE RESTRICT` pada `interventions.submitted_by`) tetap berada dalam satu transaksi.
7. `apps/web/src/app/actions/teachers.ts`: Ganti 6 titik `supabase.auth.admin.*` (baris 67, 103, 210, 247, 375, 410, 437) dengan operasi langsung ke `public.users` + `class_teachers` dalam satu transaksi.
8. `apps/web/src/app/actions/penelitiAdmins.ts`: Ganti 5 titik `admin.auth.admin.*` (baris 76, 101, 139, 155, 181) dengan hash bcrypt dan CRUD `public.users` (`role = 'peneliti'`).
9. `apps/web/src/app/actions/questionAdmins.ts`: Ganti 5 titik `admin.auth.admin.*` (baris 77, 102, 140, 160, 186) dengan hash bcrypt dan CRUD `public.users` (`role = 'question_admin'`).
10. `apps/web/src/app/actions/sandbox.ts`: Ganti pembuatan & penghapusan akun sandbox (`auth.admin.createUser` & `deleteUser` di baris 85, 117, 195) serta pemanggilan `supabase.rpc("insert_sandbox_school_data", ...)` (baris 159) dengan transaksi SQL + pemanggilan `SELECT insert_sandbox_school_data(...)`.
11. `apps/web/src/app/actions/dataMigration.ts`: Ganti 4 titik `auth.admin.*` (baris 331, 356, 436, 461) dengan insert langsung ke `public.users`.
12. `apps/web/src/app/api/migrate-longformat/route.ts`: Ganti 4 titik `auth.admin.*` (baris 411, 420, 450, 461) dengan insert transaksi ke `public.users`.
13. `apps/web/src/app/actions/notifications.ts`: Ganti `admin.auth.getUser(token)` (baris 36, 71) dengan helper verifikasi JWT sesi lokal.
14. `apps/web/src/app/actions/logs.ts`: Ganti `admin.auth.getUser(token)` (baris 171) dengan helper verifikasi JWT sesi lokal.
15. `apps/web/src/app/actions/questions.ts`: Ganti `admin.auth.getUser(token)` (baris 111, 215) dengan helper verifikasi JWT sesi lokal dan validasi `role IN ('super_admin', 'question_admin')`.
16. `apps/web/src/app/admin-soal/layout.tsx`: Ganti `supabase.auth.getSession()` (baris 29) dengan pembacaan sesi JWT server (`headers()` / helper sesi).
17. `apps/web/src/app/super-admin/layout.tsx`: Ganti `supabase.auth.getSession()` (baris 63) dengan pembacaan sesi JWT server + kueri `public.users`.
18. `apps/web/src/app/peneliti/layout.tsx`: Ganti `supabase.auth.getSession()` (baris 50) dengan pembacaan sesi JWT server + kueri `public.users`.

Pemeriksaan wajib sampai akar setelah perubahan subsistem W2:
* Uji alur *login* dan *logout* untuk ke-6 role portal (`super_admin`, `question_admin`, `community`, `school`, `teacher`, `peneliti`) pada `apps/web/src/app/login/LoginForm.tsx` dan pastikan redirect ke masing-masing dashboard berfungsi.
* Uji *login* siswa web (`/siswa/login`) -> masuk ke lobby (`/siswa/asesmen/[sessionId]/lobby`) -> pengerjaan -> hasil, serta cek kolom `students.last_login_at` terisi.
* Uji fitur tambah akun, ubah password, nonaktifkan akun, dan hapus akun pada tiap role (Komunitas, Sekolah, Guru, Admin Soal, Admin Peneliti, dan Sandbox), lalu langsung coba login menggunakan akun yang baru dibuat dan yang baru diubah password-nya.
* Uji skenario gagal: kirim cookie JWT yang diubah 1 karakter pada payload-nya dan pastikan `roleMiddleware.ts` serta `proxy.ts` menolak akses (redirect ke `/login`).

#### Subsistem W3: Penyimpanan Berkas Lokal Pengganti Supabase Storage (3 Berkas)
Estimasi pengerjaan subsistem ini adalah 1 hari (tingkat usaha rendah sampai sedang).

Temuan performa penting di VPS 4 GB RAM: pada `apps/web/src/app/api/upload-apk/route.ts` baris 45 sampai 46 dan `apps/web/src/app/actions/releases.ts` baris 20 sampai 21, berkas APK hingga 200 MB dibaca utuh ke memori menggunakan `Buffer.from(await file.arrayBuffer())`. Di VPS dengan RAM 4 GB, dua unggahan besar bersamaan dapat mendongkrak memori proses Node.js hingga ratusan MB. Saat menulis ke disk lokal VPS, gunakan *stream* (`Readable.fromWeb(file.stream())` disambungkan dengan `pipeline` ke `fs.createWriteStream(...)`), validasi ekstensi serta MIME type, dan cegah *path traversal* (`path.basename`).

Daftar berkas yang diubah pada subsistem W3:
1. Buat helper baru `apps/web/src/lib/storage/localStorage.ts` untuk menyimpan berkas ke `${process.env.STORAGE_ROOT_DIR}/releases` atau `${process.env.STORAGE_ROOT_DIR}/question_media/uploads`, menghapus berkas lama bila diperlukan, dan membentuk URL publik `${process.env.PUBLIC_STORAGE_BASE_URL}/...`.
2. `apps/web/src/app/api/upload-apk/route.ts`: Ganti `supabase.storage.from("releases").upload(...)` & `getPublicUrl(...)` dengan penulisan stream ke folder `releases` lokal, lalu `INSERT INTO app_releases`. Pastikan pemeriksaan peran memverifikasi JWT `super_admin`.
3. `apps/web/src/app/actions/releases.ts`: Ganti upload/hapus pada bucket `releases` dengan helper disk lokal (atau satukan agar UI `apps/web/src/app/super-admin/pengaturan/rilis/RilisFormClient.tsx` hanya memakai satu jalur upload yang konsisten).
4. `apps/web/src/app/actions/questions.ts`: Pada fungsi unggah media soal (baris 218 sampai 235), ganti `admin.storage.from("question_media")` dengan penulisan berkas ke `${STORAGE_ROOT_DIR}/question_media/uploads/<fileName>` dan kembalikan URL publik baru.

Pemeriksaan wajib sampai akar setelah perubahan subsistem W3:
* Telusuri ke hilir: unggah gambar, audio, dan video baru dari halaman Admin Soal -> pastikan URL tersimpan di `questions` -> buka pratinjau soal di Web Siswa (`AssessmentForm.tsx`) -> unduh paket offline di Aplikasi Guru (`asesmen_provider.dart`) -> pastikan berkas media berhasil diunduh dan disajikan ke Aplikasi Siswa via WiFi lokal.
* Unggah berkas APK uji di halaman Super Admin Rilis (`RilisFormClient.tsx`), pantau pemakaian RAM proses Node.js (`pm2 monit`), dan pastikan tautan unduh pada `app_releases` bisa diunduh penuh dari perangkat Android.

#### Subsistem W4: Penghapusan Client-Side Supabase dan Penggantian Realtime (5 Berkas Client Component)
Estimasi pengerjaan subsistem ini adalah 1 hari (tingkat usaha sedang). Kelima berkas pengguna `createBrowserClient()` di seluruh repo adalah:
1. `apps/web/src/app/super-admin/laporan/SuperAdminReportDashboard.tsx`: Pemanggilan `createBrowserClient()` di baris 7 dan 69 adalah **kode mati (*dead code*)** karena variabel `supabase` tidak pernah dipakai di seluruh berkas (pengambilan data sudah melalui `fetch("/api/report/superadmin-data")` dan ekspor melalui `"/api/export/detailed-results"`). Hapus baris 7 dan 69.
2. `apps/web/src/app/super-admin/dashboard/ExportDataModal.tsx`: Baris 26 sampai 27 memanggil `supabase.from("ses_variables").select("id, name")` langsung dari browser saat tombol ekspor CSV ditekan. Pindahkan pengambilan `ses_variables` ke Server Action di `apps/web/src/app/actions/ses.ts` (atau teruskan sebagai *props* dari `apps/web/src/app/super-admin/dashboard/page.tsx`), lalu hapus `createBrowserClient()`.
3. `apps/web/src/app/super-admin/log-sistem/SystemLogViewer.tsx`: Baris 12 sampai 30 membuka kanal WebSocket `.channel("realtime_system_logs")` pada perubahan tabel `system_logs`. Ganti dengan *polling* ringan setiap 15 detik menggunakan `setInterval` (yang dihentikan saat tab tidak aktif via `document.visibilityState`) memanggil fungsi baca log di `apps/web/src/app/actions/logs.ts`.
4. `apps/web/src/components/shared/NotificationBell.tsx`: Baris 33 sampai 55 memanggil `supabase.auth.getSession()` lalu berlangganan `.channel("public:notifications")`. Ganti dengan pemanggilan Server Action di `apps/web/src/app/actions/notifications.ts` saat komponen dimuat dan *polling* setiap 30 detik (ketika tab terlihat). Pastikan `clearInterval` dipanggil pada `useEffect` *cleanup* agar tidak terjadi kebocoran memori.
5. `apps/web/src/components/shared/StageTimeline.tsx`: Baris 32 sampai 50 berlangganan `.channel("stage_timeline_changes")` pada tabel `school_assessment_stages`. Ganti dengan *polling* ringan setiap 20 sampai 30 detik (memanggil `router.refresh()` hanya jika nilai `current_stage` / `stage_updated_at` dari endpoint cek status berubah) sehingga tidak memicu render ulang penuh yang tidak perlu.

Pemeriksaan wajib sampai akar setelah perubahan subsistem W4: periksa komponen yang merender `NotificationBell` (semua layout role) dan `StageTimeline` (halaman `komunitas/akses-ujian`, `sekolah/akses-ujian`, dll.), serta pastikan tidak ada request *polling* beruntun (*request storm*) saat berpindah halaman dan semua timer dibersihkan saat *unmount*.

#### Subsistem W5: Migrasi Kueri Server Actions, Route Handlers, dan Server Components Web (78 Berkas Sisanya)
Estimasi pengerjaan subsistem ini adalah 4 sampai 6 hari secara bertahap per modul (tingkat usaha tinggi).

Risiko utama yang wajib dijaga: karena RLS dimatikan, setiap Server Action dan API Route **wajib memvalidasi cakupan tenant** dari sesi pengguna yang terverifikasi:
* Role `community` hanya boleh membaca/mengubah data dengan `community_id = session.communityId` (atau sekolah yang `schools.community_id = session.communityId`).
* Role `school` dan `teacher` hanya boleh membaca/mengubah data dengan `school_id = session.schoolId` (dan khusus `teacher`, daftar kelas/siswa yang diampu melalui `class_teachers` bila memang dibatasi seperti di `guru/dashboard/page.tsx`).
* Role `student` hanya boleh membaca/mengubah sesi dan jawaban dengan `student_id = session.studentId`.

Daftar lengkap berkas yang diubah per kelompok:
* Kelompok Server Actions (`apps/web/src/app/actions/`):
  * `assessment.ts`, `assessmentActions.ts` (termasuk pemanggilan RPC `SELECT advance_student_level($1, $2)` di baris 113)
  * `classes.ts`
  * `geminiGraph.ts` (pastikan alur baca `interventions` dan simpan ke `ai_analysis_jobs`, `ai_knowledge_nodes`, `ai_knowledge_edges` dibungkus transaksi)
  * `interventions.ts` (9 fungsi kueri/mutasi termasuk logika penyelesaian otomatis `shouldCompleteStage` -> `current_stage = 'selesai'`; ekstrak logika inti ini ke fungsi layanan server agar bisa dipakai bersama oleh endpoint mobile guru)
  * `penelitiAnalisis.ts` (pemanggilan RPC `SELECT * FROM get_peneliti_komparatif_stats(...)`)
  * `phaseRequests.ts`
  * `profileActions.ts`
  * `questionCategories.ts`
  * `retake-requests.ts`
  * `ses.ts`
  * `settings.ts`
  * `stages.ts`
  * `studentData.ts`
  * `students.ts`
* Kelompok API Route Handlers (`apps/web/src/app/api/`):
  * `communities-list/route.ts`
  * `dapodik-import/[batchId]/route.ts` (dan cek pemanggil di `parse-excel` bila memakai cache `dapodik_parse_cache`)
  * `export/detailed-results/route.ts` (di PostgreSQL murni lewat TCP lokal `pg`, batas HTTP 414 URI Too Long milik PostgREST sudah hilang karena parameter bisa dikirim lewat `WHERE session_id = ANY($1::uuid[])`, namun tetap pertahankan penarikan bertahap/streaming agar pemakaian RAM saat ekspor ribuan baris di VPS 4 GB tetap rendah)
  * `export/questions/route.ts`
  * `guru/report/route.ts`
  * `report/community-data/route.ts`
  * `report/community-sections/route.ts`
  * `report/school-data/route.ts`
  * `report/school-sections/route.ts`
  * `report/superadmin-data/route.ts` (termasuk pemanggilan RPC `get_superadmin_dashboard_stats`)
  * `sekolah/ujian-ulang/route.ts`
* Kelompok Pustaka Kueri Laporan (`apps/web/src/lib/`):
  * `capaian/server-query.ts` (pemanggilan RPC `get_capaian_perkembangan_data` beserta kueri fallback-nya).
* Kelompok Halaman dan Layout Server Components (`apps/web/src/app/`):
  * Super Admin (13 berkas): `super-admin/dashboard/page.tsx`, `super-admin/guru/page.tsx`, `super-admin/komunitas/page.tsx`, `super-admin/laporan/page.tsx`, `super-admin/log-sistem/page.tsx`, `super-admin/pengaturan-ses/page.tsx`, `super-admin/pengaturan/rilis/page.tsx`, `super-admin/persetujuan/page.tsx`, `super-admin/sebaran-ses/page.tsx`, `super-admin/sekolah/page.tsx`, `super-admin/sekolah/[id]/page.tsx`, `super-admin/sesi-siswa/page.tsx`, `super-admin/siswa/page.tsx`.
  * Admin Soal (1 berkas selain layout): `admin-soal/dashboard/page.tsx`.
  * Komunitas (10 berkas): `komunitas/layout.tsx`, `komunitas/dashboard/page.tsx`, `komunitas/akses-ujian/page.tsx`, `komunitas/dapodik/page.tsx`, `komunitas/guru/page.tsx`, `komunitas/intervensi/page.tsx`, `komunitas/laporan/page.tsx`, `komunitas/sekolah/page.tsx`, `komunitas/sekolah/[id]/page.tsx`, `komunitas/siswa/page.tsx`.
  * Sekolah (8 berkas): `sekolah/layout.tsx`, `sekolah/dashboard/page.tsx`, `sekolah/akses-ujian/page.tsx`, `sekolah/dapodik/page.tsx`, `sekolah/guru/page.tsx`, `sekolah/kelas/page.tsx`, `sekolah/laporan/page.tsx`, `sekolah/siswa/page.tsx`.
  * Guru Web (6 berkas): `guru/layout.tsx`, `guru/dashboard/page.tsx`, `guru/intervensi/page.tsx`, `guru/kelas/page.tsx`, `guru/siswa/page.tsx`, `guru/siswa/riwayat/page.tsx`.
  * Peneliti (6 berkas selain layout): `peneliti/dashboard/page.tsx` (RPC `get_peneliti_dashboard_stats`), `peneliti/analisis/page.tsx`, `peneliti/laporan/page.tsx`, `peneliti/ses/page.tsx` (RPC `get_peneliti_ses_stats`), `peneliti/soal/page.tsx` (RPC `get_peneliti_soal_stats`), `peneliti/wilayah/page.tsx` (RPC `get_peneliti_wilayah_stats`).
  * Siswa Web (6 berkas): `siswa/asesmen/[sessionId]/page.tsx`, `siswa/asesmen/[sessionId]/AssessmentForm.tsx`, `siswa/asesmen/[sessionId]/lobby/page.tsx`, `siswa/asesmen/[sessionId]/hasil/page.tsx`, `siswa/profil/page.tsx`, `siswa/profil/edit/page.tsx`.

#### Subsistem W6: Pembuatan Endpoint Baru Pengganti 6 Edge Functions dan PostgREST Mobile di `apps/web`
Estimasi pengerjaan subsistem ini adalah 2 sampai 3 hari (tingkat usaha sedang sampai tinggi). Sebelum mengubah aplikasi Flutter, buat rute API berikut di `apps/web/src/app/api/` (pastikan daftar `PUBLIC_PATHS` di `apps/web/src/roleMiddleware.ts` mengizinkan `/api/mobile` dan `/api/internal/cron` melewati redirect cookie HTML, karena rute-rute ini melakukan autentikasi Bearer Token sendiri dan wajib mengembalikan JSON, bukan redirect HTML `/login`):
  1. `POST /api/mobile/anak/login`: Porting logika `supabase/functions/authenticate-student/index.ts`. Mengembalikan `{ token, student }` tanpa `pin_hash`.
  2. `GET & POST /api/mobile/anak/profile`: Porting logika `supabase/functions/refresh-student-profile/index.ts` (hanya izinkan update pada 12 kolom di `ALLOWED_UPDATE_FIELDS` untuk `student_id` dari JWT).
  3. `GET /api/mobile/anak/questions-sync`: Menggantikan 3 kueri beruntun di `SyncService.syncCategoriesAndQuestions()` (`assessment_access` aktif dengan filter `valid_from <= NOW() AND valid_until >= NOW()` untuk `school_id` atau `community_id` siswa, beserta `question_categories`, `question_levels`, dan `questions` yang `is_published = true`) dalam **satu request HTTP** agar sinkronisasi di HP siswa jauh lebih cepat dan hemat koneksi DB.
  4. `POST /api/mobile/anak/sessions-sync`: Menggantikan upsert `assessment_sessions`, upsert `student_answers` (`ON CONFLICT (id) DO UPDATE`), dan pemanggilan RPC `advance_student_level` pada `SyncService.uploadCompletedSessions()` serta insert sesi baru di `assessment_lobby_page.dart`. Validasi ketat di server: pastikan `session.student_id === jwt.student_id`, dan tolak jawaban jika akses ujian sudah ditutup/kedaluwarsa dengan kode status yang dikenali klien (`403` / `session_expired`).
  5. `GET /api/mobile/anak/sessions-history`: Menggantikan `SyncService.syncPastSessions()` (mengambil seluruh `assessment_sessions` termasuk yang `is_void = true` beserta `student_answers` milik `jwt.student_id`).
  6. `GET /api/mobile/ses-variables`: Mengembalikan daftar `id, name, type` dari `ses_variables` untuk halaman edit profil siswa.
  7. `GET /api/mobile/releases/latest`: Mengembalikan rilis terbaru `is_active = true` dari `app_releases` untuk `UpdateService`.
  8. `POST /api/mobile/guru/login` & `POST /api/mobile/guru/refresh`: Porting logika `supabase/functions/authenticate-teacher/index.ts` (validasi `role === 'teacher'` dan `is_active === true`, verifikasi password dari `public.users.password_hash`, kembalikan `access_token`, `refresh_token`, `expires_at`, dan objek `teacher`).
  9. `POST /api/mobile/guru/data`: Porting penuh `supabase/functions/get-guru-data/index.ts` untuk ke-5 mode `body.type` (`dashboard`, `kelas`, `siswa`, `intervensi`, dan `download-offline`), plus mode `sesi-stats` (menggantikan kueri di `sesi_stats_provider.dart`) dan `siswa-riwayat` (menggantikan kueri di `siswa_riwayat_page.dart`, wajib memvalidasi siswa tersebut berada di `school_id` guru yang sedang login).
  10. `POST /api/mobile/guru/intervensi`: Menggantikan 4 kueri insert langsung di `intervensi_provider.dart` dan menyatukannya dengan logika `submitInterventionAction` milik web sehingga **pengecekan otomatis perubahan stage ke `'selesai'`** (`shouldCompleteStage`) ikut berjalan saat guru mengirim laporan intervensi dari aplikasi mobile!
  11. `POST /api/mobile/guru/sync-offline`: Menggantikan loop upsert satu per satu di `OfflineSyncService.syncAllToCloud()` dengan endpoint batch bertransaksi (`BEGIN ... COMMIT` per sesi: upsert `assessment_sessions` + batch upsert `student_answers`) dengan validasi `school_id === jwt.school_id`.
  12. `POST /api/internal/cron/auto-transition` & `POST /api/internal/cron/deactivate-expired-access`: Porting `supabase/functions/cron-auto-transition/index.ts` dan `supabase/functions/deactivate-expired-access/index.ts`, dilindungi header `Authorization: Bearer ${process.env.CRON_SECRET}`, ditambah pembersihan `DELETE FROM dapodik_parse_cache WHERE created_at < NOW() - INTERVAL '30 minutes'`.

### 3.3 Pemeriksaan Wajib Web Pasca-Perubahan
* Jalankan `pnpm --filter web type-check`, `pnpm --filter web lint`, dan `pnpm --filter web build`. Ketiganya wajib lulus tanpa error.
* Jalankan pencarian global `grep -rn "@supabase/supabase-js\|supabase\.co\|bhrqorbjdmlewwmlajfg" apps/web/ packages/` dan pastikan hasilnya nol.
* Periksa seluruh respons API `/api/mobile/*` ketika token kosong, kedaluwarsa, atau milik role lain: pastikan semuanya mengembalikan JSON HTTP `401` atau `403`, bukan halaman HTML `/login` (karena `roleMiddleware.ts` sudah mengecualikan `/api/mobile`).

## 4. Bagian III: Perbaikan Aplikasi Mobile (`application_anak` & `application_guru`)

Bagian ini khusus memetakan perubahan pada dua proyek Flutter di `apps/mobile/`. Kedua aplikasi memiliki arsitektur penyimpanan lokal SQLite (`drift`) yang harus dijaga utuh agar fitur pengerjaan ujian tanpa internet (*offline-first* dan *local WiFi LAN server*) tidak mengalami regresi.

### 4.1 Subbagian A: Aplikasi Siswa (`apps/mobile/application_anak`)

Estimasi pengerjaan subbagian ini adalah 2 sampai 3 hari (tingkat usaha sedang). Daftar lengkap berkas yang diubah:
  1. `apps/mobile/application_anak/pubspec.yaml`: Hapus dependensi `supabase_flutter: ^2.15.0`. Gunakan paket HTTP (`http` atau `dio`) untuk komunikasi REST API.
  2. `apps/mobile/application_anak/.env`: Hapus `SUPABASE_URL` dan `SUPABASE_ANON_KEY`; ganti dengan `API_BASE_URL=https://domain-anda.id`.
  3. `apps/mobile/application_anak/lib/core/supabase/supabase_client.dart`: Refaktor menjadi klien HTTP terpusat (misalnya `ApiClient` atau pertahankan nama kelas sementara saat transisi lalu bersihkan) yang membaca `student_jwt` dari `FlutterSecureStorage`, menyisipkan header `Authorization: Bearer <token>` serta `Content-Type: application/json`, dan menerapkan *timeout* jaringan (misalnya 15 detik).
  4. `apps/mobile/application_anak/lib/main.dart`: Hapus `await SupabaseConfig.initialize();` di baris 19. Pertahankan pembacaan kunci `'student_jwt'` dari `secureStorage` di baris 173 sampai 176 untuk pemulihan sesi siswa saat aplikasi dibuka tanpa internet.
  5. `apps/mobile/application_anak/lib/features/auth/providers/auth_provider.dart`:
     * Baris 66: Ganti `SupabaseConfig.client.functions.invoke('authenticate-student', ...)` menjadi `POST /api/mobile/anak/login`.
     * Baris 179: Ganti `SupabaseConfig.client.functions.invoke('refresh-student-profile', ...)` menjadi `GET` / `POST /api/mobile/anak/profile`.
  6. `apps/mobile/application_anak/lib/core/sync/sync_service.dart`:
     * `syncCategoriesAndQuestions()` (baris 19 sampai 158): Ganti 3 kueri PostgREST (`assessment_access`, `question_levels`, `questions`) dengan panggilan ke `GET /api/mobile/anak/questions-sync`. Pertahankan logika baris 134 sampai 152 yang menandai kategori lokal sebagai kedaluwarsa (`validUntil = now - 1 detik`) ketika akses dicabut admin, agar riwayat kategori di HP siswa tidak hilang namanya.
     * `uploadCompletedSessions()` (baris 184 sampai 357): Ganti upsert `assessment_sessions`, `_uploadSingleAnswer`, dan RPC `advance_student_level` dengan panggilan ke `POST /api/mobile/anak/sessions-sync`.
     * `syncPastSessions()` (baris 359 sampai 462): Ganti kueri `assessment_sessions` + `student_answers` dengan `GET /api/mobile/anak/sessions-history`.
  7. `apps/mobile/application_anak/lib/core/update/update_service.dart`: Baris 47 sampai 55, ganti kueri `app_releases` menjadi `GET /api/mobile/releases/latest` dengan `.timeout(const Duration(seconds: 3))` agar pembukaan aplikasi saat *offline* tidak tertahan.
  8. `apps/mobile/application_anak/lib/features/assessment/pages/assessment_lobby_page.dart`: Baris 170, ganti `SupabaseConfig.client.from('assessment_sessions').insert(...)` dengan panggilan ke endpoint sesi (dan pastikan kegagalan jaringan saat *offline* tetap aman karena sesi lokal disimpan di SQLite `drift`).
  9. `apps/mobile/application_anak/lib/features/profile/pages/edit_profile_page.dart`: Baris 60, ganti `SupabaseConfig.client.from('ses_variables').select('id, name, type')` menjadi `GET /api/mobile/ses-variables`.
  10. Bersihkan referensi/komentar sisa dan folder tidak terpakai: periksa `lib/features/assessment/providers/assessment_levels_provider.dart`, `lib/core/database/tables/local_categories.dart`, serta hapus folder duplikat `apps/mobile/application_anak/supabase/` agar tidak membingungkan pengembang di masa depan.

Invarian aplikasi `application_anak` yang wajib dicek sampai akar dan dilarang rusak:
1. Perlindungan sesi lokal belum tersinkron (FIX B di `sync_service.dart` baris 404) mewajibkan `syncPastSessions()` melewati sesi lokal yang memiliki `syncStatus != 'synced'` agar tidak ditimpa oleh data server.
2. Penanda keluar paksa anti-kecurangan (FIX #6 di `sync_service.dart` baris 215 sampai 227) mewajibkan nilai sentinel `time_spent_sec = -1` tetap diterima utuh oleh kolom `INTEGER` di endpoint `/api/mobile/anak/sessions-sync` tanpa diubah menjadi `0` atau `null`.
3. Status ujian ulang atau void (FIX #8 di `sync_service.dart` baris 411) mewajibkan endpoint `/api/mobile/anak/sessions-history` mengikutsertakan baris dengan `is_void = true` agar HP siswa dapat mengubah status sesi lokal menjadi `'void'` dan membuka kesempatan ujian ulang yang disetujui sekolah.
4. Urutan penilaian naik level (FIX #2 di `sync_service.dart` baris 285 sampai 343) mewajibkan server `/api/mobile/anak/sessions-sync` menyimpan seluruh `student_answers` terlebih dahulu sebelum memanggil `advance_student_level`, karena fungsi PL/pgSQL `advance_student_level` menghitung skor langsung dari tabel `student_answers`.
5. Mode ujian offline LAN (`lib/core/offline/offline_api_client.dart` & `lib/features/offline_ujian/**`) wajib dites ulang setelah penghapusan `supabase_flutter` di `main.dart` untuk memastikan alur scan QR WiFi lokal ke HP Guru dan tampilan pilihan gambar (`offline_image_choice_widget.dart`) tetap berjalan tanpa koneksi internet.

### 4.2 Subbagian B: Aplikasi Guru (`apps/mobile/application_guru`)

Estimasi pengerjaan subbagian ini adalah 2 sampai 3 hari (tingkat usaha sedang sampai tinggi). Daftar lengkap berkas yang diubah:
  1. `apps/mobile/application_guru/pubspec.yaml`: Hapus `supabase_flutter`, pastikan paket HTTP (`http` / `dio`) tersedia, lalu jalankan `dart run build_runner build --delete-conflicting-outputs` karena proyek ini memakai `riverpod_annotation` (`intervensi_provider.g.dart`) dan `drift` (`app_database.g.dart`).
  2. `apps/mobile/application_guru/.env`: Ganti `SUPABASE_URL` dan `SUPABASE_ANON_KEY` menjadi `API_BASE_URL=https://domain-anda.id`.
  3. `apps/mobile/application_guru/lib/core/supabase/supabase_client.dart` & `lib/main.dart`:
     * Hapus `SupabaseConfig.initialize()`, `Supabase.instance.client.auth.currentSession`, `setSession(...)`, dan `signOut()`.
     * Ganti dengan penyimpanan `access_token`, `refresh_token`, `expires_at`, serta profil `teacher` di `FlutterSecureStorage`. Tambahkan interceptor otomatis pada `ApiClient`: jika `expires_at` sudah dekat atau server mengembalikan `401`, panggil `POST /api/mobile/guru/refresh` untuk memperbarui token; jika gagal baru arahkan ke halaman login (namun **jangan pernah menghapus sesi login lokal saat HP guru hanya kehilangan sinyal internet**, sebab guru membutuhkan aplikasi tetap terbuka di kelas untuk menjalankan server ujian WiFi lokal!).
  4. `apps/mobile/application_guru/lib/features/auth/auth_provider.dart`: Ganti `functions.invoke('authenticate-teacher', ...)` dan pemulihan sesi `Supabase.instance.client.auth` ke `ApiClient` baru.
  5. `apps/mobile/application_guru/lib/features/dashboard/dashboard_provider.dart`: Baris 25, ganti `client.functions.invoke('get-guru-data')` menjadi `POST /api/mobile/guru/data` dengan `{'type': 'dashboard'}`.
  6. `apps/mobile/application_guru/lib/features/kelas/kelas_provider.dart`: Baris 28 dan 157, ganti `client.functions.invoke('get-guru-data', body: {'type': 'kelas'})` ke `POST /api/mobile/guru/data`.
  7. `apps/mobile/application_guru/lib/features/siswa/siswa_provider.dart`: Baris 24, ganti `client.functions.invoke('get-guru-data', body: {'type': 'siswa'})` ke `POST /api/mobile/guru/data`.
  8. `apps/mobile/application_guru/lib/features/siswa/siswa_riwayat_page.dart`: Baris 27 sampai 33, ganti kueri langsung `assessment_sessions` ke `POST /api/mobile/guru/data` dengan `{'type': 'siswa-riwayat', 'studentId': widget.siswa.id}`.
  9. `apps/mobile/application_guru/lib/features/asesmen/asesmen_provider.dart`: Baris 49 dan 208, ganti `client.functions.invoke('get-guru-data', body: {'type': 'download-offline', ...})` ke `POST /api/mobile/guru/data`. Pastikan format kembalian JSON (`packages`, `questions`, `students`, `schoolId`, `phase`, `accessId`, `phaseRequestId`, `validUntil`) dipertahankan **100% identik** agar logika penyimpanan ke `paketOfflineTable`, `soalOfflineTable`, dan pengunduh media `OfflineMediaDownloader` di baris 264 sampai 385 langsung bekerja tanpa mengubah skema SQLite lokal.
  10. `apps/mobile/application_guru/lib/features/sesi/sesi_stats_provider.dart`: Baris 165 sampai 195, ganti fallback kueri `assessment_access` dan `question_levels` ke `POST /api/mobile/guru/data` (`{'type': 'sesi-stats'}`).
  11. `apps/mobile/application_guru/lib/features/intervensi/intervensi_provider.dart`:
      * Baris 27: Ganti `get-guru-data` (`{'type': 'intervensi'}`) ke `POST /api/mobile/guru/data`.
      * Baris 130 sampai 190: Ganti 4 kueri beruntun (`schools`, `interventions`, `intervention_tags`, `intervention_tag_links`) dengan satu panggilan `POST /api/mobile/guru/intervensi`.
  12. `apps/mobile/application_guru/lib/features/sesi/services/offline_sync_service.dart`: Baris 46 sampai 116, ganti loop upsert `assessment_sessions` + `student_answers` per sesi ke `POST /api/mobile/guru/sync-offline`. Pertahankan pemanggilan `db.markSessionAsSynced(session.id)` hanya setelah server mengembalikan HTTP `200` untuk sesi tersebut, sehingga jika koneksi putus di tengah jalan, sisa sesi yang belum terkirim tetap aman berstatus belum tersinkron di SQLite guru.
  13. Periksa `apps/mobile/application_guru/lib/core/server/routes/api_routes.dart` dan berkas tabel `lib/core/database/**`: `api_routes.dart` tidak memanggil Supabase SDK, namun fungsi `_rewriteUrl` dan `_rewriteOptionsUrls` (baris 49 sampai 82) mencocokkan string URL media asli dari server dengan nama berkas lokal di `localMediaFilenames`. Pastikan URL media yang dikembalikan endpoint `/api/mobile/guru/data` konsisten penuh (dimulai dengan `https://domain-anda.id/storage/...`) agar pencocokan string ke `/api/media/<filename>` pada jaringan WiFi lokal tetap cocok 1:1.

### 4.3 Pemeriksaan Wajib Mobile dan Strategi Transisi Rilis APK di Lapangan
* Jalankan `flutter analyze` dan `flutter test` pada kedua folder (`apps/mobile/application_anak` dan `apps/mobile/application_guru`). Keduanya wajib tanpa error.
* Jalankan `grep -rn "supabase" apps/mobile/application_anak/lib/ apps/mobile/application_guru/lib/ apps/mobile/application_anak/pubspec.yaml apps/mobile/application_guru/pubspec.yaml` untuk memastikan tidak ada impor paket lama yang tertinggal.
Risiko transisi perangkat lama di lapangan: APK versi lama yang sudah terpasang di HP siswa dan guru menembak langsung ke `bhrqorbjdmlewwmlajfg.supabase.co`. Jika proyek Supabase langsung dimatikan sebelum pengguna memperbarui aplikasi, APK lama akan gagal terhubung dan bahkan tidak bisa mengecek popup pembaruan (`UpdateService` di `application_anak` masih membaca tabel `app_releases` di Supabase lama).

Urutan rilis aman untuk aplikasi mobile:
  1. Siapkan VPS dan data tiruan (*staging*), uji penuh APK baru (`application_anak` dan `application_guru` dengan `versionCode` dinaikkan) terhadap VPS.
  2. Lakukan *cutover* database ke VPS, lalu unggah APK versi baru ke VPS (`/storage/releases/...`).
  3. Di tabel `app_releases` pada **Supabase lama**, masukkan satu baris rilis baru dengan `version_code` yang lebih tinggi, `is_mandatory = true`, dan `download_url` mengarah ke URL APK baru di VPS (`https://domain-anda.id/storage/releases/...`). Biarkan proyek Supabase lama tetap menyala dalam mode baca saja pada `app_releases` selama 2 sampai 4 minggu masa transisi agar setiap siswa yang membuka APK lama langsung dipaksa mengunduh APK versi VPS.
  4. Wajib informasikan kepada seluruh guru agar **menyinkronkan seluruh hasil ujian offline (`OfflineSyncService`) yang masih tertahan di HP mereka sebelum menginstal pembaruan**, atau pastikan migrasi versi aplikasi (`versionCode` naik dengan `applicationId` dan *signing keystore* Android yang sama persis!) hanya menimpa APK tanpa menghapus database SQLite `drift` lokal di HP guru dan siswa. **Peringatan keras:** Menggunakan *keystore* penandatangan APK yang berbeda akan memaksa Android mencopot (*uninstall*) aplikasi lama dan menghapus seluruh jawaban ujian yang belum tersinkron di SQLite lokal!

## 5. Bagian IV: Persiapan dan Konfigurasi Hosting VPS (4 Core CPU, 4 GB RAM, 100 GB Storage)

Pada spesifikasi VPS 4 Core CPU dan 4 GB RAM, pengelolaan batas memori dan *connection pooling* menentukan hidup-matinya server ketika ratusan siswa melakukan sinkronisasi di jam yang sama.

### 5.1 Anggaran Memori pada RAM 4 GB + Swap

| Komponen | Alokasi RAM Target | Catatan Pengendalian |
| :--- | :--- | :--- |
| Kernel Ubuntu 24.04 LTS + systemd + SSH | ~350 MB | Matikan layanan bawaan yang tidak dipakai (seperti `snapd` berlebih atau `apache2`) |
| **PostgreSQL 16** | ~1.200 MB (`shared_buffers = 1GB` + koneksi aktif) | Dibatasi maks 100 koneksi total, dengan transaksi disalurkan lewat PgBouncer |
| **PgBouncer** | ~50 MB | Menampung hingga 1.000 koneksi klien dan mengantrekannya ke 25 koneksi PostgreSQL |
| **Next.js (`apps/web`) via PM2** | ~750 MB s.d. 1.000 MB | Jalankan 1 atau 2 proses dengan batas `NODE_OPTIONS="--max-old-space-size=768"` dan `max_memory_restart: "850M"` |
| **Nginx** | ~80 MB | Melayani TLS, *reverse proxy*, serta berkas statis `/storage/` dan `/_next/static/` langsung dari disk |
| **Sisa Ruang Page Cache OS & Lonjakan** | ~1.300 MB s.d. 1.500 MB | Dipakai Linux untuk *disk cache* PostgreSQL dan meredam lonjakan ekspor Excel |
| **Swap File di SSD Utama** | **4 GB** (`/swapfile`, `vm.swappiness=10`) | Jaring pengaman agar lonjakan sesaat tidak langsung memicu *Linux OOM Killer* mematikan PostgreSQL |

### 5.2 Pengamanan Dasar Server (Hardening)
1. Gunakan Ubuntu 24.04 LTS 64-bit, buat pengguna non-root (misalnya `deploy`), wajibkan autentikasi SSH Key, dan matikan `PasswordAuthentication` serta `PermitRootLogin` di `/etc/ssh/sshd_config`.
2. Aktifkan `ufw` dan **hanya buka port 22 (SSH), 80 (HTTP), dan 443 (HTTPS)**. Port PostgreSQL (`5432`), PgBouncer (`6432`), dan Node.js (`3000`) wajib diikat ke antarmuka lokal `127.0.0.1` saja sehingga mustahil ditembak dari internet publik.
3. Pasang `fail2ban` untuk melindungi SSH dan membatasi percobaan *brute-force* berlebih di Nginx.
4. Aktifkan `unattended-upgrades` khusus pembaruan keamanan sistem operasi.

### 5.3 Tuning `postgresql.conf` dan `pgbouncer.ini`

Simpan konfigurasi inti pada `/etc/postgresql/16/main/postgresql.conf` untuk 4 Core CPU / 4 GB RAM SSD:

```ini
listen_addresses = '127.0.0.1'
port = 5432
max_connections = 100
shared_buffers = 1GB
effective_cache_size = 2560MB
maintenance_work_mem = 256MB
work_mem = 8MB
wal_buffers = 16MB
min_wal_size = 1GB
max_wal_size = 4GB
checkpoint_completion_target = 0.9
random_page_cost = 1.1
effective_io_concurrency = 200
max_worker_processes = 4
max_parallel_workers_per_gather = 2
max_parallel_workers = 4
timezone = 'Asia/Jakarta'
log_min_duration_statement = 1000
```

Pasang **PgBouncer** (`/etc/pgbouncer/pgbouncer.ini`) di antara Next.js dan PostgreSQL (mengatasi kelemahan utama VPS konvensional yang sebelumnya dicatat di `docs/Analisis_Infrastruktur_Hosting_Pemantik.md` baris 51):

```ini
[databases]
pemantik = host=127.0.0.1 port=5432 dbname=pemantik

[pgbouncer]
listen_addr = 127.0.0.1
listen_port = 6432
auth_type = scram-sha-256
auth_file = /etc/pgbouncer/userlist.txt
pool_mode = transaction
max_client_conn = 1000
default_pool_size = 25
reserve_pool_size = 5
reserve_pool_timeout = 3
server_idle_timeout = 60
```

*Catatan kompatibilitas `pool_mode = transaction`:* Pada driver `pg` di Node.js, jangan memakai *named prepared statements* lintas transaksi, atau gunakan kueri berparameter biasa (`pool.query(sql, params)` tanpa properti `name:`) agar kompatibel penuh dengan mode transaksi PgBouncer.

### 5.4 Konfigurasi Nginx (Reverse Proxy, Upload 200 MB, dan Penyaji Media)

```nginx
server {
    listen 80;
    server_name domain-anda.id;
    return 301 https://$host$request_uri;
}

server {
    listen 443 ssl http2;
    server_name domain-anda.id;

    # Sertifikat SSL diisi otomatis oleh Certbot (Let's Encrypt)
    client_max_body_size 250M;

    # Penyajian langsung berkas media soal dan APK rilis tanpa membebani Node.js
    location /storage/ {
        alias /var/www/pemantik-storage/;
        autoindex off;
        expires 30d;
        add_header Cache-Control "public, max-age=2592000";
        add_header Accept-Ranges bytes;
        add_header X-Content-Type-Options nosniff;
    }

    # Aset statis hasil build Next.js
    location /_next/static/ {
        alias /var/www/pemantik/apps/web/.next/static/;
        expires 365d;
        add_header Cache-Control "public, max-age=31536000, immutable";
    }

    # Reverse proxy ke proses Next.js
    location / {
        proxy_pass http://127.0.0.1:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_read_timeout 180s;
        proxy_send_timeout 180s;
        proxy_request_buffering off;
    }
}
```

`proxy_request_buffering off;` dan `client_max_body_size 250M;` memastikan unggahan APK besar diteruskan langsung secara streaming, sedangkan `proxy_read_timeout 180s;` mencegah putus koneksi saat Super Admin atau Komunitas mengekspor ribuan baris Excel atau mengimpor berkas Dapodik.

### 5.5 Proses PM2, Crontab Pengganti Edge Functions, dan Backup ke Network Storage 100 GB

1. **PM2 (`ecosystem.config.cjs`):**
   Jalankan aplikasi pada port `3000` dengan `NODE_ENV=production` dan `NODE_OPTIONS="--max-old-space-size=768"`, aktifkan `pm2 startup` dan `pm2 save` agar otomatis menyala ulang jika VPS mengalami *reboot*, serta pasang `pm2-logrotate` agar berkas log tidak memenuhi disk 100 GB.
2. **Jadwal `crontab` Linux (`crontab -e` milik user `deploy`):**
   ```cron
   # Setiap 10 menit: pindahkan stage 'proses_asesmen' yang sudah lewat valid_until ke 'intervensi'
   */10 * * * * curl -fsS -X POST http://127.0.0.1:3000/api/internal/cron/auto-transition -H "Authorization: Bearer ${CRON_SECRET}" >> /var/log/pemantik/cron.log 2>&1

   # Setiap jam: nonaktifkan assessment_access yang kedaluwarsa & bersihkan dapodik_parse_cache
   0 * * * * curl -fsS -X POST http://127.0.0.1:3000/api/internal/cron/deactivate-expired-access -H "Authorization: Bearer ${CRON_SECRET}" >> /var/log/pemantik/cron.log 2>&1

   # Setiap malam pukul 02.00 WIB: backup database terkompresi + sinkronisasi storage ke Network Storage
   0 2 * * * /usr/local/bin/backup-pemantik.sh >> /var/log/pemantik/backup.log 2>&1
   ```
3. **Skrip Backup Harian (`/usr/local/bin/backup-pemantik.sh`):**
   * Karena paket VPS Anda memiliki **100 GB Main Storage** dan **100 GB Network Storage** terpisah, pasang (*mount*) Network Storage tersebut (misalnya di `/mnt/netbackup`).
   * Lakukan `pg_dump -Fc -h 127.0.0.1 -U pemantik_backup pemantik > /mnt/netbackup/db/pemantik_$(date +\%F_\%H\%M).dump`.
   * Lakukan `rsync -a /var/www/pemantik-storage/ /mnt/netbackup/storage/` (tanpa `--delete` otomatis pada backup harian, atau simpan snapshot terpisah agar jika tidak sengaja terhapus di aplikasi tidak langsung ikut hilang di cadangan).
   * Hapus dump database yang berusia lebih dari 14 hari (`find /mnt/netbackup/db -name "*.dump" -mtime +14 -delete`), dan jadwalkan salinan mingguan terenkripsi (`rclone`) ke satu penyimpanan di luar penyedia VPS yang sama sebagai cadangan bencana (*off-site backup*).
   * **Wajib diuji:** Lakukan percobaan `pg_restore` ke database kosong `pemantik_restore_test` minimal satu kali sebelum *go-live* untuk membuktikan berkas `.dump` benar-benar utuh dan bisa dipulihkan.

## 6. Bagian V: Daftar Periksa Wajib Pasca-Perubahan dan Urutan Cutover

Tidak ada tahap migrasi yang boleh dinyatakan selesai sebelum seluruh daftar periksa di bawah ini lulus saat diuji langsung.

### 6.1 Daftar Periksa Verifikasi Kode dan Alur Data sampai Akar

#### A. Pemeriksaan Statis dan Build
* [ ] `pnpm --filter web type-check` lulus (0 error).
* [ ] `pnpm --filter web lint` lulus.
* [ ] `pnpm --filter web build` berhasil tanpa ketergantungan variabel `SUPABASE_*`.
* [ ] `flutter analyze` pada `application_anak` dan `application_guru` lulus (0 error).
* [ ] `flutter build apk --release` berhasil untuk kedua aplikasi menggunakan *signing keystore* produksi yang sama dengan versi sebelumnya.

#### B. Pemeriksaan Keamanan dan Isolasi Data (Pengganti RLS)
* [ ] Kirim request tanpa cookie/token ke `/super-admin/dashboard`, `/api/report/superadmin-data`, `/api/upload-apk`, dan seluruh `/api/mobile/*` -> wajib ditolak (`401` atau redirect `/login`).
* [ ] Kirim cookie JWT yang dimodifikasi payload-nya (`user_role` diubah menjadi `super_admin` tanpa kunci rahasia) -> wajib ditolak oleh `roleMiddleware.ts`.
* [ ] Kirim header palsu `x-user-role: super_admin` dari `curl` luar ke `/api/upload-apk` -> wajib ditolak (`403` / `401`) karena middleware membersihkan header masuk.
* [ ] Masuk sebagai Komunitas A, coba panggil Server Action / API laporan dengan `community_id` milik Komunitas B -> wajib ditolak atau hanya mengembalikan data Komunitas A.
* [ ] Masuk sebagai Sekolah A / Guru A (baik di Web maupun di Mobile Guru), coba minta data siswa/sesi milik Sekolah B -> wajib ditolak (`403`).
* [ ] Masuk sebagai Siswa A di Mobile Anak, coba kirim `sessions-sync` dengan `student_id` milik Siswa B -> wajib ditolak (`403`).

#### C. Pemeriksaan Alur Fungsional Ujung ke Ujung (End-to-End)
* [ ] Peran Super Admin: Login -> Dashboard statistik (`get_superadmin_dashboard_stats`) tampil angka valid -> Buat Komunitas, Sekolah, Guru, Admin Soal, Peneliti -> Buat Sekolah Sandbox & hapus Sekolah Sandbox -> Atur variabel SES (pastikan trigger `trg_recalculate_student_ses` menghitung ulang skor siswa) -> Unggah rilis APK 100+ MB -> Ekspor Excel matriks 0/1 (`/api/export/detailed-results`) & CSV (`ExportDataModal`) -> Lihat Log Sistem.
* [ ] Peran Admin Soal: Login -> Buat kategori & level -> Buat butir soal lengkap dengan gambar, audio, video, dan opsi gambar -> Ekspor soal.
* [ ] Peran Komunitas dan Sekolah: Login -> Impor Dapodik Excel -> Ajukan fase asesmen -> Setujui akses -> Pantau `StageTimeline` -> Ajukan & setujui ujian ulang (`retake-requests`, pastikan sesi lama berubah `is_void = true`) -> Isi form intervensi dari Sekolah, semua Guru aktif, dan Komunitas -> pastikan `current_stage` otomatis berubah dari `intervensi` menjadi `selesai` -> Lihat Knowledge Graph & analisis AI Gemini -> Lihat Laporan & Capaian Perkembangan (`get_capaian_perkembangan_data`).
* [ ] Peran Peneliti: Login -> Cek kelima halaman analitik (`dashboard`, `analisis` komparatif, `ses`, `soal`, `wilayah`) dan pastikan tidak ada error konversi angka `string` vs `number` pada grafik.
* [ ] Aplikasi Siswa (`application_anak`): Login username + PIN -> Cek popup `UpdateService` -> Edit profil & variabel SES -> Unduh soal (`questions-sync`) -> Matikan internet HP -> Kerjakan soal sampai naik level / selesai (uji juga skenario keluar paksa `time_spent_sec = -1`) -> Nyalakan internet -> Sinkronisasi naik (`sessions-sync`) -> Cek nilai muncul di `v_assessment_report` Web Sekolah/Guru.
* [ ] Aplikasi Guru (`application_guru`) dan Ujian Offline LAN: Login guru -> Buka Dashboard, Kelas, Siswa, Riwayat Siswa -> Unduh paket asesmen offline beserta aset gambar/audio/video -> Matikan internet HP Guru, nyalakan Hotspot/WiFi lokal -> Buka sesi ujian QR -> Hubungkan HP Siswa (`application_anak`) ke WiFi Guru tanpa internet -> Login offline PIN `123456` -> Kerjakan soal bergambar (pastikan rewrite URL `/api/media/<filename>` tampil) -> Kumpulkan jawaban ke HP Guru -> Nyalakan kembali internet HP Guru -> Jalankan `OfflineSyncService.syncAllToCloud()` -> Pastikan seluruh sesi dan jawaban masuk ke PostgreSQL VPS dan muncul di dashboard web -> Uji kirim form intervensi dari HP Guru.

#### D. Pemeriksaan Beban dan Ketahanan VPS
* [ ] Uji beban menggunakan `k6` atau `autocannon` dengan 200 sampai 300 request serentak ke endpoint `/api/mobile/anak/questions-sync` dan `/api/mobile/anak/sessions-sync`. Pastikan PgBouncer menahan antrean tanpa error `too many clients already` di PostgreSQL dan penggunaan RAM total di VPS tetap di bawah 3,5 GB tanpa memicu *OOM Killer*.
* [ ] Jalankan manual kedua rute cron (`auto-transition` dan `deactivate-expired-access`), periksa perubahan status di database dan tabel `notifications`.

### 6.2 Urutan Eksekusi Cutover Produksi (Zero Data Loss)

1. Rentang H-7 s.d. H-1 digunakan untuk menyiapkan VPS, PostgreSQL 16, PgBouncer, Nginx + SSL, menjalankan uji coba migrasi penuh (*dry run*) menggunakan salinan data Supabase terbaru, serta menguji kedua APK versi baru terhadap lingkungan staging VPS.
2. Pada Jam H (pilih di luar jam ujian sekolah, misalnya Sabtu malam pukul 21.00 WIB):
   * Aktifkan **Maintenance Mode** dari akun Super Admin di sistem lama (`system_settings.maintenance_mode = true`) dan pastikan tidak ada sesi ujian sekolah yang sedang berlangsung aktif.
   * Ambil `pg_dump` final dari Supabase (`public` + `auth.users`) dan jalankan `rsync`/unduh delta berkas terbaru dari bucket `question_media` serta `releases`.
   * Impor dump ke PostgreSQL 16 di VPS, jalankan skrip transformasi `public.users` (salin `email` + `password_hash`, lepas FK `auth.users`), matikan RLS yang tidak diperlukan, dan jalankan SQL penulisan ulang URL storage ke domain VPS.
   * Verifikasi kecocokan jumlah baris seluruh tabel dan uji `v_assessment_report`.
   * Nyalakan aplikasi Next.js di PM2 VPS, arahkan DNS domain utama ke IP VPS (turunkan TTL DNS menjadi 60 sampai 300 detik sejak H-2).
   * Lakukan *smoke test* login semua role, unduh media soal, serta tes sinkronisasi dari APK baru.
   * Matikan `maintenance_mode` di VPS (`false`) sehingga sistem baru resmi beroperasi.
   * Unggah APK baru ke VPS, lalu perbarui tabel `app_releases` di Supabase lama dengan `is_mandatory = true` yang mengarah ke URL unduhan APK baru di VPS untuk memandu perangkat lama memperbarui aplikasi.
3. Rentang H+1 s.d. H+14 dipakai untuk memantau log PM2, log PostgreSQL (`log_min_duration_statement`), log Nginx, dan eksekusi backup harian pukul 02.00 WIB. Jangan menghapus proyek Supabase lama sebelum minimal 2 sampai 4 minggu sistem di VPS berjalan stabil dan seluruh perangkat di lapangan telah berpindah ke APK versi baru.
