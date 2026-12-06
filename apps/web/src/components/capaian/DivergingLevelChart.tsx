"use client";

import React, { useMemo, useState } from "react";
import { formatIdNumber, formatIdPercent } from "@/lib/capaian/aggregate";
import type {
  CapaianFilterState,
  CapaianLevelScaleItem,
  CapaianMode,
  CapaianScope,
  CapaianStats,
  DisplayMode,
  DivergingChartData,
  DivergingDimension,
  DivergingRow,
  ThresholdOption,
} from "@/lib/capaian/types";

interface DivergingLevelChartProps {
  scope: CapaianScope;
  mode: CapaianMode;
  phase1Label: string | null;
  phase2Label: string | null;
  levels: CapaianLevelScaleItem[];
  overallStats: CapaianStats;
  chartData: DivergingChartData;
  dimension: DivergingDimension;
  thresholdLevel: number;
  thresholdOptions: ThresholdOption[];
  displayMode: DisplayMode;
  filters: CapaianFilterState;
  onDimensionChange: (dim: DivergingDimension) => void;
  onThresholdChange: (threshold: number) => void;
  onToggleRowFilter: (filterKey: keyof CapaianFilterState, id: string) => void;
}

export default function DivergingLevelChart({
  scope,
  mode,
  phase1Label,
  phase2Label,
  levels,
  overallStats,
  chartData,
  dimension,
  thresholdLevel,
  thresholdOptions,
  displayMode,
  filters,
  onDimensionChange,
  onThresholdChange,
  onToggleRowFilter,
}: DivergingLevelChartProps) {
  const [hoveredRowId, setHoveredRowId] = useState<string | null>(null);

  const levelByNum = useMemo(() => {
    const map = new Map<number, CapaianLevelScaleItem>();
    for (const lv of levels) map.set(lv.levelNumber, lv);
    return map;
  }, [levels]);

  const dimensionOptions: { id: DivergingDimension; label: string }[] = useMemo(
    () =>
      scope === "community"
        ? [
            { id: "kabupaten", label: "Kabupaten" },
            { id: "sekolah", label: "Sekolah" },
            { id: "gender", label: "Gender" },
            { id: "ses", label: "SES" },
            { id: "kelas_grup", label: "Kelas" },
          ]
        : [
            { id: "rombel", label: "Kelas / Rombel" },
            { id: "gender", label: "Gender" },
            { id: "ses", label: "SES" },
          ],
    [scope]
  );

  const minLevel = levels[0]?.levelNumber ?? 0;
  const maxLevel = levels[levels.length - 1]?.levelNumber ?? 0;
  const leftLevelsDesc = useMemo(
    () =>
      levels
        .filter((l) => l.levelNumber < thresholdLevel)
        .sort((a, b) => b.levelNumber - a.levelNumber),
    [levels, thresholdLevel]
  );
  const rightLevelsAsc = useMemo(
    () =>
      levels
        .filter((l) => l.levelNumber >= thresholdLevel)
        .sort((a, b) => a.levelNumber - b.levelNumber),
    [levels, thresholdLevel]
  );

  const leftMaxLevel = leftLevelsDesc[0]?.levelNumber ?? minLevel;

  // Judul takeaway dinamis
  const takeawayTitle = useMemo(() => {
    if (overallStats.totalScoped === 0) {
      return "Tidak ada data yang sesuai dengan kombinasi filter saat ini.";
    }
    if (
      mode === "longitudinal" &&
      overallStats.t2ReachPct !== null &&
      overallStats.deltaReachPct !== null
    ) {
      const verb =
        overallStats.deltaReachPct > 0
          ? "naik"
          : overallStats.deltaReachPct < 0
            ? "turun"
            : "stabil";
      const sign = overallStats.deltaReachPct >= 0 ? "+" : "";
      return `Jangkauan ≥ Level ${thresholdLevel} ${verb} dari ${formatIdNumber(overallStats.t1ReachPct, 1)}% menjadi ${formatIdNumber(overallStats.t2ReachPct, 1)}% (${sign}${formatIdNumber(overallStats.deltaReachPct, 1)} poin)`;
    }
    return `Sebanyak ${formatIdNumber(overallStats.t1ReachPct, 1)}% (${overallStats.t1ReachCount.toLocaleString("id-ID")} dari ${overallStats.totalScoped.toLocaleString("id-ID")} anak) mencapai ≥ Level ${thresholdLevel} pada ${phase1Label ?? "Tahap 1"}`;
  }, [overallStats, mode, thresholdLevel, phase1Label]);

  const activeDetailRow: DivergingRow | undefined = useMemo(() => {
    if (hoveredRowId) {
      const found = chartData.rows.find((r) => r.id === hoveredRowId);
      if (found) return found;
    }
    return chartData.rows[0];
  }, [chartData.rows, hoveredRowId]);

  const formatDistribution = (counts: Record<number, number>) =>
    levels.map((lv) => `${lv.shortLabel}:${counts[lv.levelNumber] ?? 0}`).join(", ");

  // Geometri SVG persis mengikuti referensi (860px wide)
  const rowStep = 54;
  const topY = 40;
  const gridBottom = topY + chartData.rows.length * rowStep + 10;
  const svgH = Math.max(gridBottom + 24, 120);
  const labelX = 10;
  const axisX = 468;
  const scale = 2.45; // 100% = 245px -> [223 .. 713]
  const summaryX = 732;

  const leftHeaderText =
    leftLevelsDesc.length === 0
      ? ""
      : leftLevelsDesc.length === 1
        ? `← Level ${leftMaxLevel}`
        : `← Level ${minLevel}–${leftMaxLevel}`;

  return (
    <section
      aria-label="Grafik 1 Peta Distribusi Level Bergaya PISA"
      className="rounded-xl border border-slate-200 bg-white p-4 sm:p-5 space-y-3 shadow-xs"
    >
      {/* Header & Kontrol */}
      <div className="flex flex-col xl:flex-row xl:items-start justify-between gap-3 border-b border-slate-100 pb-3">
        <div className="space-y-1 min-w-0">
          <p className="text-xs font-semibold uppercase tracking-wider text-slate-500">
            Grafik 1 &middot; Peta Distribusi Level {minLevel}–{maxLevel} Bergaya PISA
          </p>
          <h2
            className="text-sm sm:text-base font-bold text-[#102e50] leading-snug"
            style={{ fontFamily: "var(--font-heading)" }}
          >
            {takeawayTitle}
          </h2>
          <p className="text-xs text-slate-600">
            Disajikan secara deskriptif-reflektif untuk pemetaan pendampingan, bukan pemeringkatan sekolah.{" "}
            {mode === "longitudinal"
              ? `Batang tipis = ${phase1Label ?? "Tahap 1"}, batang tebal = ${phase2Label ?? "Tahap 2"}. Klik baris untuk memfilter.`
              : `Menampilkan distribusi ${phase1Label ?? "Tahap 1"} sebagai baseline awal. Klik baris untuk memfilter.`}
          </p>
        </div>

        {/* Kontrol Dimensi & Garis Acuan */}
        <div className="flex flex-col sm:flex-row flex-wrap items-start sm:items-center gap-2.5 shrink-0">
          <div className="flex items-center gap-1.5">
            <span className="text-xs text-slate-600 font-medium">Bandingkan:</span>
            <div
              role="group"
              aria-label="Pilih dimensi perbandingan grafik utama"
              className="inline-flex flex-wrap rounded-lg border border-slate-200 bg-slate-100 p-0.5"
            >
              {dimensionOptions.map((opt) => {
                const active = dimension === opt.id;
                return (
                  <button
                    key={opt.id}
                    type="button"
                    aria-pressed={active}
                    onClick={() => onDimensionChange(opt.id)}
                    className={`px-2.5 py-1 text-xs rounded-md whitespace-nowrap cursor-pointer transition-colors motion-reduce:transition-none focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#102e50] ${
                      active
                        ? "bg-white text-[#102e50] font-semibold shadow-xs border-b-2 border-[#102e50]"
                        : "text-slate-600 hover:text-slate-900"
                    }`}
                  >
                    {opt.label}
                  </button>
                );
              })}
            </div>
          </div>

          {thresholdOptions.length > 0 && (
            <div className="flex items-center gap-1.5">
              <span className="text-xs text-slate-600 font-medium">Garis Acuan:</span>
              {thresholdOptions.length <= 4 ? (
                <div
                  role="group"
                  aria-label="Pilih garis acuan jangkauan level"
                  className="inline-flex rounded-lg border border-slate-200 bg-slate-100 p-0.5"
                >
                  {thresholdOptions.map((opt) => {
                    const active = thresholdLevel === opt.value;
                    return (
                      <button
                        key={opt.value}
                        type="button"
                        aria-pressed={active}
                        onClick={() => onThresholdChange(opt.value)}
                        className={`px-2.5 py-1 text-xs rounded-md whitespace-nowrap cursor-pointer transition-colors motion-reduce:transition-none focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#102e50] ${
                          active
                            ? "bg-white text-[#102e50] font-semibold shadow-xs border-b-2 border-[#102e50]"
                            : "text-slate-600 hover:text-slate-900"
                        }`}
                      >
                        {opt.label}
                      </button>
                    );
                  })}
                </div>
              ) : (
                <select
                  aria-label="Pilih garis acuan jangkauan level"
                  value={thresholdLevel}
                  onChange={(e) => onThresholdChange(Number(e.target.value))}
                  className="rounded-lg border border-slate-300 bg-white px-2.5 py-1.5 text-xs font-semibold text-[#102e50] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#102e50]"
                >
                  {thresholdOptions.map((opt) => (
                    <option key={opt.value} value={opt.value}>
                      {opt.label} (≥ Level {opt.value})
                    </option>
                  ))}
                </select>
              )}
            </div>
          )}
        </div>
      </div>

      {/* Catatan Top 10 Sekolah Alfabetis */}
      {chartData.showingTop10Schools && (
        <div className="rounded-lg border border-slate-200 bg-slate-50 px-3 py-1.5 text-xs text-slate-600">
          Menampilkan 10 dari {chartData.totalSchoolsCount} sekolah dengan peserta terbanyak secara alfabetis; pilih 1 kabupaten/kota pada filter di atas untuk melihat seluruh sekolah di wilayah tersebut.
        </div>
      )}

      {/* SVG Diverging Chart */}
      <div className="w-full overflow-x-auto">
        {overallStats.totalScoped === 0 ? (
          <div className="py-10 text-center text-xs text-slate-500">
            Tidak ada data pada filter ini. Klik <strong>Reset Filter</strong> untuk melihat seluruh cakupan.
          </div>
        ) : (
          <svg
            viewBox={`0 0 860 ${svgH}`}
            className="w-full min-w-[660px] h-auto block select-none"
            role="img"
            aria-label={`Grafik batang diverging bergaya PISA untuk distribusi Level ${minLevel} hingga Level ${maxLevel}`}
          >
            {/* Header Sumbu */}
            {leftHeaderText && (
              <text
                x={axisX - 10}
                y={18}
                textAnchor="end"
                fill="#475569"
                fontSize="12"
                fontWeight="600"
              >
                {leftHeaderText}
              </text>
            )}
            <text
              x={axisX}
              y={18}
              textAnchor="middle"
              fill="#102e50"
              fontSize="12"
              fontWeight="700"
            >
              {leftLevelsDesc.length > 0
                ? `L${leftMaxLevel} | L${thresholdLevel}`
                : `L${thresholdLevel}`}
            </text>
            <text
              x={axisX + 10}
              y={18}
              textAnchor="start"
              fill="#475569"
              fontSize="12"
              fontWeight="600"
            >
              Mencapai ≥ Level {thresholdLevel} →
            </text>
            <text
              x={summaryX}
              y={18}
              textAnchor="start"
              fill="#102e50"
              fontSize="12"
              fontWeight="600"
            >
              ≥L{thresholdLevel} {mode === "longitudinal" ? "T2" : "T1"} · Rata²
            </text>

            {/* Grid Persentase Vertikal */}
            {[-75, -50, -25, 25, 50, 75].map((tick) => {
              const tx = axisX + tick * scale;
              return (
                <g key={tick}>
                  <line
                    x1={tx}
                    y1={28}
                    x2={tx}
                    y2={gridBottom}
                    stroke="#e2e8f0"
                    strokeWidth="1"
                    strokeDasharray="2,3"
                  />
                  <text
                    x={tx}
                    y={gridBottom + 15}
                    textAnchor="middle"
                    fill="#64748b"
                    fontSize="11.5"
                  >
                    {Math.abs(tick)}%
                  </text>
                </g>
              );
            })}

            {/* Baris Data */}
            {chartData.rows.map((row, idx) => {
              const extraGap = row.isSummary ? 0 : 8;
              const baseY = topY + idx * rowStep + extraGap;
              const s = row.stats;
              const isActiveRow =
                !row.isSummary &&
                row.filterKey !== null &&
                filters[row.filterKey] === row.id;

              const displayName =
                row.label.length > 26 ? `${row.label.slice(0, 24)}…` : row.label;
              const subStr =
                s.totalScoped < 10
                  ? `n = ${s.totalScoped} (n kecil)`
                  : `n = ${s.totalScoped.toLocaleString("id-ID")}`;

              const stages =
                mode === "longitudinal"
                  ? [
                      {
                        key: "t1",
                        counts: s.t1Counts,
                        y: baseY + 2,
                        h: 13,
                        opacity: 0.62,
                        showLabels: false,
                      },
                      {
                        key: "t2",
                        counts: s.t2Counts,
                        y: baseY + 18,
                        h: 21,
                        opacity: 1,
                        showLabels: true,
                      },
                    ]
                  : [
                      {
                        key: "t1",
                        counts: s.t1Counts,
                        y: baseY + 9,
                        h: 22,
                        opacity: 1,
                        showLabels: true,
                      },
                    ];

              const mainReachPct =
                mode === "longitudinal" && s.t2ReachPct !== null
                  ? s.t2ReachPct
                  : s.t1ReachPct;
              const mainReachCount =
                mode === "longitudinal" && s.t2ReachCount !== null
                  ? s.t2ReachCount
                  : s.t1ReachCount;

              const reachMain =
                displayMode === "pct"
                  ? `${formatIdNumber(mainReachPct, 1)}%`
                  : `${mainReachCount}/${s.totalScoped}`;

              const deltaSign =
                s.deltaReachPct !== null && s.deltaReachPct >= 0 ? "+" : "";
              const subRight =
                mode === "longitudinal" && s.deltaReachPct !== null && s.meanT2 !== null
                  ? `Δ ${deltaSign}${formatIdNumber(s.deltaReachPct, 1)} · μ ${formatIdNumber(s.meanT2, 2)}`
                  : `μ ${formatIdNumber(s.meanT1, 2)}`;

              const handleActivate = () => {
                if (row.isSummary || !row.filterKey) return;
                onToggleRowFilter(row.filterKey, row.id);
              };

              return (
                <g key={row.id}>
                  {idx === 1 && (
                    <line
                      x1={labelX}
                      y1={baseY - 10}
                      x2={848}
                      y2={baseY - 10}
                      stroke="#cbd5e1"
                      strokeWidth="1"
                    />
                  )}
                  <g
                    className={row.isSummary ? "cursor-default" : "cursor-pointer"}
                    tabIndex={0}
                    role={row.isSummary ? "group" : "button"}
                    aria-label={`${row.label} (n=${s.totalScoped}): jangkauan minimal Level ${thresholdLevel} ${
                      mode === "longitudinal" && s.t2ReachPct !== null
                        ? `Tahap 1 ${formatIdNumber(s.t1ReachPct, 1)}%, Tahap 2 ${formatIdNumber(s.t2ReachPct, 1)}%`
                        : `${formatIdNumber(s.t1ReachPct, 1)}%`
                    }`}
                    onMouseEnter={() => setHoveredRowId(row.id)}
                    onFocus={() => setHoveredRowId(row.id)}
                    onMouseLeave={() => setHoveredRowId(null)}
                    onBlur={() => setHoveredRowId(null)}
                    onClick={handleActivate}
                    onKeyDown={(e) => {
                      if (e.key === "Enter" || e.key === " ") {
                        e.preventDefault();
                        handleActivate();
                      }
                    }}
                  >
                    <title>{row.label}</title>
                    <rect
                      x={4}
                      y={baseY - 4}
                      width={852}
                      height={46}
                      rx={6}
                      fill={
                        isActiveRow
                          ? "#102e50"
                          : hoveredRowId === row.id
                            ? "#0874aa"
                            : "transparent"
                      }
                      opacity={isActiveRow ? 0.08 : hoveredRowId === row.id ? 0.04 : 0}
                    />

                    <text
                      x={labelX}
                      y={baseY + 16}
                      fill="#102e50"
                      fontSize="12"
                      fontWeight={row.isSummary || isActiveRow ? "700" : "600"}
                    >
                      {displayName}
                    </text>
                    <text
                      x={labelX}
                      y={baseY + 32}
                      fill={s.totalScoped < 10 ? "#df632f" : "#64748b"}
                      fontSize="11.5"
                    >
                      {subStr}
                    </text>

                    {/* Segmen Batang */}
                    {stages.map((st) => {
                      let leftCursor = axisX;
                      let rightCursor = axisX;

                      const leftSegments = leftLevelsDesc.map((lv) => {
                        const count = st.counts[lv.levelNumber] ?? 0;
                        const pct = s.totalScoped > 0 ? (count / s.totalScoped) * 100 : 0;
                        const w = pct * scale;
                        if (w <= 0) return null;
                        leftCursor -= w;
                        const x = leftCursor;
                        const meta = levelByNum.get(lv.levelNumber) ?? lv;
                        const txt =
                          displayMode === "pct" ? `${Math.round(pct)}%` : `${count}`;
                        return (
                          <g key={`${st.key}-L-${lv.levelNumber}`}>
                            <rect
                              x={x}
                              y={st.y}
                              width={Math.max(w - 0.5, 1)}
                              height={st.h}
                              fill={meta.color}
                              opacity={st.opacity}
                              rx={1.5}
                            />
                            {st.showLabels && pct >= 11 && (
                              <text
                                x={x + w / 2}
                                y={st.y + st.h / 2 + 4}
                                textAnchor="middle"
                                fill={meta.textOnFill}
                                fontSize="11.5"
                                fontWeight="600"
                              >
                                {txt}
                              </text>
                            )}
                          </g>
                        );
                      });

                      const rightSegments = rightLevelsAsc.map((lv) => {
                        const count = st.counts[lv.levelNumber] ?? 0;
                        const pct = s.totalScoped > 0 ? (count / s.totalScoped) * 100 : 0;
                        const w = pct * scale;
                        if (w <= 0) return null;
                        const x = rightCursor;
                        rightCursor += w;
                        const meta = levelByNum.get(lv.levelNumber) ?? lv;
                        const txt =
                          displayMode === "pct" ? `${Math.round(pct)}%` : `${count}`;
                        return (
                          <g key={`${st.key}-R-${lv.levelNumber}`}>
                            <rect
                              x={x}
                              y={st.y}
                              width={Math.max(w - 0.5, 1)}
                              height={st.h}
                              fill={meta.color}
                              opacity={st.opacity}
                              rx={1.5}
                            />
                            {st.showLabels && pct >= 11 && (
                              <text
                                x={x + w / 2}
                                y={st.y + st.h / 2 + 4}
                                textAnchor="middle"
                                fill={meta.textOnFill}
                                fontSize="11.5"
                                fontWeight="600"
                              >
                                {txt}
                              </text>
                            )}
                          </g>
                        );
                      });

                      return (
                        <g key={st.key}>
                          {leftSegments}
                          {rightSegments}
                        </g>
                      );
                    })}

                    {/* Ringkasan Kanan */}
                    <text
                      x={summaryX}
                      y={baseY + 17}
                      fill="#102e50"
                      fontSize="12.5"
                      fontWeight="700"
                    >
                      {reachMain}
                    </text>
                    <text
                      x={summaryX}
                      y={baseY + 34}
                      fill={
                        s.deltaReachPct !== null && s.deltaReachPct < 0
                          ? "#a8281c"
                          : "#0874aa"
                      }
                      fontSize="11.5"
                      fontWeight="600"
                    >
                      {subRight}
                    </text>
                  </g>
                </g>
              );
            })}

            {/* Garis Acuan Vertikal 0% */}
            <line
              x1={axisX}
              y1={24}
              x2={axisX}
              y2={gridBottom}
              stroke="#102e50"
              strokeWidth="1.75"
              strokeDasharray="4,3"
            />
            <text
              x={axisX}
              y={gridBottom + 15}
              textAnchor="middle"
              fill="#102e50"
              fontSize="12"
              fontWeight="700"
            >
              0%
            </text>
          </svg>
        )}
      </div>

      {/* Baris Rincian Live */}
      {activeDetailRow && overallStats.totalScoped > 0 && (
        <div
          aria-live="polite"
          className="pt-2.5 border-t border-slate-100 text-xs text-slate-700 flex items-start sm:items-center gap-2"
        >
          <span
            className="inline-block w-2 h-2 rounded-full mt-1 sm:mt-0 shrink-0"
            style={{ backgroundColor: hoveredRowId ? "#0874aa" : "#102e50" }}
            aria-hidden="true"
          />
          <span className="tabular-nums">
            <strong className="text-[#102e50]">
              {activeDetailRow.label} (n = {activeDetailRow.stats.totalScoped.toLocaleString("id-ID")}
              {activeDetailRow.stats.totalScoped < 10 ? ", catatan: n kecil" : ""}):
            </strong>{" "}
            {mode === "longitudinal" ? (
              <>
                T1 [{formatDistribution(activeDetailRow.stats.t1Counts)}] &rarr; T2 [
                {formatDistribution(activeDetailRow.stats.t2Counts)}] (jangkauan ≥ L
                {thresholdLevel}: {formatIdPercent(activeDetailRow.stats.t1ReachCount, activeDetailRow.stats.totalScoped)} &rarr;{" "}
                {formatIdPercent(activeDetailRow.stats.t2ReachCount ?? 0, activeDetailRow.stats.totalScoped)}).
              </>
            ) : (
              <>
                Distribusi [{formatDistribution(activeDetailRow.stats.t1Counts)}], jangkauan ≥ L
                {thresholdLevel}: {formatIdPercent(activeDetailRow.stats.t1ReachCount, activeDetailRow.stats.totalScoped)}.
              </>
            )}
          </span>
        </div>
      )}
    </section>
  );
}
