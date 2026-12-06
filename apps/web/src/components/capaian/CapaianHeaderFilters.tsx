"use client";

import React from "react";
import type {
  CapaianCategoryMeta,
  CapaianFilterState,
  CapaianLevelScaleItem,
  CapaianMode,
  CapaianScope,
  DisplayMode,
  SubjectAreaKey,
} from "@/lib/capaian/types";

export interface SelectOptionItem {
  value: string;
  label: string;
}

interface CapaianHeaderFiltersProps {
  scope: CapaianScope;
  tenantName: string;
  categories: CapaianCategoryMeta[];
  selectedCategoryId: string;
  subjectArea: SubjectAreaKey;
  levels: CapaianLevelScaleItem[];
  phases: string[];
  phase1: string | null;
  phase2: string | null;
  mode: CapaianMode;
  matchedCount: number;
  onlyPhase1Count: number;
  onlyPhase2Count: number;
  activeScopedCount: number;
  displayMode: DisplayMode;
  isAnonymous: boolean;
  isLoadingCategory: boolean;
  filters: CapaianFilterState;
  hasActiveFilters: boolean;
  cityOptions: SelectOptionItem[];
  schoolOptions: SelectOptionItem[];
  rombelOptions: SelectOptionItem[];
  classGroupOptions: SelectOptionItem[];
  genderOptions: SelectOptionItem[];
  sesOptions: SelectOptionItem[];
  onCategoryChange: (categoryId: string) => void;
  onPhase1Change: (phase: string) => void;
  onPhase2Change: (phase: string | null) => void;
  onDisplayModeChange: (mode: DisplayMode) => void;
  onToggleAnonymous: () => void;
  onFilterChange: <K extends keyof CapaianFilterState>(
    key: K,
    value: CapaianFilterState[K]
  ) => void;
  onResetFilters: () => void;
}

export default function CapaianHeaderFilters({
  scope,
  tenantName,
  categories,
  selectedCategoryId,
  subjectArea,
  levels,
  phases,
  phase1,
  phase2,
  mode,
  matchedCount,
  onlyPhase1Count,
  onlyPhase2Count,
  activeScopedCount,
  displayMode,
  isAnonymous,
  isLoadingCategory,
  filters,
  hasActiveFilters,
  cityOptions,
  schoolOptions,
  rombelOptions,
  classGroupOptions,
  genderOptions,
  sesOptions,
  onCategoryChange,
  onPhase1Change,
  onPhase2Change,
  onDisplayModeChange,
  onToggleAnonymous,
  onFilterChange,
  onResetFilters,
}: CapaianHeaderFiltersProps) {
  const scopeTitle =
    scope === "community"
      ? "Capaian & Perkembangan Komunitas"
      : "Capaian & Perkembangan Sekolah";

  const subjectLabel = subjectArea === "literasi" ? "Literasi" : "Numerasi";
  const levelRangeText =
    levels.length > 0
      ? `Level ${levels[0].levelNumber}–${levels[levels.length - 1].levelNumber}`
      : "Level Dinamis";

  const phase2Candidates = phases.filter((p) => p !== phase1);

  return (
    <header className="border-t-4 border-[#102e50] pt-4 space-y-4">
      {/* Baris Judul & Kontrol Global */}
      <div className="flex flex-col xl:flex-row xl:items-end justify-between gap-4">
        <div className="space-y-1.5 min-w-0">
          <p className="text-xs font-semibold uppercase tracking-widest text-slate-600">
            {scope === "community" ? "Pemantauan Komunitas" : "Pemantauan Sekolah"} PEMANTIK &middot; {subjectLabel} ({levelRangeText})
          </p>
          <h1
            className="text-xl sm:text-2xl font-bold tracking-tight text-[#102e50]"
            style={{ fontFamily: "var(--font-heading)" }}
          >
            {scopeTitle}
          </h1>
          <div className="flex flex-wrap items-center gap-x-4 gap-y-1.5 text-xs text-slate-600">
            <span className="inline-flex items-center gap-1.5">
              <span
                className="inline-block w-2.5 h-2.5 rounded-full shrink-0 bg-[#0874aa]"
                aria-hidden="true"
              />
              <span>
                <strong className="text-slate-800">Tahap 1:</strong>{" "}
                {phase1 ?? "Belum ada fase"} ({tenantName})
              </span>
            </span>

            {mode === "longitudinal" && phase2 ? (
              <span className="inline-flex items-center gap-1.5">
                <span
                  className="inline-block w-2.5 h-2.5 rounded-full shrink-0 bg-[#f2af3e]"
                  aria-hidden="true"
                />
                <span>
                  <strong className="text-slate-800">Tahap 2:</strong> {phase2}
                </span>
              </span>
            ) : (
              <span className="inline-flex items-center gap-1.5 rounded-full bg-amber-50 border border-amber-200 px-2.5 py-0.5 text-[11px] font-semibold text-[#102e50]">
                Mode Baseline (1 Fase)
              </span>
            )}

            {mode === "longitudinal" && (onlyPhase1Count > 0 || onlyPhase2Count > 0) && (
              <span className="text-slate-500 tabular-nums">
                Kohort berpasangan: <strong className="text-slate-700">{matchedCount.toLocaleString("id-ID")}</strong> anak
                {onlyPhase1Count > 0 ? ` · hanya T1: ${onlyPhase1Count}` : ""}
                {onlyPhase2Count > 0 ? ` · hanya T2: ${onlyPhase2Count}` : ""}
              </span>
            )}

            {isAnonymous && (
              <span className="inline-flex items-center gap-1 rounded-full bg-[#102e50] text-white px-2.5 py-0.5 text-[11px] font-semibold">
                Mode Anonim Aktif
              </span>
            )}
          </div>
        </div>

        {/* Kontrol Tampilan Angka & Mode Anonim */}
        <div className="flex flex-wrap items-center gap-2.5 self-start xl:self-auto shrink-0">
          <div className="flex items-center gap-2">
            <span className="text-xs font-medium text-slate-600">Angka:</span>
            <div
              role="group"
              aria-label="Pilih tampilan angka persen atau jumlah anak"
              className="inline-flex rounded-lg border border-slate-200 bg-slate-100 p-0.5"
            >
              <button
                type="button"
                aria-pressed={displayMode === "pct"}
                onClick={() => onDisplayModeChange("pct")}
                className={`px-3 py-1.5 text-xs rounded-md whitespace-nowrap cursor-pointer transition-colors motion-reduce:transition-none active:scale-[0.98] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#102e50] focus-visible:ring-offset-1 ${
                  displayMode === "pct"
                    ? "bg-white text-[#102e50] font-semibold shadow-xs border-b-2 border-[#102e50]"
                    : "text-slate-600 hover:text-slate-900"
                }`}
              >
                Persen (%)
              </button>
              <button
                type="button"
                aria-pressed={displayMode === "count"}
                onClick={() => onDisplayModeChange("count")}
                className={`px-3 py-1.5 text-xs rounded-md whitespace-nowrap cursor-pointer transition-colors motion-reduce:transition-none active:scale-[0.98] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#102e50] focus-visible:ring-offset-1 ${
                  displayMode === "count"
                    ? "bg-white text-[#102e50] font-semibold shadow-xs border-b-2 border-[#102e50]"
                    : "text-slate-600 hover:text-slate-900"
                }`}
              >
                Jumlah (n)
              </button>
            </div>
          </div>

          <button
            type="button"
            aria-pressed={isAnonymous}
            onClick={onToggleAnonymous}
            className={`inline-flex items-center gap-1.5 px-3 py-1.5 text-xs font-semibold rounded-lg border whitespace-nowrap cursor-pointer transition-colors motion-reduce:transition-none active:scale-[0.98] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#102e50] focus-visible:ring-offset-2 ${
              isAnonymous
                ? "bg-[#102e50] text-white border-[#102e50]"
                : "bg-white text-[#102e50] border-slate-300 hover:bg-slate-50"
            }`}
            title="Samarkan nama asli dan NISN siswa untuk kebutuhan paparan publik"
          >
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
              {isAnonymous ? (
                <>
                  <path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94" />
                  <path d="M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19" />
                  <line x1="1" y1="1" x2="23" y2="23" />
                </>
              ) : (
                <>
                  <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z" />
                  <circle cx="12" cy="12" r="3" />
                </>
              )}
            </svg>
            <span>{isAnonymous ? "Tampilkan Nama" : "Mode Anonim"}</span>
          </button>
        </div>
      </div>

      {/* Kartu Filter Utama: Kategori, Fase, & Filter Cascading */}
      <div className="rounded-xl border border-slate-200 bg-white p-4 shadow-xs space-y-3.5">
        {/* Baris 1: Kategori Ujian & Pemilih Fase */}
        <div className="grid grid-cols-1 md:grid-cols-3 gap-3 pb-3 border-b border-slate-100">
          <div className="space-y-1">
            <label
              htmlFor="capaian-filter-category"
              className="block text-xs font-semibold text-slate-700"
            >
              Kategori Ujian
            </label>
            <select
              id="capaian-filter-category"
              value={selectedCategoryId}
              disabled={isLoadingCategory || categories.length === 0}
              onChange={(e) => onCategoryChange(e.target.value)}
              className="w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs text-slate-900 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#102e50] disabled:opacity-50 disabled:cursor-not-allowed"
            >
              {categories.map((cat) => (
                <option key={cat.id} value={cat.id}>
                  {cat.name} ({cat.subjectArea === "literasi" ? "Literasi" : "Numerasi"} · {cat.levels.length} Level)
                </option>
              ))}
            </select>
          </div>

          <div className="space-y-1">
            <label
              htmlFor="capaian-filter-phase1"
              className="block text-xs font-semibold text-slate-700"
            >
              Fase Awal (Tahap 1)
            </label>
            <select
              id="capaian-filter-phase1"
              value={phase1 ?? ""}
              disabled={isLoadingCategory || phases.length === 0}
              onChange={(e) => onPhase1Change(e.target.value)}
              className="w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs text-slate-900 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#102e50] disabled:opacity-50 disabled:cursor-not-allowed"
            >
              {phases.length === 0 ? (
                <option value="">Belum ada fase</option>
              ) : (
                phases.map((p) => (
                  <option key={p} value={p}>
                    {p}
                  </option>
                ))
              )}
            </select>
          </div>

          <div className="space-y-1">
            <label
              htmlFor="capaian-filter-phase2"
              className="block text-xs font-semibold text-slate-700"
            >
              Fase Pembanding (Tahap 2)
            </label>
            <select
              id="capaian-filter-phase2"
              value={phase2 ?? "__none__"}
              disabled={isLoadingCategory || phase2Candidates.length === 0}
              onChange={(e) =>
                onPhase2Change(e.target.value === "__none__" ? null : e.target.value)
              }
              className="w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs text-slate-900 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#102e50] disabled:opacity-50 disabled:cursor-not-allowed"
            >
              <option value="__none__">
                {phase2Candidates.length === 0
                  ? "Menunggu fase berikutnya (Mode Baseline)"
                  : "Tanpa pembanding (Mode Baseline 1 Fase)"}
              </option>
              {phase2Candidates.map((p) => (
                <option key={p} value={p}>
                  {p}
                </option>
              ))}
            </select>
          </div>
        </div>

        {/* Baris 2: Cascading Filter Demografi & Wilayah / Rombel */}
        <div
          className={`grid grid-cols-1 sm:grid-cols-2 gap-3 items-end ${
            scope === "community" ? "lg:grid-cols-6" : "lg:grid-cols-4"
          }`}
        >
          {scope === "community" && (
            <>
              <div className="space-y-1">
                <label
                  htmlFor="capaian-filter-city"
                  className="block text-xs font-semibold text-slate-700"
                >
                  Kabupaten / Kota
                </label>
                <select
                  id="capaian-filter-city"
                  value={filters.cityKey}
                  disabled={isLoadingCategory}
                  onChange={(e) => onFilterChange("cityKey", e.target.value)}
                  className="w-full rounded-lg border border-slate-300 bg-white px-2.5 py-2 text-xs text-slate-900 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#102e50] disabled:opacity-50"
                >
                  <option value="all">Semua Wilayah ({cityOptions.length})</option>
                  {cityOptions.map((opt) => (
                    <option key={opt.value} value={opt.value}>
                      {opt.label}
                    </option>
                  ))}
                </select>
              </div>

              <div className="space-y-1">
                <label
                  htmlFor="capaian-filter-school"
                  className="block text-xs font-semibold text-slate-700"
                >
                  Sekolah (Alfabetis)
                </label>
                <select
                  id="capaian-filter-school"
                  value={filters.schoolId}
                  disabled={isLoadingCategory}
                  onChange={(e) => onFilterChange("schoolId", e.target.value)}
                  className="w-full rounded-lg border border-slate-300 bg-white px-2.5 py-2 text-xs text-slate-900 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#102e50] disabled:opacity-50"
                >
                  <option value="all">Semua Sekolah ({schoolOptions.length})</option>
                  {schoolOptions.map((opt) => (
                    <option key={opt.value} value={opt.value}>
                      {opt.label}
                    </option>
                  ))}
                </select>
              </div>
            </>
          )}

          {scope === "school" && (
            <div className="space-y-1">
              <label
                htmlFor="capaian-filter-rombel"
                className="block text-xs font-semibold text-slate-700"
              >
                Kelas / Rombel
              </label>
              <select
                id="capaian-filter-rombel"
                value={filters.classId}
                disabled={isLoadingCategory}
                onChange={(e) => onFilterChange("classId", e.target.value)}
                className="w-full rounded-lg border border-slate-300 bg-white px-2.5 py-2 text-xs text-slate-900 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#102e50] disabled:opacity-50"
              >
                <option value="all">Semua Kelas ({rombelOptions.length})</option>
                {rombelOptions.map((opt) => (
                  <option key={opt.value} value={opt.value}>
                    {opt.label}
                  </option>
                ))}
              </select>
            </div>
          )}

          <div className="space-y-1">
            <label
              htmlFor="capaian-filter-gender"
              className="block text-xs font-semibold text-slate-700"
            >
              Gender
            </label>
            <select
              id="capaian-filter-gender"
              value={filters.genderKey}
              disabled={isLoadingCategory}
              onChange={(e) => onFilterChange("genderKey", e.target.value)}
              className="w-full rounded-lg border border-slate-300 bg-white px-2.5 py-2 text-xs text-slate-900 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#102e50] disabled:opacity-50"
            >
              <option value="all">Semua Gender</option>
              {genderOptions.map((opt) => (
                <option key={opt.value} value={opt.value}>
                  {opt.label}
                </option>
              ))}
            </select>
          </div>

          <div className="space-y-1">
            <label
              htmlFor="capaian-filter-ses"
              className="block text-xs font-semibold text-slate-700"
            >
              Status Sosial Ekonomi (SES)
            </label>
            <select
              id="capaian-filter-ses"
              value={filters.sesKey}
              disabled={isLoadingCategory}
              onChange={(e) => onFilterChange("sesKey", e.target.value)}
              className="w-full rounded-lg border border-slate-300 bg-white px-2.5 py-2 text-xs text-slate-900 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#102e50] disabled:opacity-50"
            >
              <option value="all">Semua SES</option>
              {sesOptions.map((opt) => (
                <option key={opt.value} value={opt.value}>
                  {opt.label}
                </option>
              ))}
            </select>
          </div>

          {scope === "community" && (
            <div className="space-y-1">
              <label
                htmlFor="capaian-filter-classgroup"
                className="block text-xs font-semibold text-slate-700"
              >
                Kelompok Kelas
              </label>
              <select
                id="capaian-filter-classgroup"
                value={filters.classGroupKey}
                disabled={isLoadingCategory}
                onChange={(e) => onFilterChange("classGroupKey", e.target.value)}
                className="w-full rounded-lg border border-slate-300 bg-white px-2.5 py-2 text-xs text-slate-900 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#102e50] disabled:opacity-50"
              >
                <option value="all">Semua Kelas</option>
                {classGroupOptions.map((opt) => (
                  <option key={opt.value} value={opt.value}>
                    {opt.label}
                  </option>
                ))}
              </select>
            </div>
          )}

          <div className="flex items-center justify-between lg:justify-end gap-2.5 pt-1">
            <span className="text-xs font-semibold tabular-nums text-[#102e50]">
              N = {activeScopedCount.toLocaleString("id-ID")} anak
            </span>
            <button
              type="button"
              onClick={onResetFilters}
              disabled={!hasActiveFilters || isLoadingCategory}
              className="px-3 py-2 text-xs font-semibold rounded-lg border border-slate-300 bg-slate-50 text-slate-800 whitespace-nowrap hover:bg-slate-100 cursor-pointer transition-colors motion-reduce:transition-none active:scale-[0.98] disabled:opacity-45 disabled:cursor-not-allowed focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#102e50]"
            >
              Reset Filter
            </button>
          </div>
        </div>
      </div>

      {/* Legenda Skala Level Dinamis */}
      {levels.length > 0 && (
        <div className="flex flex-wrap items-center justify-between gap-x-4 gap-y-2 rounded-xl border border-slate-200 bg-white px-4 py-2.5 text-xs">
          <div className="flex flex-wrap items-center gap-x-3.5 gap-y-1.5">
            <span className="font-semibold text-slate-700">
              Skala Level {subjectLabel}:
            </span>
            {levels.map((lv) => (
              <span key={lv.levelNumber} className="inline-flex items-center gap-1.5">
                <span
                  className="inline-block w-3 h-3 rounded-xs shrink-0 border border-slate-300/70"
                  style={{ backgroundColor: lv.color }}
                  aria-hidden="true"
                />
                <span className="text-slate-700">
                  <strong className="text-slate-900">{lv.shortLabel}</strong> {lv.label}
                </span>
              </span>
            ))}
          </div>
          <span className="text-xs text-slate-500">
            Pelaporan berbasis label level (tanpa kategori lulus/gagal)
          </span>
        </div>
      )}
    </header>
  );
}
