"use client";

import React from "react";
import { formatPhaseLabel } from "@/lib/capaian/normalize";
import type {
  CapaianCategoryMeta,
  CapaianFilterState,
  CapaianLevelScaleItem,
  CapaianMode,
  CapaianScope,
  DisplayMode,
  SubjectAreaKey,
} from "@/lib/capaian/types";
import styles from "./capaian.module.css";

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
    <header className={styles.headerCard}>
      {/* Baris Judul & Kontrol Global */}
      <div className={styles.headerTop}>
        <div className={styles.headerTitleBlock}>
          <p className={styles.eyebrow}>
            {scope === "community" ? "Pemantauan Komunitas" : "Pemantauan Sekolah"} PEMANTIK &middot;{" "}
            {subjectLabel} ({levelRangeText})
          </p>
          <h1 className={styles.pageTitle}>{scopeTitle}</h1>
          <div className={styles.metaRow}>
            <span className={styles.metaItem}>
              <span
                className={styles.dot}
                style={{ backgroundColor: "#0874aa" }}
                aria-hidden="true"
              />
              <span>
                <strong style={{ color: "#102e50" }}>Tahap 1:</strong>{" "}
                {phase1 ? formatPhaseLabel(phase1) : "Belum ada fase"} ({tenantName})
              </span>
            </span>

            {mode === "longitudinal" && phase2 ? (
              <span className={styles.metaItem}>
                <span
                  className={styles.dot}
                  style={{ backgroundColor: "#f2af3e" }}
                  aria-hidden="true"
                />
                <span>
                  <strong style={{ color: "#102e50" }}>Tahap 2:</strong>{" "}
                  {formatPhaseLabel(phase2)}
                </span>
              </span>
            ) : (
              <span className={styles.pillBaseline}>Mode Baseline (1 Fase)</span>
            )}

            {mode === "longitudinal" && (onlyPhase1Count > 0 || onlyPhase2Count > 0) && (
              <span style={{ fontVariantNumeric: "tabular-nums", color: "#64748b" }}>
                Kohort berpasangan:{" "}
                <strong style={{ color: "#102e50" }}>
                  {matchedCount.toLocaleString("id-ID")}
                </strong>{" "}
                anak
                {onlyPhase1Count > 0 ? ` · hanya T1: ${onlyPhase1Count}` : ""}
                {onlyPhase2Count > 0 ? ` · hanya T2: ${onlyPhase2Count}` : ""}
              </span>
            )}

            {isAnonymous && (
              <span className={styles.pillAnon}>Mode Anonim Aktif</span>
            )}
          </div>
        </div>

        {/* Kontrol Tampilan Angka & Mode Anonim */}
        <div className={styles.headerActions}>
          <div className={styles.controlGroup}>
            <span className={styles.controlLabel}>Tampilan angka:</span>
            <div
              role="group"
              aria-label="Pilih tampilan angka persen atau jumlah anak"
              className={styles.segmented}
            >
              <button
                type="button"
                aria-pressed={displayMode === "pct"}
                onClick={() => onDisplayModeChange("pct")}
                className={`${styles.segBtn} ${
                  displayMode === "pct" ? styles.segBtnActive : ""
                }`}
              >
                Persen (%)
              </button>
              <button
                type="button"
                aria-pressed={displayMode === "count"}
                onClick={() => onDisplayModeChange("count")}
                className={`${styles.segBtn} ${
                  displayMode === "count" ? styles.segBtnActive : ""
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
            className={`${styles.btnToggleAnon} ${
              isAnonymous ? styles.btnToggleAnonActive : ""
            }`}
            title="Samarkan nama asli dan NISN siswa untuk kebutuhan paparan publik"
          >
            <svg
              width="15"
              height="15"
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

      {/* Panel Filter */}
      <div className={styles.filterBox}>
        <div className={styles.filterRowPrimary}>
          <div className={styles.fieldGroup}>
            <label htmlFor="capaian-filter-category" className={styles.fieldLabel}>
              Kategori Ujian
            </label>
            <select
              id="capaian-filter-category"
              value={selectedCategoryId}
              disabled={isLoadingCategory || categories.length === 0}
              onChange={(e) => onCategoryChange(e.target.value)}
              className={styles.selectInput}
            >
              {categories.map((cat) => (
                <option key={cat.id} value={cat.id}>
                  {cat.name} ({cat.subjectArea === "literasi" ? "Literasi" : "Numerasi"} ·{" "}
                  {cat.levels.length} Level)
                </option>
              ))}
            </select>
          </div>

          <div className={styles.fieldGroup}>
            <label htmlFor="capaian-filter-phase1" className={styles.fieldLabel}>
              Fase Awal (Tahap 1)
            </label>
            <select
              id="capaian-filter-phase1"
              value={phase1 ?? ""}
              disabled={isLoadingCategory || phases.length === 0}
              onChange={(e) => onPhase1Change(e.target.value)}
              className={styles.selectInput}
            >
              {phases.length === 0 ? (
                <option value="">Belum ada fase</option>
              ) : (
                phases.map((p) => (
                  <option key={p} value={p}>
                    {formatPhaseLabel(p)}
                  </option>
                ))
              )}
            </select>
          </div>

          <div className={styles.fieldGroup}>
            <label htmlFor="capaian-filter-phase2" className={styles.fieldLabel}>
              Fase Pembanding (Tahap 2)
            </label>
            <select
              id="capaian-filter-phase2"
              value={phase2 ?? "__none__"}
              disabled={isLoadingCategory || phase2Candidates.length === 0}
              onChange={(e) =>
                onPhase2Change(e.target.value === "__none__" ? null : e.target.value)
              }
              className={styles.selectInput}
            >
              <option value="__none__">
                {phase2Candidates.length === 0
                  ? "Menunggu fase berikutnya (Mode Baseline)"
                  : "Tanpa pembanding (Mode Baseline 1 Fase)"}
              </option>
              {phase2Candidates.map((p) => (
                <option key={p} value={p}>
                  {formatPhaseLabel(p)}
                </option>
              ))}
            </select>
          </div>
        </div>

        <div
          className={
            scope === "community"
              ? styles.filterRowCommunity
              : styles.filterRowSchool
          }
        >
          {scope === "community" && (
            <>
              <div className={styles.fieldGroup}>
                <label htmlFor="capaian-filter-city" className={styles.fieldLabel}>
                  Kabupaten / Kota
                </label>
                <select
                  id="capaian-filter-city"
                  value={filters.cityKey}
                  disabled={isLoadingCategory}
                  onChange={(e) => onFilterChange("cityKey", e.target.value)}
                  className={styles.selectInput}
                >
                  <option value="all">Semua Wilayah ({cityOptions.length})</option>
                  {cityOptions.map((opt) => (
                    <option key={opt.value} value={opt.value}>
                      {opt.label}
                    </option>
                  ))}
                </select>
              </div>

              <div className={styles.fieldGroup}>
                <label htmlFor="capaian-filter-school" className={styles.fieldLabel}>
                  Sekolah (Alfabetis)
                </label>
                <select
                  id="capaian-filter-school"
                  value={filters.schoolId}
                  disabled={isLoadingCategory}
                  onChange={(e) => onFilterChange("schoolId", e.target.value)}
                  className={styles.selectInput}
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
            <div className={styles.fieldGroup}>
              <label htmlFor="capaian-filter-rombel" className={styles.fieldLabel}>
                Kelas / Rombel
              </label>
              <select
                id="capaian-filter-rombel"
                value={filters.classId}
                disabled={isLoadingCategory}
                onChange={(e) => onFilterChange("classId", e.target.value)}
                className={styles.selectInput}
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

          <div className={styles.fieldGroup}>
            <label htmlFor="capaian-filter-gender" className={styles.fieldLabel}>
              Gender
            </label>
            <select
              id="capaian-filter-gender"
              value={filters.genderKey}
              disabled={isLoadingCategory}
              onChange={(e) => onFilterChange("genderKey", e.target.value)}
              className={styles.selectInput}
            >
              <option value="all">Semua Gender</option>
              {genderOptions.map((opt) => (
                <option key={opt.value} value={opt.value}>
                  {opt.label}
                </option>
              ))}
            </select>
          </div>

          <div className={styles.fieldGroup}>
            <label htmlFor="capaian-filter-ses" className={styles.fieldLabel}>
              Status Sosial Ekonomi (SES)
            </label>
            <select
              id="capaian-filter-ses"
              value={filters.sesKey}
              disabled={isLoadingCategory}
              onChange={(e) => onFilterChange("sesKey", e.target.value)}
              className={styles.selectInput}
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
            <div className={styles.fieldGroup}>
              <label
                htmlFor="capaian-filter-classgroup"
                className={styles.fieldLabel}
              >
                Kelompok Kelas
              </label>
              <select
                id="capaian-filter-classgroup"
                value={filters.classGroupKey}
                disabled={isLoadingCategory}
                onChange={(e) => onFilterChange("classGroupKey", e.target.value)}
                className={styles.selectInput}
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

          <div className={styles.scopeActionCell}>
            <span className={styles.scopeCount}>
              N = {activeScopedCount.toLocaleString("id-ID")} anak
            </span>
            <button
              type="button"
              onClick={onResetFilters}
              disabled={!hasActiveFilters || isLoadingCategory}
              className={styles.btnSecondary}
            >
              Reset
            </button>
          </div>
        </div>
      </div>

      {/* Legenda Skala Level Dinamis */}
      {levels.length > 0 && (
        <div className={styles.legendStrip}>
          <div className={styles.legendItems}>
            <span className={styles.legendTitle}>Skala Level {subjectLabel}:</span>
            {levels.map((lv) => (
              <span key={lv.levelNumber} className={styles.legendChip}>
                <span
                  className={styles.legendSwatch}
                  style={{ backgroundColor: lv.color }}
                  aria-hidden="true"
                />
                <span>
                  <strong style={{ color: "#102e50" }}>{lv.shortLabel}</strong>{" "}
                  {lv.label}
                </span>
              </span>
            ))}
          </div>
          <span className={styles.legendNote}>
            Pelaporan berbasis label level (tanpa kategori lulus/gagal)
          </span>
        </div>
      )}
    </header>
  );
}
