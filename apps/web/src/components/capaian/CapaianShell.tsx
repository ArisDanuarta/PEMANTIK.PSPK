"use client";

import React, { useCallback, useMemo, useRef, useState } from "react";
import { getCapaianCategoryDataAction } from "@/app/actions/capaian";
import {
  buildDivergingRows,
  buildEquitySections,
  buildReflectiveNotes,
  computeCapaianStats,
  filterPairedRecords,
  pairStudentPhases,
} from "@/lib/capaian/aggregate";
import {
  CLASS_GROUP_LABELS,
  CLASS_GROUP_ORDER,
  GENDER_LABELS,
  GENDER_ORDER,
  SES_LABELS,
  SES_ORDER,
} from "@/lib/capaian/normalize";
import {
  buildLevelScale,
  getAvailableThresholds,
  getDefaultThreshold,
} from "@/lib/capaian/palette";
import {
  DEFAULT_CAPAIAN_FILTERS,
  type CapaianDatasetPayload,
  type CapaianFilterState,
  type CapaianInitialPayload,
  type DisplayMode,
  type DivergingDimension,
  type TrajectoryFilterKey,
} from "@/lib/capaian/types";
import CapaianHeaderFilters, {
  type SelectOptionItem,
} from "./CapaianHeaderFilters";
import CapaianKpiStrip from "./CapaianKpiStrip";
import CapaianSkeleton from "./CapaianSkeleton";
import DivergingLevelChart from "./DivergingLevelChart";
import EquityDumbbellChart from "./EquityDumbbellChart";
import IndividualTrajectoryList from "./IndividualTrajectoryList";
import ReflectiveNotesAndLegend from "./ReflectiveNotesAndLegend";
import SankeyFlowChart from "./SankeyFlowChart";
import styles from "./capaian.module.css";

interface CapaianShellProps {
  initialData: CapaianInitialPayload;
}

function getDefaultPhasePair(phases: string[]): {
  phase1: string | null;
  phase2: string | null;
} {
  if (phases.length === 0) return { phase1: null, phase2: null };
  if (phases.length === 1) return { phase1: phases[0], phase2: null };
  return { phase1: phases[0], phase2: phases[phases.length - 1] };
}

export default function CapaianShell({ initialData }: CapaianShellProps) {
  const { scope, tenantName, categories } = initialData;

  const [selectedCategoryId, setSelectedCategoryId] = useState<string>(
    initialData.initialDataset?.categoryId ?? categories[0]?.id ?? ""
  );
  const [dataset, setDataset] = useState<CapaianDatasetPayload | null>(
    initialData.initialDataset
  );
  const [isLoadingCategory, setIsLoadingCategory] = useState(false);
  const [errorMessage, setErrorMessage] = useState<string | null>(null);

  const initialPhases = initialData.initialDataset?.phases ?? [];
  const defaultPhases = getDefaultPhasePair(initialPhases);
  const [phase1, setPhase1] = useState<string | null>(defaultPhases.phase1);
  const [phase2, setPhase2] = useState<string | null>(defaultPhases.phase2);

  const [displayMode, setDisplayMode] = useState<DisplayMode>("pct");
  const [isAnonymous, setIsAnonymous] = useState(false);
  const [filters, setFilters] = useState<CapaianFilterState>(
    DEFAULT_CAPAIAN_FILTERS
  );

  const [g1DimensionOverride, setG1DimensionOverride] =
    useState<DivergingDimension | null>(null);
  const [thresholdOverride, setThresholdOverride] = useState<number | null>(null);
  const [g4Filter, setG4Filter] = useState<TrajectoryFilterKey>("all");

  // Proteksi race condition agar hasil fetch lama tidak menimpa kategori terbaru
  const requestCounterRef = useRef(0);

  const loadCategory = useCallback(async (categoryId: string) => {
    if (!categoryId) return;
    const reqId = ++requestCounterRef.current;
    setSelectedCategoryId(categoryId);
    setIsLoadingCategory(true);
    setErrorMessage(null);

    const res = await getCapaianCategoryDataAction(categoryId);
    if (reqId !== requestCounterRef.current) return;

    if (!res.ok) {
      setErrorMessage(res.error);
      setIsLoadingCategory(false);
      return;
    }

    const nextPhases = getDefaultPhasePair(res.data.phases);
    setDataset(res.data);
    setPhase1(nextPhases.phase1);
    setPhase2(nextPhases.phase2);
    setFilters(DEFAULT_CAPAIAN_FILTERS);
    setG1DimensionOverride(null);
    setThresholdOverride(null);
    setG4Filter("all");
    setIsLoadingCategory(false);
  }, []);

  const levels = useMemo(() => {
    if (!dataset) return [];
    return buildLevelScale(dataset.levels, dataset.subjectArea);
  }, [dataset]);

  const thresholdOptions = useMemo(
    () => getAvailableThresholds(levels),
    [levels]
  );

  const activeThreshold = useMemo(() => {
    if (
      thresholdOverride !== null &&
      thresholdOptions.some((t) => t.value === thresholdOverride)
    ) {
      return thresholdOverride;
    }
    return getDefaultThreshold(levels);
  }, [levels, thresholdOptions, thresholdOverride]);

  const pairedDataset = useMemo(() => {
    if (!dataset) {
      return pairStudentPhases([], null, null, scope);
    }
    return pairStudentPhases(dataset.rows, phase1, phase2, scope);
  }, [dataset, phase1, phase2, scope]);

  // Opsi dropdown cascading
  const cityOptions: SelectOptionItem[] = useMemo(() => {
    const map = new Map<string, string>();
    for (const r of pairedDataset.records) {
      if (!map.has(r.cityKey)) map.set(r.cityKey, r.cityLabel);
    }
    return Array.from(map.entries())
      .map(([value, label]) => ({ value, label }))
      .sort((a, b) => a.label.localeCompare(b.label, "id"));
  }, [pairedDataset.records]);

  const schoolOptions: SelectOptionItem[] = useMemo(() => {
    const map = new Map<string, string>();
    for (const r of pairedDataset.records) {
      if (filters.cityKey !== "all" && r.cityKey !== filters.cityKey) continue;
      if (!map.has(r.schoolId)) map.set(r.schoolId, r.schoolName);
    }
    return Array.from(map.entries())
      .map(([value, label]) => ({ value, label }))
      .sort((a, b) => a.label.localeCompare(b.label, "id"));
  }, [pairedDataset.records, filters.cityKey]);

  const rombelOptions: SelectOptionItem[] = useMemo(() => {
    const map = new Map<string, { label: string; grade: number }>();
    for (const r of pairedDataset.records) {
      const key = r.classId ?? "__no_class__";
      if (!map.has(key)) {
        map.set(key, { label: r.rombelLabel, grade: r.grade ?? 999 });
      }
    }
    return Array.from(map.entries())
      .sort(
        ([, a], [, b]) =>
          a.grade - b.grade || a.label.localeCompare(b.label, "id")
      )
      .map(([value, item]) => ({ value, label: item.label }));
  }, [pairedDataset.records]);

  const classGroupOptions: SelectOptionItem[] = useMemo(() => {
    const present = new Set(pairedDataset.records.map((r) => r.classGroupKey));
    return CLASS_GROUP_ORDER.filter((k) => present.has(k)).map((k) => ({
      value: k,
      label: CLASS_GROUP_LABELS[k],
    }));
  }, [pairedDataset.records]);

  const genderOptions: SelectOptionItem[] = useMemo(() => {
    const present = new Set(pairedDataset.records.map((r) => r.genderKey));
    return GENDER_ORDER.filter((k) => present.has(k)).map((k) => ({
      value: k,
      label: GENDER_LABELS[k],
    }));
  }, [pairedDataset.records]);

  const sesOptions: SelectOptionItem[] = useMemo(() => {
    const present = new Set(pairedDataset.records.map((r) => r.sesKey));
    return SES_ORDER.filter((k) => present.has(k)).map((k) => ({
      value: k,
      label: SES_LABELS[k],
    }));
  }, [pairedDataset.records]);

  // Smart default dimensi Grafik 1: jika komunitas hanya punya <= 1 wilayah (mis. semua Wilayah Belum Diisi),
  // tampilkan dimensi Sekolah (alfabetis) agar langsung memberi wawasan perbandingan nyata
  const g1Dimension: DivergingDimension = useMemo(() => {
    if (g1DimensionOverride) return g1DimensionOverride;
    if (scope === "school") return "rombel";
    return cityOptions.length > 1 ? "kabupaten" : "sekolah";
  }, [g1DimensionOverride, scope, cityOptions.length]);

  const scopedRecords = useMemo(
    () => filterPairedRecords(pairedDataset.records, filters),
    [pairedDataset.records, filters]
  );

  const stats = useMemo(
    () =>
      computeCapaianStats(
        scopedRecords,
        levels,
        activeThreshold,
        pairedDataset.mode
      ),
    [scopedRecords, levels, activeThreshold, pairedDataset.mode]
  );

  // Disiapkan untuk Grafik 1-4 dan Catatan Reflektif (akan dipasang pada Task 4 & Task 5)
  const divergingData = useMemo(
    () =>
      buildDivergingRows(
        scopedRecords,
        stats,
        levels,
        g1Dimension,
        filters,
        activeThreshold,
        pairedDataset.mode
      ),
    [scopedRecords, stats, levels, g1Dimension, filters, activeThreshold, pairedDataset.mode]
  );

  const equitySections = useMemo(
    () =>
      buildEquitySections(
        pairedDataset.records,
        scopedRecords,
        levels,
        scope,
        filters,
        activeThreshold,
        pairedDataset.mode
      ),
    [pairedDataset.records, scopedRecords, levels, scope, filters, activeThreshold, pairedDataset.mode]
  );

  const reflectiveNotes = useMemo(
    () => buildReflectiveNotes(scopedRecords, stats, levels, activeThreshold),
    [scopedRecords, stats, levels, activeThreshold]
  );

  const handleFilterChange = useCallback(
    <K extends keyof CapaianFilterState>(key: K, value: CapaianFilterState[K]) => {
      setFilters((prev) => {
        const next = { ...prev, [key]: value };
        if (key === "cityKey") {
          next.schoolId = "all";
        }
        if (key === "schoolId" && value !== "all") {
          const sample = pairedDataset.records.find((r) => r.schoolId === value);
          if (sample) next.cityKey = sample.cityKey;
        }
        return next;
      });
    },
    [pairedDataset.records]
  );

  const handlePhase1Change = useCallback(
    (nextPhase1: string) => {
      setPhase1(nextPhase1);
      if (phase2 === nextPhase1) {
        const fallback = (dataset?.phases ?? []).find((p) => p !== nextPhase1) ?? null;
        setPhase2(fallback);
      }
      setG4Filter("all");
    },
    [dataset?.phases, phase2]
  );

  const handlePhase2Change = useCallback((nextPhase2: string | null) => {
    setPhase2(nextPhase2);
    setG4Filter("all");
  }, []);

  const hasActiveFilters = useMemo(
    () =>
      filters.cityKey !== "all" ||
      filters.schoolId !== "all" ||
      filters.classGroupKey !== "all" ||
      filters.classId !== "all" ||
      filters.genderKey !== "all" ||
      filters.sesKey !== "all",
    [filters]
  );

  const handleToggleRowFilter = useCallback(
    (filterKey: keyof CapaianFilterState, id: string) => {
      setFilters((prev) => {
        const nextVal = prev[filterKey] === id ? "all" : id;
        const next = { ...prev, [filterKey]: nextVal };
        if (filterKey === "cityKey") {
          next.schoolId = "all";
        }
        if (filterKey === "schoolId" && nextVal !== "all") {
          const sample = pairedDataset.records.find((r) => r.schoolId === nextVal);
          if (sample) next.cityKey = sample.cityKey;
        }
        return next;
      });
    },
    [pairedDataset.records]
  );

  const handleResetFilters = useCallback(() => {
    setFilters(DEFAULT_CAPAIAN_FILTERS);
    setG4Filter("all");
  }, []);

  const handleJumpToPriority = useCallback(() => {
    if (pairedDataset.mode === "longitudinal") {
      if (stats.stayMin > 0 && stats.down > 0) setG4Filter("prioritas");
      else if (stats.stayMin > 0) setG4Filter("stay_min");
      else if (stats.down > 0) setG4Filter("down");
      else setG4Filter("prioritas");
    } else {
      setG4Filter("prioritas");
    }
    const targetEl = document.getElementById("trajectory-section");
    if (targetEl) {
      const prefersReduced =
        typeof window !== "undefined" &&
        window.matchMedia("(prefers-reduced-motion: reduce)").matches;
      targetEl.scrollIntoView({
        behavior: prefersReduced ? "auto" : "smooth",
        block: "start",
      });
    }
  }, [pairedDataset.mode, stats.down, stats.stayMin]);

  // Empty state jika komunitas/sekolah belum memiliki sesi ujian selesai sama sekali
  if (categories.length === 0) {
    return (
      <div className={styles.root}>
        <div className={styles.emptyCard}>
          <div className={styles.emptyIconWrap}>
            <svg
              width="24"
              height="24"
              viewBox="0 0 24 24"
              fill="none"
              stroke="currentColor"
              strokeWidth="1.75"
              strokeLinecap="round"
              strokeLinejoin="round"
              aria-hidden="true"
            >
              <path d="M3 3v18h18" />
              <path d="m19 9-5 5-4-4-3 3" />
            </svg>
          </div>
          <h2 className={styles.cardTitle}>
            Belum Ada Data Capaian &amp; Perkembangan
          </h2>
          <p className={styles.cardSubtitle} style={{ maxWidth: 460 }}>
            Halaman ini akan menampilkan peta distribusi level, alur perpindahan anak, dan peta pemerataan setelah minimal satu sesi asesmen selesai dikerjakan di{" "}
            {scope === "community" ? "sekolah binaan komunitas ini" : "sekolah ini"}.
          </p>
        </div>
      </div>
    );
  }

  return (
    <div className={styles.root}>
      <CapaianHeaderFilters
        scope={scope}
        tenantName={tenantName}
        categories={categories}
        selectedCategoryId={selectedCategoryId}
        subjectArea={dataset?.subjectArea ?? categories[0]?.subjectArea ?? "numerasi"}
        levels={levels}
        phases={dataset?.phases ?? []}
        phase1={phase1}
        phase2={phase2}
        mode={pairedDataset.mode}
        matchedCount={stats.matchedCount}
        onlyPhase1Count={stats.onlyPhase1Count}
        onlyPhase2Count={stats.onlyPhase2Count}
        activeScopedCount={stats.totalScoped}
        displayMode={displayMode}
        isAnonymous={isAnonymous}
        isLoadingCategory={isLoadingCategory}
        filters={filters}
        hasActiveFilters={hasActiveFilters}
        cityOptions={cityOptions}
        schoolOptions={schoolOptions}
        rombelOptions={rombelOptions}
        classGroupOptions={classGroupOptions}
        genderOptions={genderOptions}
        sesOptions={sesOptions}
        onCategoryChange={loadCategory}
        onPhase1Change={handlePhase1Change}
        onPhase2Change={handlePhase2Change}
        onDisplayModeChange={setDisplayMode}
        onToggleAnonymous={() => setIsAnonymous((prev) => !prev)}
        onFilterChange={handleFilterChange}
        onResetFilters={handleResetFilters}
      />

      {errorMessage && (
        <div role="alert" className={styles.alertError}>
          <span>{errorMessage}</span>
          <button
            type="button"
            onClick={() => loadCategory(selectedCategoryId)}
            className={styles.btnDanger}
          >
            Coba Lagi
          </button>
        </div>
      )}

      {isLoadingCategory ? (
        <CapaianSkeleton />
      ) : (
        <>
          <CapaianKpiStrip
            stats={stats}
            displayMode={displayMode}
            phase1Label={phase1}
          />

          <DivergingLevelChart
            scope={scope}
            mode={pairedDataset.mode}
            phase1Label={phase1}
            phase2Label={phase2}
            levels={levels}
            overallStats={stats}
            chartData={divergingData}
            dimension={g1Dimension}
            thresholdLevel={activeThreshold}
            thresholdOptions={thresholdOptions}
            displayMode={displayMode}
            filters={filters}
            onDimensionChange={setG1DimensionOverride}
            onThresholdChange={setThresholdOverride}
            onToggleRowFilter={handleToggleRowFilter}
          />

          {/* Baris Analitik 2 Kolom: Grafik 2 (Sankey/Komposisi) & Grafik 3 (Equity Dumbbell) */}
          <div className={styles.twoColGrid}>
            <SankeyFlowChart
              mode={pairedDataset.mode}
              phase1Label={phase1}
              phase2Label={phase2}
              levels={levels}
              stats={stats}
              thresholdLevel={activeThreshold}
              displayMode={displayMode}
            />

            <EquityDumbbellChart
              scope={scope}
              mode={pairedDataset.mode}
              phase1Label={phase1}
              phase2Label={phase2}
              thresholdLevel={activeThreshold}
              sections={equitySections}
            />
          </div>

          {/* Grafik 4: Peta Panah Capaian Individu */}
          <IndividualTrajectoryList
            scope={scope}
            mode={pairedDataset.mode}
            phase1Label={phase1}
            phase2Label={phase2}
            records={scopedRecords}
            levels={levels}
            stats={stats}
            thresholdLevel={activeThreshold}
            isAnonymous={isAnonymous}
            activeFilter={g4Filter}
            onFilterChange={setG4Filter}
          />

          {/* Catatan Reflektif & Keterangan Level Dinamis */}
          <ReflectiveNotesAndLegend
            subjectArea={
              dataset?.subjectArea ?? categories[0]?.subjectArea ?? "numerasi"
            }
            levels={levels}
            notes={reflectiveNotes}
            onJumpToPriority={handleJumpToPriority}
          />
        </>
      )}
    </div>
  );
}
