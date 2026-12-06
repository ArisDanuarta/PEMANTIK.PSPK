"use client";

import React, { useState, useTransition, useSyncExternalStore } from "react";
import Image from "next/image";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { loginAction } from "../actions/auth";
import PemantikLogoProgress from "../../components/shared/Unitprogressbar";

interface LoginFormProps {
  initialMaintenance?: { active: boolean; message: string } | null;
  initialApkUrl?: string | null;
}

function subscribeReducedMotion(callback: () => void) {
  if (typeof window === "undefined") return () => {};
  const mediaQuery = window.matchMedia("(prefers-reduced-motion: reduce)");
  mediaQuery.addEventListener("change", callback);
  return () => mediaQuery.removeEventListener("change", callback);
}

function getReducedMotionSnapshot() {
  if (typeof window === "undefined") return false;
  return window.matchMedia("(prefers-reduced-motion: reduce)").matches;
}

function getReducedMotionServerSnapshot() {
  return false;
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
  const router = useRouter();

  const prefersReducedMotion = useSyncExternalStore(
    subscribeReducedMotion,
    getReducedMotionSnapshot,
    getReducedMotionServerSnapshot
  );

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

    const delay = prefersReducedMotion ? 400 : 2200;
    setTimeout(() => {
      startTransition(() => {
        router.push("/siswa/login");
      });
    }, delay);
  };

  const rolesList = [
    "Mitra Komunitas",
    "Sekolah",
    "Guru",
  ];

  return (
    <div className="login-root">
      {/* ── PANEL KIRI: Brand Identity & Siswa Portal ── */}
      <div className="login-left-panel">
        {/* Ambient Glow Orbs (Subtle PSPK Brand Light) */}
        <div className="ambient-orb ambient-orb-gold" aria-hidden="true" />
        <div className="ambient-orb ambient-orb-blue" aria-hidden="true" />

        {/* 1. Logo Header */}
        <div className="login-logo-card">
          <Image
            src="/images/LOGO_PEMANTIK_PUTIH_KUNING.png"
            alt="Logo Pemantik PSPK"
            width={240}
            height={74}
            priority
            className="login-brand-img"
          />
        </div>

        {/* 2. Hero Content */}
        <div className="login-hero-section">
          <div className="login-eyebrow">
            Platform Asesmen Pemantik by PSPK
          </div>
          <h1 className="login-main-heading">
            Literasi &amp;<br />
            <em>Numerasi</em>
          </h1>
          <p className="login-hero-description">
            Sistem manajemen ujian berjenjang yang mendukung seluruh ekosistem
            pendidikan dari komunitas, sekolah, hingga ke setiap siswa.
          </p>

          {/* Action CTAs for Students */}
          <div className="login-actions-container">
            <div className="login-buttons-row">
              {initialApkUrl && (
                <a
                  href={initialApkUrl}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="btn-download-apk"
                >
                  <svg
                    width="20"
                    height="20"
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
                  <span>Download Aplikasi Asesmen Anak</span>
                </a>
              )}

              <Link
                href="/siswa/login"
                onClick={handleSiswaLoginClick}
                className="btn-siswa-portal"
              >
                <svg
                  width="18"
                  height="18"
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
                <span>Login Web Asesmen Anak</span>
              </Link>
            </div>

            {initialApkUrl && (
              <p className="login-apk-hint">
                <svg
                  width="14"
                  height="14"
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
                <span>Tersedia untuk Android &amp; Tablet</span>
              </p>
            )}
          </div>
        </div>

        {/* 3. Partner Logos Marquee */}
        <div className="login-partners-wrapper">
          <p className="login-partners-heading">Klien &amp; Partner Pemantik:</p>
          <div className="login-marquee-box">
            <div className={`login-marquee-track ${prefersReducedMotion ? "reduced-motion" : ""}`}>
              {[0, 1, 2, 3].map((groupIndex) => (
                <div className="login-marquee-group" key={groupIndex}>
                  <div className="partner-logo-item">
                    <Image
                      src="/images/Klien & Partner Pemantik/Logo-Inspirasi.png"
                      alt="Yayasan Inspirasi"
                      width={140}
                      height={60}
                      className="partner-img"
                    />
                  </div>
                  <div className="partner-logo-item">
                    <Image
                      src="/images/Klien & Partner Pemantik/Logo-Sekolahmu.png"
                      alt="Sekolah.mu"
                      width={140}
                      height={60}
                      className="partner-img"
                    />
                  </div>
                  <div className="partner-logo-item">
                    <Image
                      src="/images/Klien & Partner Pemantik/YSS.png"
                      alt="Yayasan Semesta Surya"
                      width={140}
                      height={60}
                      className="partner-img"
                    />
                  </div>
                  <div className="partner-logo-item">
                    <Image
                      src="/images/Klien & Partner Pemantik/logoYGB.png"
                      alt="Yayasan Guru Belajar"
                      width={140}
                      height={60}
                      className="partner-img"
                    />
                  </div>
                </div>
              ))}
            </div>
          </div>
        </div>

        {/* 4. Footer Kiri */}
        <footer className="login-left-footer">
          <span className="font-semibold text-white/80">#BerpihakKepadaAnak</span>
          <span className="footer-dot" aria-hidden="true">·</span>
          <span>Pusat Studi Pendidikan dan Kebijakan (PSPK) © 2026</span>
        </footer>
      </div>

      {/* ── PANEL KANAN: Formulir Kredensial ── */}
      <div className="login-right-panel">
        <div className="login-card">
          <div className="login-card-header">
            <span className="login-portal-badge">
              PORTAL LOGIN
            </span>
            <h2 className="login-card-title">Masuk ke Sistem</h2>
            <p className="login-card-subtitle">
              Masukkan kredensial akun Anda untuk melanjutkan ke dashboard
            </p>
          </div>

          {/* Maintenance Alert jika aktif */}
          {initialMaintenance?.active && (
            <div className="login-maintenance-banner" role="status">
              <svg
                width="20"
                height="20"
                viewBox="0 0 24 24"
                fill="none"
                stroke="#d97706"
                strokeWidth="2"
                strokeLinecap="round"
                strokeLinejoin="round"
                className="maintenance-icon"
                aria-hidden="true"
              >
                <path d="m21.73 18-8-14a2 2 0 0 0-3.48 0l-8 14A2 2 0 0 0 4 21h16a2 2 0 0 0 1.73-3Z" />
                <line x1="12" y1="9" x2="12" y2="13" />
                <line x1="12" y1="17" x2="12.01" y2="17" />
              </svg>
              <div>
                <strong className="maintenance-title">Mode Pemeliharaan Sistem</strong>
                <p className="maintenance-desc">{initialMaintenance.message}</p>
                <p className="maintenance-sub">Hanya Super Admin yang dapat login saat ini.</p>
              </div>
            </div>
          )}

          <form onSubmit={handleLogin} className="login-form" noValidate>
            {/* Input Username */}
            <div className="form-field">
              <label htmlFor="login-username" className="field-label">
                Username <span className="field-req">*</span>
              </label>
              <div className="field-input-box">
                <span className="field-icon" aria-hidden="true">
                  <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                    <path d="M19 21v-2a4 4 0 0 0-4-4H9a4 4 0 0 0-4 4v2" />
                    <circle cx="12" cy="7" r="4" />
                  </svg>
                </span>
                <input
                  id="login-username"
                  name="username"
                  type="text"
                  className={`field-input ${error ? "field-input-error" : ""}`}
                  placeholder="Masukkan username atau NIP"
                  value={username}
                  onChange={(e) => setUsername(e.target.value)}
                  required
                  autoComplete="username"
                  autoFocus
                  aria-describedby={error ? "login-error-text" : undefined}
                  aria-invalid={error ? "true" : "false"}
                />
              </div>
            </div>

            {/* Input Password */}
            <div className="form-field">
              <label htmlFor="login-password" className="field-label">
                Kata Sandi <span className="field-req">*</span>
              </label>
              <div className="field-input-box">
                <span className="field-icon" aria-hidden="true">
                  <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                    <rect x="3" y="11" width="18" height="11" rx="2" ry="2" />
                    <path d="M7 11V7a5 5 0 0 1 10 0v4" />
                  </svg>
                </span>
                <input
                  id="login-password"
                  name="password"
                  type={showPassword ? "text" : "password"}
                  className={`field-input field-input-pass ${error ? "field-input-error" : ""}`}
                  placeholder="Masukkan kata sandi"
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  required
                  autoComplete="current-password"
                  aria-describedby={error ? "login-error-text" : undefined}
                  aria-invalid={error ? "true" : "false"}
                />
                <button
                  type="button"
                  className="btn-toggle-pass"
                  onClick={() => setShowPassword(!showPassword)}
                  aria-label={showPassword ? "Sembunyikan kata sandi" : "Tampilkan kata sandi"}
                >
                  {showPassword ? (
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                      <path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 1 1-4.24-4.24" />
                      <line x1="1" y1="1" x2="23" y2="23" />
                    </svg>
                  ) : (
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
                      <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z" />
                      <circle cx="12" cy="12" r="3" />
                    </svg>
                  )}
                </button>
              </div>
            </div>

            {/* Error Message */}
            {error && (
              <div id="login-error-text" className="login-error-box" role="alert">
                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                  <circle cx="12" cy="12" r="10" />
                  <line x1="12" y1="8" x2="12" y2="12" />
                  <line x1="12" y1="16" x2="12.01" y2="16" />
                </svg>
                <span>{error}</span>
              </div>
            )}

            {/* Submit Button */}
            <button
              type="submit"
              id="login-submit-btn"
              className="btn-submit"
              disabled={isPending}
            >
              {isPending ? (
                <>
                  <span className="submit-spinner" aria-hidden="true" />
                  <span>Memproses...</span>
                </>
              ) : (
                <>
                  <span>Masuk ke Dashboard</span>
                  <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                    <line x1="5" y1="12" x2="19" y2="12" />
                    <polyline points="12 5 19 12 12 19" />
                  </svg>
                </>
              )}
            </button>
          </form>

          {/* Role Pills Footer */}
          <div className="login-roles-section">
            <span className="roles-title">Mendukung Hak Akses Peran:</span>
            <div className="roles-list">
              {rolesList.map((role) => (
                <span key={role} className="role-pill">
                  {role}
                </span>
              ))}
            </div>
          </div>
        </div>

        {/* Bantuan Teknis */}
        <p className="login-support-note">
          Mengalami kendala akun? Hubungi administrator instansi Anda atau tim teknis PSPK.
        </p>
      </div>

      {/* ── Overlay Transisi Buka Buku Menuju Portal Siswa ── */}
      <div
        className={`page-transition-overlay ${isNavigatingSiswa ? "active" : ""} ${
          prefersReducedMotion ? "reduced" : ""
        }`}
        role="dialog"
        aria-modal="true"
        aria-label="Menyiapkan Portal Siswa"
      >
        <div className="page-transition-inner">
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
          <p className="transition-text">Menyiapkan Portal Siswa...</p>
        </div>
      </div>

      {/* ── SCOPED CSS YANG MENGUNCI WARNA DAN TATA LETAK TANPA TERTABRAK GLOBALS ── */}
      <style>{`
        .login-root {
          min-height: 100dvh;
          width: 100%;
          display: grid;
          grid-template-columns: 55% 45%;
          background: #f3f5f7;
          overflow-x: hidden;
        }

        /* ── Left Panel ────────────────────────────────────────────── */
        .login-left-panel {
          background: #102E50;
          padding: clamp(1.75rem, 4vh, 3.25rem) clamp(2rem, 3.5vw, 4rem);
          display: flex;
          flex-direction: column;
          justify-content: space-between;
          gap: clamp(1.25rem, 2.5vh, 2.5rem);
          position: relative;
          overflow: hidden;
          color: #ffffff;
        }

        /* Ambient Glow (Elegance, bukan neon AI) */
        .ambient-orb {
          position: absolute;
          border-radius: 50%;
          pointer-events: none;
          z-index: 0;
        }
        .ambient-orb-gold {
          width: 520px;
          height: 520px;
          top: -180px;
          right: -160px;
          background: radial-gradient(circle, rgba(242, 175, 62, 0.14) 0%, transparent 68%);
        }
        .ambient-orb-blue {
          width: 440px;
          height: 440px;
          bottom: -140px;
          left: -120px;
          background: radial-gradient(circle, rgba(8, 116, 170, 0.22) 0%, transparent 68%);
        }

        /* Logo Card */
        .login-logo-card {
          position: relative;
          z-index: 1;
          background: rgba(255, 255, 255, 0.08);
          border: 1px solid rgba(255, 255, 255, 0.16);
          border-radius: 12px;
          padding: 0.75rem 1.15rem;
          display: inline-flex;
          align-items: center;
          backdrop-filter: blur(8px);
          width: fit-content;
        }
        .login-brand-img {
          width: clamp(160px, 14vw, 220px);
          height: auto;
          display: block;
        }

        /* Hero */
        .login-hero-section {
          position: relative;
          z-index: 1;
          flex: 1;
          display: flex;
          flex-direction: column;
          justify-content: center;
          max-width: 540px;
        }
        .login-eyebrow {
          font-size: 0.75rem;
          font-weight: 700;
          text-transform: uppercase;
          letter-spacing: 0.18em;
          color: #F2AF3E !important;
          margin-bottom: 0.85rem;
          display: block;
        }
        .login-main-heading {
          font-family: var(--font-heading), Georgia, serif;
          font-size: clamp(2.2rem, min(4.2vw, 5.2vh), 3.4rem);
          font-weight: 700;
          color: #ffffff !important;
          line-height: 1.12;
          margin-bottom: 1.15rem;
          letter-spacing: -0.02em;
        }
        .login-main-heading em {
          color: #F2AF3E !important;
          font-style: italic;
        }
        .login-hero-description {
          font-size: clamp(0.95rem, 1.8vh, 1.1rem);
          color: rgba(255, 255, 255, 0.82) !important;
          line-height: 1.6;
          margin-bottom: 1.85rem;
        }

        /* Actions / Buttons */
        .login-actions-container {
          position: relative;
          z-index: 2;
          display: flex;
          flex-direction: column;
          gap: 0.85rem;
        }
        .login-buttons-row {
          display: flex;
          flex-wrap: wrap;
          gap: 0.85rem;
          align-items: center;
        }
        .btn-download-apk {
          background-color: #F2AF3E;
          color: #102E50 !important;
          font-weight: 700;
          font-size: 0.95rem;
          padding: 0.85rem 1.65rem;
          border-radius: 9999px;
          display: inline-flex;
          align-items: center;
          gap: 0.65rem;
          text-decoration: none;
          box-shadow: 0 4px 18px rgba(242, 175, 62, 0.35);
          transition: transform 150ms ease, box-shadow 150ms ease, background-color 150ms ease;
          border: none;
          cursor: pointer;
        }
        .btn-download-apk:hover {
          transform: translateY(-2px);
          box-shadow: 0 6px 24px rgba(242, 175, 62, 0.5);
          background-color: #FEBA48;
        }
        .btn-download-apk:active {
          transform: scale(0.98);
        }
        .btn-siswa-portal {
          background: rgba(255, 255, 255, 0.12);
          color: #ffffff !important;
          font-weight: 600;
          font-size: 0.95rem;
          padding: 0.85rem 1.65rem;
          border-radius: 9999px;
          display: inline-flex;
          align-items: center;
          gap: 0.65rem;
          text-decoration: none;
          border: 1px solid rgba(255, 255, 255, 0.28);
          backdrop-filter: blur(8px);
          transition: background-color 150ms ease, transform 150ms ease;
        }
        .btn-siswa-portal:hover {
          background: rgba(255, 255, 255, 0.22);
          transform: translateY(-2px);
        }
        .btn-siswa-portal:active {
          transform: scale(0.98);
        }
        .login-apk-hint {
          font-size: 0.825rem;
          color: rgba(255, 255, 255, 0.72) !important;
          display: flex;
          align-items: center;
          gap: 0.45rem;
          margin-left: 0.5rem;
        }

        /* Marquee Partners */
        .login-partners-wrapper {
          position: relative;
          z-index: 1;
          margin-top: auto;
          width: 100%;
          overflow: hidden;
        }
        .login-partners-heading {
          font-size: 0.825rem;
          color: rgba(255, 255, 255, 0.65) !important;
          margin-bottom: 0.65rem;
          font-weight: 500;
          letter-spacing: 0.04em;
        }
        .login-marquee-box {
          width: 100%;
          overflow: hidden;
          position: relative;
          mask-image: linear-gradient(to right, transparent, black 8%, black 92%, transparent);
          -webkit-mask-image: linear-gradient(to right, transparent, black 8%, black 92%, transparent);
        }
        .login-marquee-track {
          display: flex;
          width: max-content;
          animation: marqueeScroll 25s linear infinite;
        }
        .login-marquee-track.reduced-motion {
          animation: none;
        }
        .login-marquee-group {
          display: flex;
          align-items: center;
          gap: 1.5rem;
          padding-right: 1.5rem;
        }
        .partner-logo-item {
          background: #ffffff;
          padding: 6px 14px;
          border-radius: 8px;
          box-shadow: 0 3px 12px rgba(0, 0, 0, 0.15);
          display: flex;
          align-items: center;
          justify-content: center;
          height: 48px;
          transition: transform 200ms ease;
        }
        .partner-logo-item:hover {
          transform: translateY(-2px);
        }
        .partner-img {
          height: 32px;
          width: auto;
          object-fit: contain;
          display: block;
        }
        @keyframes marqueeScroll {
          0% { transform: translateX(0); }
          100% { transform: translateX(-25%); }
        }

        /* Footer Kiri */
        .login-left-footer {
          position: relative;
          z-index: 1;
          display: flex;
          align-items: center;
          gap: 0.65rem;
          font-size: 0.75rem;
          color: rgba(255, 255, 255, 0.45) !important;
          border-top: 1px solid rgba(255, 255, 255, 0.1);
          padding-top: 0.85rem;
        }
        .footer-dot {
          opacity: 0.5;
        }

        /* ── Right Panel ───────────────────────────────────────────── */
        .login-right-panel {
          background: #f3f5f7;
          display: flex;
          flex-direction: column;
          align-items: center;
          justify-content: center;
          padding: 2.5rem clamp(1.5rem, 3vw, 3rem);
        }
        .login-card {
          width: 100%;
          max-width: 420px;
          background: #ffffff;
          border-radius: 20px;
          box-shadow: 0 10px 40px rgba(16, 46, 80, 0.10), 0 1px 3px rgba(16, 46, 80, 0.05);
          border: 1px solid #e4e8ed;
          padding: 2.5rem 2.5rem 2.25rem;
        }
        .login-card-header {
          text-align: center;
          margin-bottom: 1.75rem;
        }
        .login-portal-badge {
          display: inline-flex;
          align-items: center;
          gap: 0.4rem;
          font-size: 0.68rem;
          font-weight: 700;
          text-transform: uppercase;
          letter-spacing: 0.12em;
          color: #102E50;
          background: rgba(16, 46, 80, 0.07);
          border: 1px solid rgba(16, 46, 80, 0.14);
          border-radius: 9999px;
          padding: 0.3rem 0.85rem;
          margin-bottom: 0.75rem;
        }
        .portal-badge-dot {
          width: 6px;
          height: 6px;
          border-radius: 50%;
          background: #F2AF3E;
        }
        .login-card-title {
          font-family: var(--font-heading), Georgia, serif;
          font-size: 1.75rem;
          font-weight: 700;
          color: #102E50 !important;
          margin-bottom: 0.35rem;
          font-style: italic;
        }
        .login-card-subtitle {
          font-size: 0.825rem;
          color: #6c757d;
          line-height: 1.5;
        }

        /* Maintenance Banner */
        .login-maintenance-banner {
          background: #fffbeb;
          border: 1px solid #fcd34d;
          border-radius: 10px;
          padding: 0.85rem 1rem;
          margin-bottom: 1.25rem;
          display: flex;
          gap: 0.75rem;
          align-items: flex-start;
          font-size: 0.8rem;
        }
        .maintenance-icon {
          flex-shrink: 0;
          margin-top: 0.1rem;
        }
        .maintenance-title {
          display: block;
          color: #92400e;
          font-weight: 700;
          margin-bottom: 0.2rem;
        }
        .maintenance-desc {
          color: #b45309;
          margin: 0;
          line-height: 1.4;
        }
        .maintenance-sub {
          color: #b45309;
          font-size: 0.725rem;
          font-style: italic;
          margin-top: 0.35rem;
        }

        /* Form */
        .login-form {
          display: flex;
          flex-direction: column;
          gap: 1.25rem;
        }
        .form-field {
          display: flex;
          flex-direction: column;
        }
        .field-label {
          font-size: 0.78rem;
          font-weight: 600;
          color: #343a40;
          margin-bottom: 0.45rem;
        }
        .field-req {
          color: #A8281C;
        }
        .field-input-box {
          position: relative;
          display: flex;
          align-items: center;
        }
        .field-icon {
          position: absolute;
          left: 0.95rem;
          color: #adb5bd;
          pointer-events: none;
          display: flex;
          align-items: center;
        }
        .field-input {
          width: 100%;
          height: 44px;
          padding: 0 1rem 0 2.5rem;
          border: 1px solid #ced4da;
          border-radius: 10px;
          font-size: 0.9rem;
          color: #212529;
          background: #ffffff;
          transition: border-color 150ms ease, box-shadow 150ms ease;
          outline: none;
        }
        .field-input:focus {
          border-color: #102E50;
          box-shadow: 0 0 0 3px rgba(16, 46, 80, 0.12);
        }
        .field-input-pass {
          padding-right: 2.75rem;
        }
        .field-input-error {
          border-color: #A8281C !important;
          box-shadow: 0 0 0 3px rgba(168, 40, 28, 0.12) !important;
        }
        .btn-toggle-pass {
          position: absolute;
          right: 0.85rem;
          background: none;
          border: none;
          color: #adb5bd;
          cursor: pointer;
          padding: 0.25rem;
          display: flex;
          align-items: center;
          transition: color 150ms ease;
        }
        .btn-toggle-pass:hover {
          color: #495057;
        }

        /* Error Box */
        .login-error-box {
          background: rgba(168, 40, 28, 0.08);
          border: 1px solid rgba(168, 40, 28, 0.22);
          border-radius: 8px;
          padding: 0.65rem 0.85rem;
          font-size: 0.78rem;
          color: #A8281C;
          display: flex;
          align-items: flex-start;
          gap: 0.5rem;
          line-height: 1.45;
          font-weight: 500;
        }

        /* Submit Button */
        .btn-submit {
          width: 100%;
          height: 46px;
          background: #102E50;
          color: #ffffff !important;
          border: none;
          border-radius: 10px;
          font-weight: 600;
          font-size: 0.95rem;
          cursor: pointer;
          display: inline-flex;
          align-items: center;
          justify-content: center;
          gap: 0.5rem;
          box-shadow: 0 4px 12px rgba(16, 46, 80, 0.2);
          transition: background-color 150ms ease, transform 150ms ease, box-shadow 150ms ease;
          margin-top: 0.35rem;
        }
        .btn-submit:hover:not(:disabled) {
          background: #0C233D;
          box-shadow: 0 6px 18px rgba(16, 46, 80, 0.3);
          transform: translateY(-1px);
        }
        .btn-submit:active:not(:disabled) {
          transform: scale(0.98);
        }
        .btn-submit:disabled {
          opacity: 0.65;
          cursor: not-allowed;
        }
        .submit-spinner {
          width: 16px;
          height: 16px;
          border: 2px solid rgba(255, 255, 255, 0.3);
          border-top-color: #ffffff;
          border-radius: 50%;
          animation: spin 700ms linear infinite;
        }
        @keyframes spin {
          to { transform: rotate(360deg); }
        }

        /* Roles List */
        .login-roles-section {
          margin-top: 1.75rem;
          padding-top: 1.25rem;
          border-top: 1px solid #e9ecef;
          text-align: center;
        }
        .roles-title {
          font-size: 0.7rem;
          font-weight: 600;
          text-transform: uppercase;
          letter-spacing: 0.08em;
          color: #adb5bd;
          display: block;
          margin-bottom: 0.65rem;
        }
        .roles-list {
          display: flex;
          flex-wrap: wrap;
          gap: 0.4rem;
          justify-content: center;
        }
        .role-pill {
          font-size: 0.68rem;
          font-weight: 600;
          padding: 0.2rem 0.65rem;
          border-radius: 9999px;
          border: 1px solid #ced4da;
          color: #495057;
          background: #f8f9fa;
        }
        .login-support-note {
          font-size: 0.75rem;
          color: #adb5bd;
          text-align: center;
          margin-top: 1.25rem;
          max-width: 360px;
        }

        /* ── Page Transition (Buka Buku) ───────────────────────────── */
        .page-transition-overlay {
          position: fixed;
          top: 0;
          left: 0;
          width: 100%;
          height: 100%;
          background: #102E50;
          z-index: 9999;
          transform-origin: right center;
          transform: perspective(1500px) rotateY(90deg);
          transition: transform 0.6s cubic-bezier(0.645, 0.045, 0.355, 1), opacity 0.4s ease;
          display: flex;
          align-items: center;
          justify-content: center;
          color: #ffffff;
          pointer-events: none;
          opacity: 0;
        }
        .page-transition-overlay.active {
          transform: perspective(1500px) rotateY(0deg);
          pointer-events: auto;
          opacity: 1;
        }
        .page-transition-overlay.reduced {
          transform: none !important;
          transition: opacity 0.3s ease;
        }
        .page-transition-inner {
          display: flex;
          flex-direction: column;
          align-items: center;
          opacity: 0;
          transition: opacity 0.3s ease 0.3s;
        }
        .page-transition-overlay.active .page-transition-inner {
          opacity: 1;
        }
        .transition-text {
          font-weight: 600;
          font-size: 1.15rem;
          letter-spacing: 0.5px;
          margin-top: 1rem;
          color: #ffffff !important;
        }

        /* ── Responsive ────────────────────────────────────────────── */
        @media (max-width: 960px) {
          .login-root {
            grid-template-columns: 1fr;
            min-height: 100dvh;
          }
          .login-left-panel {
            padding: 2.25rem 1.75rem;
            min-height: auto;
          }
          .login-hero-section {
            padding: 1.5rem 0;
          }
          .login-right-panel {
            padding: 2rem 1.25rem;
          }
          .login-card {
            padding: 2rem 1.5rem;
          }
        }
      `}</style>
    </div>
  );
}
