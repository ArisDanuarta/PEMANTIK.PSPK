# Blueprint Pengembangan Aplikasi Mobile Guru — Pemantik

Dokumen ini menggabungkan dua sumber analisis:
1. **Analisis Role Guru (Web)** — hasil reverse-engineering direktori `apps/web/src/app/guru`.
2. **Spesifikasi Alur Sistem Asesmen Offline** — mekanisme Guru sebagai *Local Host Server* untuk ujian tanpa internet.

Tujuannya: menjadi **satu acuan tunggal** bagi tim pengembang (atau Antigravity agent) saat membangun aplikasi mobile Guru di monorepo Pemantik.

---

## 1. Ruang Lingkup Aplikasi

Aplikasi mobile Guru punya dua kelompok fungsi besar yang harus hidup berdampingan:

| Kelompok | Sumber | Sifat Koneksi |
|---|---|---|
| **Fungsi Manajemen** (Dashboard, Kelas, Siswa, Riwayat, Intervensi) | Translasi dari Web Guru | Online (fetch ke Supabase) |
| **Fungsi Host Ujian Offline** (Persiapan → Setup Hotspot → Server Lokal → Sinkronisasi) | Spesifikasi ujian offline | Offline lokal (LAN Hotspot) → Online saat sync |

Kedua kelompok ini **tidak terpisah sebagai aplikasi berbeda** — keduanya adalah satu aplikasi Guru, karena guru butuh berpindah mulus dari "melihat dashboard kelas" ke "menjadi host server ujian" tanpa logout/ganti aplikasi.

---

## 2. Struktur Navigasi (Revisi)

Rekomendasi awal (dari analisis web) adalah 4 tab: Beranda, Kelas, Siswa, Intervensi. Dengan masuknya fitur ujian offline, struktur direvisi menjadi **5 tab**, karena "Sesi Ujian" adalah alur kerja berbeda (multi-step, full-screen, punya state mesin server) yang tidak pas ditumpangkan ke tab lain:

1. **Beranda** — Dashboard KPI & ringkasan (Web: Dashboard)
2. **Kelas** — Daftar kelas & ekspor laporan (Web: Manajemen Kelas)
3. **Sesi Ujian** *(baru)* — Entry point host ujian offline (Fase 1–5)
4. **Siswa** — Buku induk + tab Riwayat (Web: Manajemen Anak & Riwayat Fase)
5. **Intervensi** — Log pembinaan kualitatif (Web: Intervensi)

> Catatan desain: tab "Sesi Ujian" sebaiknya diberi badge/indicator warna berbeda saat server lokal sedang aktif (mis. titik hijau berdenyut), supaya guru sadar hotspot & server masih menyala meski sedang membuka tab lain.

---

## 3. Modul Manajemen (Translasi dari Web)

### 3.1 Beranda (Dashboard)
- **Data:** KPI (Total Kelas, Total Anak, Ujian Selesai, Rata-rata Skor Literasi/Numerasi), demografi (gender, usia, SES), timeline tahapan sekolah, tabel aktivitas ujian terbaru.
- **Sumber data:** `class_teachers` → `students` → `v_assessment_report`; status tahapan via `getStagesForSchool`.
- **UI Mobile:** KPI sebagai card scroll horizontal; grafik demografi di Accordion/Tab terpisah; timeline vertikal di sisi kiri.
- **Aksi:** read-only, tidak ada mutasi.

### 3.2 Kelas
- **Data:** Nama Kelas, Tingkat, Tahun Ajaran, Jumlah Anak.
- **Aksi:** Unduh laporan Excel per kelas (`/api/export/detailed-results?class_id=`).
- **UI Mobile:** Card List, tombol elipsis → Action Sheet ("Unduh Laporan"). Perlu penanganan unduhan file di HP (simpan ke storage lokal / share sheet), bukan trigger browser seperti di web.

### 3.3 Siswa (Tab: Fase Aktif | Riwayat)
- **Fase Aktif:** progres ujian Literasi/Numerasi (status, jumlah percobaan, level terakhir, skor maksimal) untuk fase yang sedang berjalan (`school_assessment_stages` + `assessment_sessions`).
- **Riwayat:** progres di fase-fase sebelumnya (query sama, tapi *exclude* `activePhase`).
- **UI Mobile:** 1 halaman, 2 Tab (Segmented Control) menggantikan 2 route terpisah di web. Search bar (Nama/NISN/Username) menonjol di atas. Progres ditampilkan sebagai mini progress bar / badge status, bukan tabel penuh.
- **Filter:** Kelas, Gender (Fase Aktif); Kelas, Nama Fase (Riwayat).

### 3.4 Intervensi
- **Locked state:** halaman terkunci jika sekolah belum melewati Tahap 3 (Proses Asesmen) — status dicek dari `stages`.
- **Data:** daftar tahap intervensi aktif, riwayat laporan (Fase, Diagnosa Awal, Upaya Pembinaan, Tag, Tanggal), detail via halaman push (bukan modal, karena teks panjang).
- **Aksi:** Catat Intervensi baru (FAB → form `InterventionForm`), via `getInterventionsForSchool` untuk baca data.
- **UI Mobile:** Empty state gembok besar untuk locked; Card List untuk riwayat; push route (bukan modal) untuk detail.

### 3.5 Offline Support Modul Manajemen
Karena guru sering di lokasi sinyal lemah, KPI/Daftar Anak/Nilai terakhir perlu di-cache (React Query / SQLite lokal). Form Intervensi memakai mekanisme queue: simpan lokal saat offline, auto-sync saat online.

---

## 4. Modul Sesi Ujian Offline (Fitur Baru)

Ini adalah modul paling kompleks — guru berperan sebagai **Host Server**, siswa sebagai **Client**, dalam jaringan Ad-Hoc via Mobile Hotspot, tanpa internet, dengan sinkronisasi ke Supabase di awal dan akhir sesi.

### 4.1 Arsitektur Teknis
| Komponen | Teknologi |
|---|---|
| Aplikasi | Flutter (Android/iOS) |
| Server lokal di HP Guru | Package `shelf` (Local HTTP REST API) |
| Client di HP Siswa | HTTP client standar (GET soal, POST jawaban) |
| Database cloud | Supabase |
| Database lokal (Guru & Siswa) | SQLite / Hive |
| Jaringan | Mobile Hotspot (bukan Wi-Fi Direct/Nearby) |

**Kebutuhan device Guru:** memori memadai — HP Guru menampung sementara seluruh data soal + jawaban 40 siswa.

### 4.2 Alur 5 Fase

**Fase 1 — Persiapan Guru (Online)**
1. Login ke aplikasi.
2. Pilih kelas, mata pelajaran, paket asesmen.
3. Pull sync dari Supabase: data soal + kunci jawaban, daftar siswa (ID, Username, PIN unik).
4. Simpan terenkripsi ke SQLite/Hive lokal.
5. Tampilkan indikator "Data Siap, Asesmen Siap Dijalankan Offline".

**Fase 2 — Setup Infrastruktur Kelas (Offline)**
1. Guru menyalakan Mobile Hotspot (disarankan data seluler dimatikan agar tidak boros kuota).
2. 40 perangkat siswa connect ke SSID Hotspot Guru.
3. Guru tekan "Mulai Sesi Asesmen" → aplikasi menjalankan Local HTTP Server (mis. port 8080) dan menampilkan IP Address + QR Code besar di layar.

**Fase 3 — Pengerjaan Siswa (Jaringan Lokal)**
1. Siswa buka menu "Masuk Ruang Ujian".
2. Input IP atau scan QR → ping lokal untuk cek koneksi.
3. GET request untuk menarik soal + daftar username dari server Guru.
4. Validasi Username + PIN dilakukan **lokal di HP siswa** (dari data yang sudah ditarik) — mencegah bottleneck ke server Guru.
5. Siswa mengerjakan; setiap perubahan jawaban auto-save ke local storage HP siswa secara real-time.

**Fase 4 — Pengumpulan Data (Jaringan Lokal)**
1. Siswa tekan "Selesai & Kumpulkan" → POST payload (ID siswa, jawaban, timestamp) ke server Guru.
2. Server Guru: terima → validasi format → simpan persisten ke SQLite/Hive → balas 200 OK.
3. Siswa: tampilkan "Ujian Selesai", hapus data ujian dari layar.
4. Dashboard Guru memantau live progress (mis. "38/40 Siswa Telah Mengumpulkan").

**Fase 5 — Sinkronisasi Cloud (Online)**
1. Guru tekan "Akhiri Sesi Asesmen" → server lokal & hotspot dimatikan.
2. Guru kembali ke area bersinyal, aktifkan internet.
3. Buka "Riwayat Asesmen" → tekan "Sinkronisasi ke Supabase" → push batch data.
4. Jika berhasil, baris data lokal ditandai `is_synced = true` (atau dihapus sesuai kebijakan retensi memori).

### 4.3 UI Screens yang Perlu Dibangun
- Pemilihan Jadwal & Paket Asesmen (Fase 1)
- Layar "Data Siap Offline" (indikator sukses pull sync)
- Layar Host: tombol "Mulai Sesi Asesmen", tampilan IP + QR besar
- Dashboard Live Monitoring ("x/40 siswa mengumpulkan")
- Tombol "Akhiri Sesi Asesmen"
- Riwayat Asesmen + tombol "Sinkronisasi ke Supabase" + status sync per baris

### 4.4 Protokol Penanganan Kendala (Wajib Diimplementasikan)

| Skenario | Dampak | Solusi |
|---|---|---|
| Baterai/HP siswa force close | Proses terhenti | Reload state jawaban terakhir dari local storage saat login ulang (device sama/beda) |
| Wi-Fi terputus saat submit | Request timeout, jawaban belum masuk | Jangan hapus halaman hasil; tampilkan peringatan retry |
| Submit ganda (spam klik) | Duplikasi data di Guru | `student_id` sebagai Primary Key + UPSERT — data baru menimpa, bukan menambah baris |
| Guru keluar aplikasi tidak sengaja | Server lokal mati sementara | Buka ulang app → masuk sesi yang sama → "Mulai Ulang Server"; siswa lanjut tanpa mengulang |

### 4.5 Poin Penting untuk Cross-Check dengan Arsitektur Sebelumnya

Perlu diperhatikan: rancangan offline-first yang pernah dibahas sebelumnya untuk Pemantik menggunakan **Google Nearby Connections API (topologi P2P_STAR)** untuk sinkronisasi peer-to-peer, dengan dua jalur (Jalur A: relay via guru, Jalur B: langsung ke Supabase). Dokumen ujian offline yang dilampirkan di sini justru memakai pendekatan **Mobile Hotspot + Local HTTP Server (package `shelf`)** — pendekatan client-server klasik, bukan Nearby Connections.

Kedua pendekatan **valid secara teknis**, tapi tidak identik dan punya trade-off berbeda:
- **Hotspot + shelf (dokumen ini):** lebih sederhana diimplementasikan, memakai HTTP standar yang sudah familiar, tapi bergantung pada kapasitas hotspot bawaan Android/iOS (umumnya cukup untuk puluhan device) dan menjadikan HP Guru sebagai single point of failure penuh.
- **Nearby Connections (rancangan sebelumnya):** lebih tangguh untuk skenario tanpa hotspot sama sekali dan mendukung topologi mesh, tapi lebih kompleks diimplementasikan dan API-nya lebih terbatas dukungan platform (Android lebih matang dibanding iOS).

**Rekomendasi:** sebelum masuk fase implementasi, perlu keputusan eksplisit — apakah dokumen ujian offline ini **menggantikan** desain Nearby Connections, atau keduanya akan **hidup berdampingan** sebagai dua metode koneksi yang bisa dipilih guru (fallback satu ke lainnya). Ini sebaiknya menjadi salah satu item keputusan (mirip D0–D16 sebelumnya) yang disahkan oleh Mbak Angela sebelum development dimulai, supaya tidak ada dua implementasi paralel yang bentrok.

---

## 5. Ringkasan Keputusan Arsitektur yang Perlu Disahkan

1. Hotspot+HTTP vs Nearby Connections — dipilih salah satu atau keduanya (lihat 4.5).
2. Kebijakan retensi data lokal Guru pasca-sync: ditandai `is_synced` atau dihapus langsung?
3. Batas kapasitas realistis hotspot Android/iOS untuk 40 device simultan — perlu uji lapangan.
4. Mekanisme enkripsi data soal & kredensial siswa di local storage Guru (Fase 1, poin "Enkripsi & Penyimpanan Lokal") — algoritma dan library yang dipakai belum ditentukan.
5. Port server lokal: statis (8080) atau dinamis dengan fallback jika port terpakai.

---

## 6. Tumpukan Teknologi (Ringkasan)

- **Framework:** Flutter (Android/iOS)
- **State management:** Riverpod (konsisten dengan modul lain di app Guru/Siswa)
- **Local DB:** SQLite / Hive (via Drift ORM, konsisten dengan arsitektur mobile Pemantik yang sudah ada)
- **Local server (khusus Guru saat hosting):** `shelf`
- **Cloud DB:** Supabase
- **Caching modul manajemen:** React Query pattern / cache lokal setara di Flutter
- **Export:** endpoint existing `/api/export/detailed-results` (unduhan ditangani sebagai file save/share di mobile, bukan browser download)
