import {
  buildAnonCode,
  CLASS_GROUP_LABELS,
  CLASS_GROUP_ORDER,
  formatRombelLabel,
  GENDER_LABELS,
  GENDER_ORDER,
  getClassGroup,
  normalizeCityName,
  normalizeGender,
  normalizeSesClass,
  SES_LABELS,
  SES_ORDER,
  SES_SHORT_LABELS,
} from "./normalize";
import type {
  CapaianFilterState,
  CapaianLevelScaleItem,
  CapaianMode,
  CapaianScope,
  CapaianStats,
  DivergingChartData,
  DivergingDimension,
  DivergingRow,
  EquityItem,
  EquitySection,
  PairedDatasetResult,
  PairedStudentRecord,
  ReflectiveNotes,
  SankeyFlow,
  SesBucketKey,
  StudentPhaseBestRow,
} from "./types";

export function formatIdNumber(val: number, decimals = 1): string {
  if (!Number.isFinite(val)) return "0";
  const rounded = Number(val.toFixed(decimals));
  return String(rounded).replace(".", ",");
}

export function formatIdPercent(count: number, total: number, decimals = 1): string {
  if (total <= 0) return "0%";
  return `${formatIdNumber((count / total) * 100, decimals)}%`;
}

/**
 * Memasangkan baris capaian terbaik per siswa lintas 1 atau 2 fase.
 * Jika data sumber masih berisi duplikat (studentId, phase), fungsi ini mengambil MAX(bestLevelNumber).
 */
export function pairStudentPhases(
  rows: StudentPhaseBestRow[],
  phase1: string | null,
  phase2: string | null,
  scope: CapaianScope
): PairedDatasetResult {
  const effectivePhase1 = phase1 || null;
  const effectivePhase2 =
    phase2 && effectivePhase1 && phase2 !== effectivePhase1 ? phase2 : null;
  const mode: CapaianMode = effectivePhase2 ? "longitudinal" : "baseline";

  if (!effectivePhase1) {
    return {
      mode: "baseline",
      phase1: null,
      phase2: null,
      records: [],
      matchedCount: 0,
      onlyPhase1Count: 0,
      onlyPhase2Count: 0,
    };
  }

  interface AccStudent {
    meta: StudentPhaseBestRow;
    t1: number | null;
    t2: number | null;
  }

  const byStudent = new Map<string, AccStudent>();

  for (const row of rows) {
    if (row.phase !== effectivePhase1 && row.phase !== effectivePhase2) {
      continue;
    }
    if (!Number.isFinite(row.bestLevelNumber)) continue;

    let entry = byStudent.get(row.studentId);
    if (!entry) {
      entry = { meta: row, t1: null, t2: null };
      byStudent.set(row.studentId, entry);
    } else if (row.phase === effectivePhase2) {
      // Gunakan metadata profil terbaru (kelas/SES pada fase pembanding jika tersedia)
      entry.meta = row;
    }

    if (row.phase === effectivePhase1) {
      entry.t1 =
        entry.t1 === null
          ? row.bestLevelNumber
          : Math.max(entry.t1, row.bestLevelNumber);
    } else if (effectivePhase2 && row.phase === effectivePhase2) {
      entry.t2 =
        entry.t2 === null
          ? row.bestLevelNumber
          : Math.max(entry.t2, row.bestLevelNumber);
    }
  }

  // Urut deterministik sebelum penomoran kode anonim agar kode selalu stabil
  const sortedEntries = Array.from(byStudent.values()).sort((a, b) => {
    const cityCmp = (a.meta.schoolCity ?? "").localeCompare(b.meta.schoolCity ?? "", "id");
    if (cityCmp !== 0) return cityCmp;
    const schoolCmp = a.meta.schoolName.localeCompare(b.meta.schoolName, "id");
    if (schoolCmp !== 0) return schoolCmp;
    return a.meta.studentId.localeCompare(b.meta.studentId);
  });

  // Counter urutan anonim per prefix kota agar rapi (PALI-001, PALI-002, ...)
  const citySeqCounter = new Map<string, number>();

  let matchedCount = 0;
  let onlyPhase1Count = 0;
  let onlyPhase2Count = 0;

  const records: PairedStudentRecord[] = sortedEntries.map(({ meta, t1, t2 }) => {
    const city = normalizeCityName(meta.schoolCity);
    const genderKey = normalizeGender(meta.gender);
    const sesKey = normalizeSesClass(meta.sesClass);
    const classGroup = getClassGroup(meta.grade);
    const rombelLabel = formatRombelLabel(meta.grade, meta.className);

    const counterKey = scope === "school" ? "__school__" : city.key;
    const nextIdx = citySeqCounter.get(counterKey) ?? 0;
    citySeqCounter.set(counterKey, nextIdx + 1);
    const anonCode = buildAnonCode(nextIdx, city.label, scope);

    let cohortStatus: "matched" | "only_phase1" | "only_phase2";
    if (t1 !== null && t2 !== null) {
      cohortStatus = "matched";
      matchedCount++;
    } else if (t1 !== null) {
      cohortStatus = "only_phase1";
      onlyPhase1Count++;
    } else {
      cohortStatus = "only_phase2";
      onlyPhase2Count++;
    }

    return {
      studentId: meta.studentId,
      realName: meta.studentName.trim() || "Tanpa Nama",
      nisn: meta.nisn?.trim() || null,
      anonCode,
      schoolId: meta.schoolId,
      schoolName: meta.schoolName.trim() || "Sekolah Tanpa Nama",
      cityKey: city.key,
      cityLabel: city.label,
      classId: meta.classId,
      rombelLabel,
      grade: meta.grade,
      classGroupKey: classGroup.key,
      classGroupLabel: classGroup.label,
      genderKey,
      genderLabel: GENDER_LABELS[genderKey],
      sesKey,
      sesLabel: SES_LABELS[sesKey],
      sesShortLabel: SES_SHORT_LABELS[sesKey],
      t1,
      t2,
      diff: t1 !== null && t2 !== null ? t2 - t1 : null,
      cohortStatus,
    };
  });

  return {
    mode,
    phase1: effectivePhase1,
    phase2: effectivePhase2,
    records,
    matchedCount,
    onlyPhase1Count,
    onlyPhase2Count,
  };
}

export function filterPairedRecords(
  records: PairedStudentRecord[],
  filters: Partial<CapaianFilterState>
): PairedStudentRecord[] {
  const cityKey = filters.cityKey ?? "all";
  const schoolId = filters.schoolId ?? "all";
  const classGroupKey = filters.classGroupKey ?? "all";
  const classId = filters.classId ?? "all";
  const genderKey = filters.genderKey ?? "all";
  const sesKey = filters.sesKey ?? "all";

  return records.filter((rec) => {
    if (cityKey !== "all" && rec.cityKey !== cityKey) return false;
    if (schoolId !== "all" && rec.schoolId !== schoolId) return false;
    if (classGroupKey !== "all" && rec.classGroupKey !== classGroupKey) return false;
    if (classId !== "all" && (rec.classId ?? "__no_class__") !== classId) return false;
    if (genderKey !== "all" && rec.genderKey !== genderKey) return false;
    if (sesKey !== "all" && rec.sesKey !== sesKey) return false;
    return true;
  });
}

function clampToScale(levelNum: number, levelNumbers: number[]): number {
  if (levelNumbers.length === 0) return levelNum;
  if (levelNumbers.includes(levelNum)) return levelNum;
  // Jika ada data historis di luar rentang level kategori saat ini, petakan ke ujung terdekat
  if (levelNum < levelNumbers[0]) return levelNumbers[0];
  if (levelNum > levelNumbers[levelNumbers.length - 1]) {
    return levelNumbers[levelNumbers.length - 1];
  }
  return levelNumbers.reduce((prev, curr) =>
    Math.abs(curr - levelNum) < Math.abs(prev - levelNum) ? curr : prev
  );
}

/**
 * Menghitung statistik agregat secara dinamis untuk jumlah level berapa pun.
 * Pada mode longitudinal, seluruh perbandingan T1 vs T2 memakai kohort berpasangan (matched)
 * agar denominator N konsisten.
 */
export function computeCapaianStats(
  scopedRecords: PairedStudentRecord[],
  levels: CapaianLevelScaleItem[],
  thresholdLevel: number,
  mode: CapaianMode
): CapaianStats {
  const levelNumbers = levels.map((l) => l.levelNumber);
  const minLevel = levelNumbers[0] ?? 0;
  const maxLevel = levelNumbers[levelNumbers.length - 1] ?? 0;

  const t1Counts: Record<number, number> = {};
  const t2Counts: Record<number, number> = {};
  for (const lv of levelNumbers) {
    t1Counts[lv] = 0;
    t2Counts[lv] = 0;
  }

  let matchedCount = 0;
  let onlyPhase1Count = 0;
  let onlyPhase2Count = 0;

  for (const r of scopedRecords) {
    if (r.cohortStatus === "matched") matchedCount++;
    else if (r.cohortStatus === "only_phase1") onlyPhase1Count++;
    else onlyPhase2Count++;
  }

  const activeRecords =
    mode === "longitudinal"
      ? scopedRecords.filter((r) => r.cohortStatus === "matched")
      : scopedRecords.filter((r) => r.t1 !== null);

  const n = activeRecords.length;
  const flowMap = new Map<string, number>();

  let sumT1 = 0;
  let sumT2 = 0;
  let up = 0;
  let stayMin = 0;
  let stayOther = 0;
  let down = 0;

  for (const r of activeRecords) {
    if (r.t1 === null) continue;
    const t1 = clampToScale(r.t1, levelNumbers);
    t1Counts[t1] = (t1Counts[t1] ?? 0) + 1;
    sumT1 += t1;

    if (mode === "longitudinal" && r.t2 !== null) {
      const t2 = clampToScale(r.t2, levelNumbers);
      t2Counts[t2] = (t2Counts[t2] ?? 0) + 1;
      sumT2 += t2;

      const key = `${t1}:${t2}`;
      flowMap.set(key, (flowMap.get(key) ?? 0) + 1);

      const diff = t2 - t1;
      if (diff > 0) up++;
      else if (diff < 0) down++;
      else if (t1 === minLevel) stayMin++;
      else stayOther++;
    }
  }

  const flows: SankeyFlow[] = [];
  for (const [key, count] of flowMap.entries()) {
    const [fromStr, toStr] = key.split(":");
    flows.push({ from: Number(fromStr), to: Number(toStr), count });
  }

  const reachCount = (counts: Record<number, number>, minTarget: number): number => {
    let total = 0;
    for (const lv of levelNumbers) {
      if (lv >= minTarget) total += counts[lv] ?? 0;
    }
    return total;
  };

  const meanT1 = n > 0 ? sumT1 / n : 0;
  const meanT2 = mode === "longitudinal" ? (n > 0 ? sumT2 / n : 0) : null;
  const deltaMean = meanT2 !== null ? meanT2 - meanT1 : null;

  const t1ReachCount = reachCount(t1Counts, thresholdLevel);
  const t2ReachCount =
    mode === "longitudinal" ? reachCount(t2Counts, thresholdLevel) : null;
  const t1ReachPct = n > 0 ? (t1ReachCount / n) * 100 : 0;
  const t2ReachPct =
    t2ReachCount !== null ? (n > 0 ? (t2ReachCount / n) * 100 : 0) : null;
  const deltaReachPct = t2ReachPct !== null ? t2ReachPct - t1ReachPct : null;
  const deltaReachCount =
    t2ReachCount !== null ? t2ReachCount - t1ReachCount : null;

  const kpiReach1Level = levels[1]?.levelNumber ?? null;
  const kpiReach2Level = levels[2]?.levelNumber ?? null;

  const kpiReach1T1Count =
    kpiReach1Level !== null ? reachCount(t1Counts, kpiReach1Level) : 0;
  const kpiReach1T2Count =
    mode === "longitudinal" && kpiReach1Level !== null
      ? reachCount(t2Counts, kpiReach1Level)
      : null;
  const kpiReach1T1Pct = n > 0 ? (kpiReach1T1Count / n) * 100 : 0;
  const kpiReach1T2Pct =
    kpiReach1T2Count !== null ? (n > 0 ? (kpiReach1T2Count / n) * 100 : 0) : null;

  const kpiReach2T1Count =
    kpiReach2Level !== null ? reachCount(t1Counts, kpiReach2Level) : 0;
  const kpiReach2T2Count =
    mode === "longitudinal" && kpiReach2Level !== null
      ? reachCount(t2Counts, kpiReach2Level)
      : null;
  const kpiReach2T1Pct = n > 0 ? (kpiReach2T1Count / n) * 100 : 0;
  const kpiReach2T2Pct =
    kpiReach2T2Count !== null ? (n > 0 ? (kpiReach2T2Count / n) * 100 : 0) : null;

  const priorityCount =
    mode === "longitudinal" ? stayMin + down : (t1Counts[minLevel] ?? 0);

  return {
    mode,
    totalScoped: n,
    matchedCount,
    onlyPhase1Count,
    onlyPhase2Count,
    minLevel,
    maxLevel,
    thresholdLevel,
    t1Counts,
    t2Counts,
    flows,
    meanT1,
    meanT2,
    deltaMean,
    t1ReachCount,
    t2ReachCount,
    t1ReachPct,
    t2ReachPct,
    deltaReachPct,
    deltaReachCount,
    kpiReach1Level,
    kpiReach1T1Count,
    kpiReach1T2Count,
    kpiReach1T1Pct,
    kpiReach1T2Pct,
    kpiReach2Level,
    kpiReach2T1Count,
    kpiReach2T2Count,
    kpiReach2T1Pct,
    kpiReach2T2Pct,
    up,
    stayMin,
    stayOther,
    down,
    priorityCount,
  };
}

export function buildDivergingRows(
  scopedRecords: PairedStudentRecord[],
  overallStats: CapaianStats,
  levels: CapaianLevelScaleItem[],
  dimension: DivergingDimension,
  filters: CapaianFilterState,
  thresholdLevel: number,
  mode: CapaianMode
): DivergingChartData {
  let categoryRows: DivergingRow[] = [];
  let showingTop10Schools = false;
  let totalSchoolsCount = 0;

  if (dimension === "kabupaten") {
    const cityMap = new Map<string, { label: string; records: PairedStudentRecord[] }>();
    for (const r of scopedRecords) {
      const existing = cityMap.get(r.cityKey);
      if (existing) existing.records.push(r);
      else cityMap.set(r.cityKey, { label: r.cityLabel, records: [r] });
    }
    categoryRows = Array.from(cityMap.entries())
      .map(([id, item]) => ({
        id,
        filterKey: "cityKey" as const,
        label: item.label,
        isSummary: false,
        stats: computeCapaianStats(item.records, levels, thresholdLevel, mode),
      }))
      .filter((row) => row.stats.totalScoped > 0)
      .sort((a, b) => a.label.localeCompare(b.label, "id"));
  } else if (dimension === "sekolah") {
    const schoolMap = new Map<string, { label: string; records: PairedStudentRecord[] }>();
    for (const r of scopedRecords) {
      const existing = schoolMap.get(r.schoolId);
      if (existing) existing.records.push(r);
      else schoolMap.set(r.schoolId, { label: r.schoolName, records: [r] });
    }

    const allSchoolRows = Array.from(schoolMap.entries())
      .map(([id, item]) => ({
        id,
        filterKey: "schoolId" as const,
        label: item.label,
        isSummary: false,
        stats: computeCapaianStats(item.records, levels, thresholdLevel, mode),
      }))
      .filter((row) => row.stats.totalScoped > 0);

    totalSchoolsCount = allSchoolRows.length;

    if (filters.cityKey === "all" && allSchoolRows.length > 10) {
      showingTop10Schools = true;
      // Pilih 10 sekolah dengan peserta terbanyak, lalu urutkan ALFABETIS (tanpa pemeringkatan)
      categoryRows = [...allSchoolRows]
        .sort((a, b) => b.stats.totalScoped - a.stats.totalScoped)
        .slice(0, 10)
        .sort((a, b) => a.label.localeCompare(b.label, "id"));
    } else {
      categoryRows = allSchoolRows.sort((a, b) => a.label.localeCompare(b.label, "id"));
    }
  } else if (dimension === "rombel") {
    const rombelMap = new Map<
      string,
      { label: string; grade: number; records: PairedStudentRecord[] }
    >();
    for (const r of scopedRecords) {
      const id = r.classId ?? "__no_class__";
      const existing = rombelMap.get(id);
      if (existing) existing.records.push(r);
      else {
        rombelMap.set(id, {
          label: r.rombelLabel,
          grade: r.grade ?? 999,
          records: [r],
        });
      }
    }
    categoryRows = Array.from(rombelMap.entries())
      .map(([id, item]) => ({
        id,
        filterKey: "classId" as const,
        label: item.label,
        isSummary: false,
        grade: item.grade,
        stats: computeCapaianStats(item.records, levels, thresholdLevel, mode),
      }))
      .filter((row) => row.stats.totalScoped > 0)
      .sort((a, b) => a.grade - b.grade || a.label.localeCompare(b.label, "id"))
      .map((row): DivergingRow => ({
        id: row.id,
        filterKey: row.filterKey,
        label: row.label,
        isSummary: row.isSummary,
        stats: row.stats,
      }));
  } else if (dimension === "kelas_grup") {
    categoryRows = CLASS_GROUP_ORDER.map((groupKey) => {
      const subset = scopedRecords.filter((r) => r.classGroupKey === groupKey);
      return {
        id: groupKey,
        filterKey: "classGroupKey" as const,
        label: CLASS_GROUP_LABELS[groupKey],
        isSummary: false,
        stats: computeCapaianStats(subset, levels, thresholdLevel, mode),
      };
    }).filter((row) => row.stats.totalScoped > 0);
  } else if (dimension === "gender") {
    categoryRows = GENDER_ORDER.map((genderKey) => {
      const subset = scopedRecords.filter((r) => r.genderKey === genderKey);
      return {
        id: genderKey,
        filterKey: "genderKey" as const,
        label: GENDER_LABELS[genderKey],
        isSummary: false,
        stats: computeCapaianStats(subset, levels, thresholdLevel, mode),
      };
    }).filter((row) => row.stats.totalScoped > 0);
  } else {
    categoryRows = SES_ORDER.map((sesKey) => {
      const subset = scopedRecords.filter((r) => r.sesKey === sesKey);
      return {
        id: sesKey,
        filterKey: "sesKey" as const,
        label: `SES ${SES_LABELS[sesKey]}`,
        isSummary: false,
        stats: computeCapaianStats(subset, levels, thresholdLevel, mode),
      };
    }).filter((row) => row.stats.totalScoped > 0);
  }

  return {
    rows: [
      {
        id: "all",
        filterKey: null,
        label: "Cakupan Aktif",
        isSummary: true,
        stats: overallStats,
      },
      ...categoryRows,
    ],
    showingTop10Schools,
    totalSchoolsCount,
  };
}

function getSesColor(sesKey: SesBucketKey): string {
  if (sesKey === "bawah") return "#df632f";
  if (sesKey === "menengah_bawah" || sesKey === "menengah") return "#f2af3e";
  if (sesKey === "belum_ditentukan") return "#64748b";
  return "#102e50";
}

export function buildEquitySections(
  allRecords: PairedStudentRecord[],
  scopedRecords: PairedStudentRecord[],
  levels: CapaianLevelScaleItem[],
  scope: CapaianScope,
  filters: CapaianFilterState,
  thresholdLevel: number,
  mode: CapaianMode
): EquitySection[] {
  const genderItems: EquityItem[] = GENDER_ORDER.map((genderKey) => ({
    id: genderKey,
    label: GENDER_LABELS[genderKey],
    color: genderKey === "belum_ditentukan" ? "#64748b" : "#0874aa",
    stats: computeCapaianStats(
      scopedRecords.filter((r) => r.genderKey === genderKey),
      levels,
      thresholdLevel,
      mode
    ),
  })).filter((item) => item.stats.totalScoped > 0);

  const sesItems: EquityItem[] = SES_ORDER.map((sesKey) => ({
    id: sesKey,
    label: `SES ${SES_LABELS[sesKey]}`,
    color: getSesColor(sesKey),
    stats: computeCapaianStats(
      scopedRecords.filter((r) => r.sesKey === sesKey),
      levels,
      thresholdLevel,
      mode
    ),
  })).filter((item) => item.stats.totalScoped > 0);

  let thirdSectionTitle = "";
  let thirdItems: EquityItem[] = [];

  if (scope === "community") {
    const geoScope = filterPairedRecords(allRecords, {
      ...filters,
      schoolId: "all",
    });

    if (filters.cityKey === "all") {
      thirdSectionTitle = "KABUPATEN / KOTA";
      const cityMap = new Map<string, { label: string; records: PairedStudentRecord[] }>();
      for (const r of geoScope) {
        const ex = cityMap.get(r.cityKey);
        if (ex) ex.records.push(r);
        else cityMap.set(r.cityKey, { label: r.cityLabel, records: [r] });
      }
      thirdItems = Array.from(cityMap.entries())
        .map(([id, item]) => ({
          id,
          label: item.label,
          color: "#102e50",
          stats: computeCapaianStats(item.records, levels, thresholdLevel, mode),
        }))
        .filter((item) => item.stats.totalScoped > 0)
        .sort((a, b) => a.label.localeCompare(b.label, "id"));
    } else {
      thirdSectionTitle = "SEKOLAH (ALFABETIS, MAKS. 6)";
      const schoolMap = new Map<string, { label: string; records: PairedStudentRecord[] }>();
      for (const r of geoScope) {
        const ex = schoolMap.get(r.schoolId);
        if (ex) ex.records.push(r);
        else schoolMap.set(r.schoolId, { label: r.schoolName, records: [r] });
      }
      thirdItems = Array.from(schoolMap.entries())
        .map(([id, item]) => ({
          id,
          label: item.label,
          color: "#102e50",
          stats: computeCapaianStats(item.records, levels, thresholdLevel, mode),
        }))
        .filter((item) => item.stats.totalScoped > 0)
        .sort((a, b) => a.label.localeCompare(b.label, "id"))
        .slice(0, 6);
    }
  } else {
    thirdSectionTitle = "KELAS / ROMBEL";
    const rombelScope = filterPairedRecords(allRecords, {
      ...filters,
      classId: "all",
    });
    const rombelMap = new Map<
      string,
      { label: string; grade: number; records: PairedStudentRecord[] }
    >();
    for (const r of rombelScope) {
      const id = r.classId ?? "__no_class__";
      const ex = rombelMap.get(id);
      if (ex) ex.records.push(r);
      else {
        rombelMap.set(id, {
          label: r.rombelLabel,
          grade: r.grade ?? 999,
          records: [r],
        });
      }
    }
    thirdItems = Array.from(rombelMap.entries())
      .map(([id, item]) => ({
        id,
        label: item.label,
        grade: item.grade,
        color: "#102e50",
        stats: computeCapaianStats(item.records, levels, thresholdLevel, mode),
      }))
      .filter((item) => item.stats.totalScoped > 0)
      .sort((a, b) => a.grade - b.grade || a.label.localeCompare(b.label, "id"))
      .slice(0, 8)
      .map((item): EquityItem => ({
        id: item.id,
        label: item.label,
        color: item.color,
        stats: item.stats,
      }));
  }

  return [
    { title: "GENDER", items: genderItems },
    { title: "STATUS SOSIAL EKONOMI (SES)", items: sesItems },
    { title: thirdSectionTitle, items: thirdItems },
  ].filter((sec) => sec.items.length > 0);
}

export function buildReflectiveNotes(
  scopedRecords: PairedStudentRecord[],
  stats: CapaianStats,
  levels: CapaianLevelScaleItem[],
  thresholdLevel: number
): ReflectiveNotes {
  if (stats.totalScoped === 0) {
    return {
      gainText: "Belum ada data asesmen yang sesuai dengan kombinasi filter saat ini.",
      focusText: "Reset filter atau pilih kategori ujian lain untuk melihat fokus pendampingan.",
      equityText: "Perbandingan pemerataan belum tersedia pada cakupan kosong.",
      hasPriority: false,
      priorityCount: 0,
    };
  }

  const minLbl = `Level ${stats.minLevel}`;
  let gainText = "";
  let focusText = "";

  if (stats.mode === "longitudinal" && stats.meanT2 !== null && stats.deltaMean !== null) {
    const sign = stats.deltaMean >= 0 ? "+" : "";
    const reachT2 = stats.t2ReachPct ?? 0;
    gainText = `Rata-rata capaian bergerak dari Level ${formatIdNumber(stats.meanT1, 2)} ke Level ${formatIdNumber(stats.meanT2, 2)} (${sign}${formatIdNumber(stats.deltaMean, 2)}). Sebanyak ${stats.up} anak (${formatIdPercent(stats.up, stats.totalScoped)}) naik level, dan jangkauan ≥ Level ${thresholdLevel} bergerak dari ${formatIdNumber(stats.t1ReachPct, 1)}% ke ${formatIdNumber(reachT2, 1)}%.`;

    const parts: string[] = [];
    if (stats.stayMin > 0) parts.push(`${stats.stayMin} anak masih bertahan di ${minLbl}`);
    if (stats.down > 0) parts.push(`${stats.down} anak turun level`);

    focusText =
      parts.length > 0
        ? `Terdapat ${stats.priorityCount} anak (${parts.join(" dan ")}) yang memerlukan pendampingan dasar lebih intensif sebelum naik ke jenjang berikutnya.`
        : `Tidak ada anak yang tertahan di ${minLbl} maupun turun level pada cakupan ini. Pendampingan dapat diarahkan untuk mendorong anak ke level penerapan dan penalaran.`;
  } else {
    gainText = `Pada tahap awal ini, rata-rata capaian berada di Level ${formatIdNumber(stats.meanT1, 2)} dari ${stats.totalScoped.toLocaleString("id-ID")} anak, dengan ${formatIdNumber(stats.t1ReachPct, 1)}% (${stats.t1ReachCount} anak) sudah mencapai minimal Level ${thresholdLevel}.`;

    focusText =
      stats.priorityCount > 0
        ? `Terdapat ${stats.priorityCount} anak (${formatIdPercent(stats.priorityCount, stats.totalScoped)}) yang berada di ${minLbl} sebagai prioritas pendampingan awal sebelum fase asesmen berikutnya.`
        : `Seluruh anak pada cakupan ini sudah melampaui ${minLbl}. Fokus pendampingan dapat diarahkan ke penguatan level menengah dan lanjut.`;
  }

  // Bandingkan kelompok SES tertinggi vs terendah yang tersedia (bukan belum_ditentukan)
  const sesRankedKeys: SesBucketKey[] = [
    "atas",
    "menengah_atas",
    "menengah",
    "menengah_bawah",
    "bawah",
  ];
  const presentSes = sesRankedKeys
    .map((key) => ({
      key,
      label: SES_LABELS[key],
      stats: computeCapaianStats(
        scopedRecords.filter((r) => r.sesKey === key),
        levels,
        thresholdLevel,
        stats.mode
      ),
    }))
    .filter((entry) => entry.stats.totalScoped > 0);

  const pStats = computeCapaianStats(
    scopedRecords.filter((r) => r.genderKey === "P"),
    levels,
    thresholdLevel,
    stats.mode
  );
  const lStats = computeCapaianStats(
    scopedRecords.filter((r) => r.genderKey === "L"),
    levels,
    thresholdLevel,
    stats.mode
  );

  const equityBits: string[] = [];
  if (presentSes.length >= 2) {
    const highest = presentSes[0];
    const lowest = presentSes[presentSes.length - 1];
    if (stats.mode === "longitudinal" && highest.stats.deltaReachPct !== null && lowest.stats.deltaReachPct !== null) {
      const signL = lowest.stats.deltaReachPct >= 0 ? "+" : "";
      const signH = highest.stats.deltaReachPct >= 0 ? "+" : "";
      equityBits.push(
        `Pada acuan ≥ Level ${thresholdLevel}, kelompok SES ${lowest.label} (n=${lowest.stats.totalScoped}) bergerak ${signL}${formatIdNumber(lowest.stats.deltaReachPct, 1)} poin dibanding SES ${highest.label} (n=${highest.stats.totalScoped}) sebesar ${signH}${formatIdNumber(highest.stats.deltaReachPct, 1)} poin`
      );
    } else {
      const gap = highest.stats.t1ReachPct - lowest.stats.t1ReachPct;
      equityBits.push(
        `Pada acuan ≥ Level ${thresholdLevel}, selisih jangkauan antara SES ${highest.label} (${formatIdNumber(highest.stats.t1ReachPct, 1)}%) dan SES ${lowest.label} (${formatIdNumber(lowest.stats.t1ReachPct, 1)}%) sebesar ${formatIdNumber(Math.abs(gap), 1)} poin`
      );
    }
  }

  if (pStats.totalScoped > 0 && lStats.totalScoped > 0) {
    const pVal = stats.mode === "longitudinal" ? (pStats.t2ReachPct ?? 0) : pStats.t1ReachPct;
    const lVal = stats.mode === "longitudinal" ? (lStats.t2ReachPct ?? 0) : lStats.t1ReachPct;
    const stageLabel = stats.mode === "longitudinal" ? "Tahap 2" : "Tahap 1";
    equityBits.push(
      `capaian ${stageLabel} antara Perempuan (${formatIdNumber(pVal, 1)}%) dan Laki-laki (${formatIdNumber(lVal, 1)}%) berselisih ${formatIdNumber(Math.abs(pVal - lVal), 1)} poin`
    );
  }

  const equityText =
    equityBits.length > 0
      ? `${equityBits.join("; ")}.`
      : "Cakupan aktif menampilkan kelompok tunggal sehingga perbandingan lintas SES atau gender belum berlaku.";

  return {
    gainText,
    focusText,
    equityText,
    hasPriority: stats.priorityCount > 0,
    priorityCount: stats.priorityCount,
  };
}
