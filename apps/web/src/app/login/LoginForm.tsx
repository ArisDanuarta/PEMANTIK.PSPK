"use client";

import React, { useState, useTransition, useEffect } from "react";
import Image from "next/image";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { loginAction } from "../actions/auth";
import PemantikLogoProgress from "../../components/shared/Unitprogressbar";

interface LoginFormProps {
  initialMaintenance?: { active: boolean; message: string } | null;
  initialApkUrl?: string | null;
}

export default function LoginForm({
  initialMaintenance = null,
  initialApkUrl = null,
}: LoginFormProps) {
  const [username, setUsername] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [isPending, startTransition] = useTransition();
  const [isNavigatingSiswa, setIsNavigatingSiswa] = useState(false);
  const [prefersReducedMotion, setPrefersReducedMotion] = useState(false);
  const router = useRouter();

  // Deteksi preferensi reduced motion dari OS pengguna
  useEffect(() => {
    if (typeof window !== "undefined") {
      const mediaQuery = window.matchMedia("(prefers-reduced-motion: reduce)");
      setPrefersReducedMotion(mediaQuery.matches);
      const handleChange = (e: MediaQueryListEvent) => {
        setPrefersReducedMotion(e.matches);
      };
      mediaQuery.addEventListener("change", handleChange);
      return () => mediaQuery.removeEventListener("change", handleChange);
    }
  }, []);

  const handleLogin = (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault();
    setError("");

    if (!username.trim() || !password) {
      setError("Username dan kata sandi wajib diisi.");
      return;
    }

    const formData = new FormData(e.currentTarget);
    startTransition(async () => {
      const result = await loginAction(formData);
      if (result?.error) {
        setError(result.error);
      }
    });
  };

  const handleSiswaLoginClick = (e: React.MouseEvent<HTMLAnchorElement>) => {
    e.preventDefault();
    setIsNavigatingSiswa(true);

    // Jika pengguna mengaktifkan reduced motion, navigasikan lebih cepat tanpa delay animasi rotasi
    const delay = prefersReducedMotion ? 400 : 2000;
    setTimeout(() => {
      startTransition(() => {
        router.push("/siswa/login");
      });
    }, delay);
  };

  const partnerLogos = [
    {
      src: "/images/Klien & Partner Pemantik/Logo-Inspirasi.png",
      alt: "Yayasan Inspirasi Pemimpin Pendidikan Indonesia",
      name: "Inspirasi",
    },
    {
      src: "/images/Klien & Partner Pemantik/Logo-Sekolahmu.png",
      alt: "Sekolah.mu",
      name: "Sekolah.mu",
    },
    {
      src: "/images/Klien & Partner Pemantik/YSS.png",
      alt: "Yayasan Semesta Surya",
      name: "YSS",
    },
    {
      src: "/images/Klien & Partner Pemantik/logoYGB.png",
      alt: "Yayasan Guru Belajar",
      name: "YGB",
    },
  ];

  const rolesList = [
    "Super Admin",
    "Admin Soal",
    "Mitra Komunitas",
    "Sekolah",
    "Guru",
    "Peneliti",
  ];

  return (
    <div className="min-h-[100dvh] w-full grid grid-cols-1 lg:grid-cols-12 bg-slate-50 text-slate-800">
      {/* ── PANEL KIRI: Brand Authority & Informasi Institusi (col-span-7) ── */}
      <section
        className="relative col-span-12 lg:col-span-7 bg-gradient-to-br from-[#102E50] via-[#0E2845] to-[#0A1D33] text-white p-6 sm:p-10 lg:p-14 flex flex-col justify-between gap-10 overflow-hidden"
        aria-label="Informasi Platform Pemantik"
      >
        {/* Dekorasi Vektor Nyala Api Halus (Non-distraktif) */}
        <div
          className="absolute -right-16 -top-16 w-80 h-80 opacity-5 pointer-events-none select-none"
          aria-hidden="true"
        >
          <Image
            src="/images/pemantik_flame.svg"
            alt=""
            width={320}
            height={320}
            className="w-full h-full object-contain"
          />
        </div>

        {/* 1. Header: Logo Pemantik Resmi */}
        <header className="relative z-10 flex flex-wrap items-center justify-between gap-4">
          <div className="flex items-center gap-3">
            <Image
              src="/images/LOGO_PEMANTIK_PUTIH_KUNING.png"
              alt="Logo Pemantik - Platform Asesmen Literasi & Numerasi PSPK"
              width={210}
              height={64}
              priority
              className="h-10 sm:h-12 w-auto object-contain"
            />
          </div>
          <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-medium bg-white/10 text-slate-200 border border-white/15 backdrop-blur-sm">
            <span
              className="w-1.5 h-1.5 rounded-full bg-[#F2AF3E] animate-pulse"
              aria-hidden="true"
            />
            Portal Manajemen &amp; Asesmen
          </span>
        </header>

        {/* 2. Hero Content: Headline & Nilai Tambah Platform */}
        <div className="relative z-10 max-w-xl my-auto py-4">
          <div className="inline-block text-xs font-semibold uppercase tracking-widest text-[#F2AF3E] mb-3">
            Inisiatif Riset &amp; Advokasi Kebijakan PSPK
          </div>
          <h1 className="font-heading text-3xl sm:text-4xl lg:text-5xl font-bold tracking-tight text-white leading-[1.15] mb-4 pb-1">
            Mengukur Mandiri, Mengembangkan Potensi{" "}
            <span className="text-[#F2AF3E] italic">Literasi &amp; Numerasi</span>
          </h1>
          <p className="text-sm sm:text-base text-slate-200 leading-relaxed font-normal max-w-[54ch]">
            Sistem manajemen ujian berjenjang berbasis data yang mendampingi transformasi
            belajar dari tingkat komunitas, dinas, sekolah, hingga ruang kelas.
          </p>

          {/* Gerbang Khusus Portal Siswa & Mobile APK */}
          <div className="mt-8 pt-6 border-t border-white/15">
            <div className="rounded-xl bg-white/[0.08] border border-white/15 p-5 backdrop-blur-md">
              <div className="flex items-start justify-between gap-3 mb-3.5">
                <div>
                  <h2 className="text-sm font-semibold text-white flex items-center gap-2">
                    <svg
                      className="w-4 h-4 text-[#F2AF3E]"
                      viewBox="0 0 24 24"
                      fill="none"
                      stroke="currentColor"
                      strokeWidth="2"
                      strokeLinecap="round"
                      strokeLinejoin="round"
                      aria-hidden="true"
                    >
                      <path d="M4 19.5v-15A2.5 2.5 0 0 1 6.5 2H20v20H6.5a2.5 2.5 0 0 1-2.5-2.5Z" />
                      <path d="M6 6h10" />
                      <path d="M6 10h10" />
                    </svg>
                    Akses Khusus Siswa &amp; Peserta Didik
                  </h2>
                  <p className="text-xs text-slate-300 mt-0.5">
                    Ingin mengerjakan asesmen tes literasi dan numerasi siswa?
                  </p>
                </div>
              </div>

              <div className="flex flex-wrap items-center gap-3">
                <Link
                  href="/siswa/login"
                  onClick={handleSiswaLoginClick}
                  className="inline-flex items-center justify-center gap-2 px-4 py-2.5 rounded-lg text-xs sm:text-sm font-semibold bg-white text-[#102E50] hover:bg-slate-100 transition-[background-color,transform] duration-150 active:scale-[0.98] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#F2AF3E]"
                >
                  <svg
                    className="w-4 h-4"
                    viewBox="0 0 24 24"
                    fill="none"
                    stroke="currentColor"
                    strokeWidth="2"
                    strokeLinecap="round"
                    strokeLinejoin="round"
                    aria-hidden="true"
                  >
                    <path d="M15 3h4a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-4" />
                    <polyline points="10 17 15 12 10 7" />
                    <line x1="15" y1="12" x2="3" y2="12" />
                  </svg>
                  Buka Web Asesmen Siswa
                </Link>

                {initialApkUrl && (
                  <a
                    href={initialApkUrl}
                    target="_blank"
                    rel="noopener noreferrer"
                    className="inline-flex items-center justify-center gap-2 px-4 py-2.5 rounded-lg text-xs sm:text-sm font-semibold bg-[#F2AF3E] text-[#102E50] hover:bg-[#FEBA48] transition-[background-color,transform] duration-150 active:scale-[0.98] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-white"
                  >
                    <svg
                      className="w-4 h-4"
                      viewBox="0 0 24 24"
                      fill="none"
                      stroke="currentColor"
                      strokeWidth="2.2"
                      strokeLinecap="round"
                      strokeLinejoin="round"
                      aria-hidden="true"
                    >
                      <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4" />
                      <polyline points="7 10 12 15 17 10" />
                      <line x1="12" y1="15" x2="12" y2="3" />
                    </svg>
                    Unduh Aplikasi Android
                  </a>
                )}
              </div>
              {initialApkUrl && (
                <div className="flex items-center gap-1.5 mt-2.5 text-[11px] text-slate-300">
                  <svg
                    className="w-3.5 h-3.5 text-slate-400"
                    viewBox="0 0 24 24"
                    fill="none"
                    stroke="currentColor"
                    strokeWidth="2"
                    strokeLinecap="round"
                    strokeLinejoin="round"
                    aria-hidden="true"
                  >
                    <rect x="5" y="2" width="14" height="20" rx="2" ry="2" />
                    <line x1="12" y1="18" x2="12.01" y2="18" />
                  </svg>
                  Format APK siap dipasang pada perangkat tablet dan smartphone Android.
                </div>
              )}
            </div>
          </div>
        </div>

        {/* 3. Footer Kiri: Mitra Strategis & PSPK Endorsement */}
        <footer className="relative z-10 pt-4 border-t border-white/10 space-y-4">
          <div>
            <p className="text-xs font-semibold uppercase tracking-wider text-slate-300 mb-2.5">
              Mitra &amp; Kolaborator Gerakan
            </p>
            <div className="grid grid-cols-2 sm:grid-cols-4 gap-2.5">
              {partnerLogos.map((partner) => (
                <div
                  key={partner.name}
                  className="h-11 px-3 rounded-lg bg-white/95 border border-white/20 flex items-center justify-center transition-[transform,box-shadow] duration-150 hover:-translate-y-0.5 hover:shadow-sm"
                  title={partner.alt}
                >
                  <Image
                    src={partner.src}
                    alt={partner.alt}
                    width={110}
                    height={36}
                    className="max-h-7 w-auto object-contain"
                  />
                </div>
              ))}
            </div>
          </div>

          <div className="flex flex-wrap items-center justify-between gap-3 text-xs text-slate-400 pt-2">
            <span className="font-medium text-slate-300">#BerpihakKepadaAnak</span>
            <div className="flex items-center gap-2">
              <span>Pusat Studi Pendidikan dan Kebijakan (PSPK)</span>
              <span aria-hidden="true">·</span>
              <span>2026</span>
            </div>
          </div>
        </footer>
      </section>

      {/* ── PANEL KANAN: Formulir Masuk Pengguna Backoffice (col-span-5) ── */}
      <main
        className="col-span-12 lg:col-span-5 flex items-center justify-center p-6 sm:p-10 lg:p-12 bg-slate-50"
        aria-label="Area Formulir Masuk"
      >
        <div className="w-full max-w-md">
          {/* Kartu Formulir Berstandar Rounded-XL */}
          <div className="bg-white rounded-xl shadow-md shadow-slate-200/60 border border-slate-200/80 p-7 sm:p-9">
            {/* Header Kartu */}
            <div className="text-center mb-6">
              <div className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-semibold bg-blue-50 text-[#102E50] border border-blue-100 mb-3">
                <svg
                  className="w-3.5 h-3.5 text-[#102E50]"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  strokeWidth="2"
                  strokeLinecap="round"
                  strokeLinejoin="round"
                  aria-hidden="true"
                >
                  <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10" />
                </svg>
                Portal Petugas &amp; Pendidik
              </div>
              <h2 className="font-heading text-2xl sm:text-3xl font-bold text-[#102E50] tracking-tight mb-1.5 pb-1">
                Masuk ke Sistem
              </h2>
              <p className="text-xs sm:text-sm text-slate-600 leading-relaxed">
                Masukkan kredensial akun Anda untuk mengakses panel manajemen asesmen.
              </p>
            </div>

            {/* Peringatan Mode Pemeliharaan (Jika Aktif) */}
            {initialMaintenance?.active && (
              <div
                role="status"
                className="mb-5 p-3.5 rounded-lg bg-amber-50 border border-amber-200 text-amber-900 text-xs flex gap-3 items-start leading-relaxed"
              >
                <svg
                  className="w-5 h-5 text-amber-600 shrink-0 mt-0.5"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  strokeWidth="2"
                  strokeLinecap="round"
                  strokeLinejoin="round"
                  aria-hidden="true"
                >
                  <path d="m21.73 18-8-14a2 2 0 0 0-3.48 0l-8 14A2 2 0 0 0 4 21h16a2 2 0 0 0 1.73-3Z" />
                  <line x1="12" y1="9" x2="12" y2="13" />
                  <line x1="12" y1="17" x2="12.01" y2="17" />
                </svg>
                <div>
                  <strong className="font-semibold block text-amber-950 mb-0.5">
                    Sistem Dalam Pemeliharaan
                  </strong>
                  <p>{initialMaintenance.message}</p>
                  <p className="text-[11px] text-amber-700 mt-1 italic">
                    Hanya Super Admin yang dapat mengakses sistem saat ini.
                  </p>
                </div>
              </div>
            )}

            {/* Formulir Utama */}
            <form onSubmit={handleLogin} noValidate className="space-y-4">
              {/* Field 1: Username / NIP */}
              <div>
                <label
                  htmlFor="login-username"
                  className="block text-xs font-semibold text-slate-700 mb-1.5"
                >
                  Username atau NIP <span className="text-[#A8281C]">*</span>
                </label>
                <div className="relative">
                  <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none text-slate-400">
                    <svg
                      className="w-4 h-4"
                      viewBox="0 0 24 24"
                      fill="none"
                      stroke="currentColor"
                      strokeWidth="2"
                      strokeLinecap="round"
                      strokeLinejoin="round"
                      aria-hidden="true"
                    >
                      <path d="M19 21v-2a4 4 0 0 0-4-4H9a4 4 0 0 0-4 4v2" />
                      <circle cx="12" cy="7" r="4" />
                    </svg>
                  </div>
                  <input
                    id="login-username"
                    name="username"
                    type="text"
                    required
                    autoComplete="username"
                    autoFocus
                    value={username}
                    onChange={(e) => setUsername(e.target.value)}
                    placeholder="Masukkan username atau NIP"
                    aria-describedby={error ? "login-error-message" : undefined}
                    aria-invalid={error ? "true" : "false"}
                    className={`w-full pl-9 pr-3.5 py-2.5 rounded-lg border text-sm text-slate-900 bg-white placeholder:text-slate-400 transition-[border-color,box-shadow] duration-150 focus:outline-none focus-visible:ring-2 focus-visible:ring-[#102E50] focus-visible:ring-offset-1 ${
                      error ? "border-[#A8281C] ring-1 ring-[#A8281C]/20" : "border-slate-300"
                    }`}
                  />
                </div>
              </div>

              {/* Field 2: Kata Sandi */}
              <div>
                <label
                  htmlFor="login-password"
                  className="block text-xs font-semibold text-slate-700 mb-1.5"
                >
                  Kata Sandi <span className="text-[#A8281C]">*</span>
                </label>
                <div className="relative">
                  <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none text-slate-400">
                    <svg
                      className="w-4 h-4"
                      viewBox="0 0 24 24"
                      fill="none"
                      stroke="currentColor"
                      strokeWidth="2"
                      strokeLinecap="round"
                      strokeLinejoin="round"
                      aria-hidden="true"
                    >
                      <rect x="3" y="11" width="18" height="11" rx="2" ry="2" />
                      <path d="M7 11V7a5 5 0 0 1 10 0v4" />
                    </svg>
                  </div>
                  <input
                    id="login-password"
                    name="password"
                    type={showPassword ? "text" : "password"}
                    required
                    autoComplete="current-password"
                    value={password}
                    onChange={(e) => setPassword(e.target.value)}
                    placeholder="Masukkan kata sandi"
                    aria-describedby={error ? "login-error-message" : undefined}
                    aria-invalid={error ? "true" : "false"}
                    className={`w-full pl-9 pr-10 py-2.5 rounded-lg border text-sm text-slate-900 bg-white placeholder:text-slate-400 transition-[border-color,box-shadow] duration-150 focus:outline-none focus-visible:ring-2 focus-visible:ring-[#102E50] focus-visible:ring-offset-1 ${
                      error ? "border-[#A8281C] ring-1 ring-[#A8281C]/20" : "border-slate-300"
                    }`}
                  />
                  <button
                    type="button"
                    onClick={() => setShowPassword(!showPassword)}
                    aria-label={showPassword ? "Sembunyikan kata sandi" : "Tampilkan kata sandi"}
                    className="absolute inset-y-0 right-0 pr-3 flex items-center text-slate-400 hover:text-slate-600 focus:outline-none focus-visible:text-[#102E50]"
                  >
                    {showPassword ? (
                      <svg
                        className="w-4 h-4"
                        viewBox="0 0 24 24"
                        fill="none"
                        stroke="currentColor"
                        strokeWidth="2"
                        strokeLinecap="round"
                        strokeLinejoin="round"
                        aria-hidden="true"
                      >
                        <path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 1 1-4.24-4.24" />
                        <line x1="1" y1="1" x2="23" y2="23" />
                      </svg>
                    ) : (
                      <svg
                        className="w-4 h-4"
                        viewBox="0 0 24 24"
                        fill="none"
                        stroke="currentColor"
                        strokeWidth="2"
                        strokeLinecap="round"
                        strokeLinejoin="round"
                        aria-hidden="true"
                      >
                        <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z" />
                        <circle cx="12" cy="12" r="3" />
                      </svg>
                    )}
                  </button>
                </div>
              </div>

              {/* Tampilan Pesan Kesalahan Terstruktur */}
              {error && (
                <div
                  id="login-error-message"
                  role="alert"
                  className="flex items-start gap-2.5 p-3 rounded-lg bg-red-50 border border-red-200 text-[#A8281C] text-xs font-medium leading-relaxed"
                >
                  <svg
                    className="w-4 h-4 text-[#A8281C] shrink-0 mt-0.5"
                    viewBox="0 0 24 24"
                    fill="none"
                    stroke="currentColor"
                    strokeWidth="2"
                    strokeLinecap="round"
                    strokeLinejoin="round"
                    aria-hidden="true"
                  >
                    <circle cx="12" cy="12" r="10" />
                    <line x1="12" y1="8" x2="12" y2="12" />
                    <line x1="12" y1="16" x2="12.01" y2="16" />
                  </svg>
                  <span>{error}</span>
                </div>
              )}

              {/* Tombol Masuk Utama (Navy PSPK dengan Tactile Feedback) */}
              <button
                type="submit"
                id="login-submit-btn"
                disabled={isPending || !username.trim() || !password}
                className="w-full mt-2 py-2.5 px-4 rounded-lg bg-[#102E50] hover:bg-[#0C233D] text-white font-semibold text-sm shadow-sm transition-[background-color,transform,opacity] duration-150 active:scale-[0.98] disabled:opacity-50 disabled:cursor-not-allowed disabled:active:scale-100 flex items-center justify-center gap-2 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#102E50] focus-visible:ring-offset-2"
              >
                {isPending ? (
                  <>
                    <svg
                      className="animate-spin -ml-1 mr-2 h-4 w-4 text-white"
                      fill="none"
                      viewBox="0 0 24 24"
                      aria-hidden="true"
                    >
                      <circle
                        className="opacity-25"
                        cx="12"
                        cy="12"
                        r="10"
                        stroke="currentColor"
                        strokeWidth="4"
                      />
                      <path
                        className="opacity-75"
                        fill="currentColor"
                        d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"
                      />
                    </svg>
                    <span>Memproses Autentikasi...</span>
                  </>
                ) : (
                  <>
                    <span>Masuk ke Dashboard</span>
                    <svg
                      className="w-4 h-4"
                      viewBox="0 0 24 24"
                      fill="none"
                      stroke="currentColor"
                      strokeWidth="2"
                      strokeLinecap="round"
                      strokeLinejoin="round"
                      aria-hidden="true"
                    >
                      <line x1="5" y1="12" x2="19" y2="12" />
                      <polyline points="12 5 19 12 12 19" />
                    </svg>
                  </>
                )}
              </button>
            </form>

            {/* Penanda Peran Terkelola */}
            <div className="mt-6 pt-5 border-t border-slate-100 text-center">
              <span className="text-[11px] font-semibold text-slate-400 uppercase tracking-wider block mb-2.5">
                Mendukung Hak Akses Peran
              </span>
              <div className="flex flex-wrap items-center justify-center gap-1.5">
                {rolesList.map((role) => (
                  <span
                    key={role}
                    className="inline-flex items-center px-2 py-0.5 rounded-full text-[11px] font-medium bg-slate-100 text-slate-600 border border-slate-200"
                  >
                    {role}
                  </span>
                ))}
              </div>
            </div>
          </div>

          {/* Bantuan Teknis */}
          <div className="mt-4 text-center">
            <p className="text-xs text-slate-500">
              Mengalami kendala akun? Hubungi administrator instansi Anda atau tim teknis PSPK.
            </p>
          </div>
        </div>
      </main>

      {/* ── Overlay Transisi Buka Buku Menuju Portal Siswa (Accessible) ── */}
      <div
        className={`fixed inset-0 bg-[#102E50] z-50 flex items-center justify-center transition-all ${
          prefersReducedMotion
            ? "duration-300"
            : "duration-600 [perspective:1500px]"
        } ${
          isNavigatingSiswa
            ? "opacity-100 pointer-events-auto [transform:rotateY(0deg)]"
            : "opacity-0 pointer-events-none [transform:rotateY(90deg)]"
        }`}
        style={{ transformOrigin: "right center" }}
        role="dialog"
        aria-modal="true"
        aria-label="Menyiapkan Portal Siswa"
      >
        <div className="flex flex-col items-center justify-center text-center p-6 text-white max-w-sm">
          {isNavigatingSiswa && (
            <PemantikLogoProgress
              value={100}
              max={100}
              size={140}
              durationMs={prefersReducedMotion ? 300 : 1200}
              delayMs={prefersReducedMotion ? 50 : 300}
              showLabel={false}
              emptyColor="rgba(255, 255, 255, 0.15)"
            />
          )}
          <h3 className="font-heading text-xl font-semibold mt-4 text-white">
            Menyiapkan Portal Siswa...
          </h3>
          <p className="text-xs text-slate-300 mt-1">
            Mengalihkan ke ruang asesmen literasi dan numerasi siswa.
          </p>
        </div>
      </div>
    </div>
  );
}
