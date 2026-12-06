"use client";

import React, { useMemo, useState } from "react";
import { formatIdNumber, formatIdPercent } from "@/lib/capaian/aggregate";
import { formatPhaseLabel } from "@/lib/capaian/normalize";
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
import styles from "./capaian.module.css";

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
  const cleanP1 = formatPhaseLabel(phase1Label);
  const cleanP2 = formatPhaseLabel(phase2Label);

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
    return `Sebanyak ${formatIdNumber(overallStats.t1ReachPct, 1)}% (${overallStats.t1ReachCount.toLocaleString("id-ID")} dari ${overallStats.totalScoped.toLocaleString("id-ID")} anak) mencapai ≥ Level ${thresholdLevel} pada ${cleanP1}`;
  }, [overallStats, mode, thresholdLevel, cleanP1]);

  const activeDetailRow: DivergingRow | undefined = useMemo(() => {
    if (hoveredRowId) {
      const found = chartData.rows.find((r) => r.id === hoveredRowId);
      if (found) return found;
    }
    return chartData.rows[0];
  }, [chartData.rows, hoveredRowId]);

  const formatDistribution = (counts: Record<number, number>) =>
    levels.map((lv) => `${lv.shortLabel}: ${counts[lv.levelNumber] ?? 0}`).join(" · ");

  // Geometri SVG yang lega dan bebas overlap header sumbu
  const rowStep = 58;
  const topY = 52;
  const gridBottom = topY + chartData.rows.length * rowStep + 10;
  const svgH = Math.max(gridBottom + 28, 140);
  const labelX = 12;
  const axisX = 472;
  const scale = 2.4; // 100% = 240px -> [232 .. 712]
  const summaryX = 736;

  const leftHeaderText =
    leftLevelsDesc.length === 0
      ? ""
      : leftLevelsDesc.length === 1
        ? `← Level ${leftMaxLevel}`
        : `← Level ${minLevel}–${leftMaxLevel}`;

  const pillText =
    leftLevelsDesc.length > 0
      ? `L${leftMaxLevel} | L${thresholdLevel}`
      : `L${thresholdLevel}`;

  return (
    <section
      aria-label="Grafik 1 Peta Distribusi Level Bergaya PISA"
      className={styles.card}
    >
      <div className={`${styles.cardHeader} ${styles.cardHeaderRow}`}>
        <div className={styles.cardTitleGroup}>
          <p className={styles.cardEyebrow}>
            Grafik 1 &middot; Peta Distribusi Level {minLevel}–{maxLevel} Bergaya PISA
          </p>
          <h2 className={styles.cardTitle}>{takeawayTitle}</h2>
          <p className={styles.cardSubtitle}>
            Disajikan secara deskriptif-reflektif untuk pemetaan pendampingan, bukan pemeringkatan sekolah.{" "}
            {mode === "longitudinal"
              ? `Batang tipis = ${cleanP1}, batang tebal = ${cleanP2}. Klik baris untuk memfilter.`
              : `Menampilkan distribusi ${cleanP1} sebagai baseline awal. Klik baris untuk memfilter.`}
          </p>
        </div>

        <div className={styles.cardControls}>
          <div className={styles.controlGroup}>
            <span className={styles.controlLabel}>Bandingkan:</span>
            <div
              role="group"
              aria-label="Pilih dimensi perbandingan grafik utama"
              className={styles.segmented}
            >
              {dimensionOptions.map((opt) => {
                const active = dimension === opt.id;
                return (
                  <button
                    key={opt.id}
                    type="button"
                    aria-pressed={active}
                    onClick={() => onDimensionChange(opt.id)}
                    className={`${styles.segBtn} ${
                      active ? styles.segBtnActive : ""
                    }`}
                  >
                    {opt.label}
                  </button>
                );
              })}
            </div>
          </div>

          {thresholdOptions.length > 0 && (
            <div className={styles.controlGroup}>
              <span className={styles.controlLabel}>Garis Acuan:</span>
              {thresholdOptions.length <= 4 ? (
                <div
                  role="group"
                  aria-label="Pilih garis acuan jangkauan level"
                  className={styles.segmented}
                >
                  {thresholdOptions.map((opt) => {
                    const active = thresholdLevel === opt.value;
                    return (
                      <button
                        key={opt.value}
                        type="button"
                        aria-pressed={active}
                        onClick={() => onThresholdChange(opt.value)}
                        className={`${styles.segBtn} ${
                          active ? styles.segBtnActive : ""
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
                  className={styles.selectInput}
                  style={{ width: "auto", minWidth: 165 }}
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

      {chartData.showingTop10Schools && (
        <div className={styles.infoBanner}>
          Menampilkan 10 dari {chartData.totalSchoolsCount} sekolah dengan peserta terbanyak secara alfabetis; pilih 1 kabupaten/kota pada filter di atas untuk melihat seluruh sekolah di wilayah tersebut.
        </div>
      )}

      <div className={styles.svgScroll}>
        {overallStats.totalScoped === 0 ? (
          <div style={{ padding: "36px 16px", textAlign: "center", fontSize: 13, color: "#64748b" }}>
            Tidak ada data pada filter ini. Klik <strong>Reset</strong> untuk melihat seluruh cakupan.
          </div>
        ) : (
          <svg
            viewBox={`0 0 880 ${svgH}`}
            style={{ width: "100%", minWidth: 680, height: "auto", display: "block", userSelect: "none" }}
            role="img"
            aria-label={`Grafik batang diverging bergaya PISA untuk distribusi Level ${minLevel} hingga Level ${maxLevel}`}
          >
            {/* Header Sumbu Bebas Overlap */}
            {leftHeaderText && (
              <text
                x={axisX - 44}
                y={24}
                textAnchor="end"
                fill="#475569"
                fontSize="12"
                fontWeight="600"
              >
                {leftHeaderText}
              </text>
            )}
            <rect
              x={axisX - 34}
              y={8}
              width={68}
              height={22}
              rx={11}
              fill="#102e50"
            />
            <text
              x={axisX}
              y={23}
              textAnchor="middle"
              fill="#ffffff"
              fontSize="11.5"
              fontWeight="700"
            >
              {pillText}
            </text>
            <text
              x={axisX + 44}
              y={24}
              textAnchor="start"
              fill="#475569"
              fontSize="12"
              fontWeight="600"
            >
              Mencapai ≥ Level {thresholdLevel} →
            </text>
            <text
              x={summaryX}
              y={24}
              textAnchor="start"
              fill="#102e50"
              fontSize="12"
              fontWeight="700"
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
                    y1={38}
                    x2={tx}
                    y2={gridBottom}
                    stroke="#e2e8f0"
                    strokeWidth="1"
                    strokeDasharray="2,3"
                  />
                  <text
                    x={tx}
                    y={gridBottom + 17}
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
              const extraGap = row.isSummary ? 0 : 10;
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
                        y: baseY + 3,
                        h: 13,
                        opacity: 0.62,
                        showLabels: false,
                      },
                      {
                        key: "t2",
                        counts: s.t2Counts,
                        y: baseY + 20,
                        h: 22,
                        opacity: 1,
                        showLabels: true,
                      },
                    ]
                  : [
                      {
                        key: "t1",
                        counts: s.t1Counts,
                        y: baseY + 10,
                        h: 24,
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
                mode === "longitudinal" &&
                s.deltaReachPct !== null &&
                s.meanT2 !== null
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
                      y1={baseY - 12}
                      x2={868}
                      y2={baseY - 12}
                      stroke="#cbd5e1"
                      strokeWidth="1"
                    />
                  )}
                  <g
                    style={{ cursor: row.isSummary ? "default" : "pointer" }}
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
                      width={872}
                      height={50}
                      rx={8}
                      fill={
                        isActiveRow
                          ? "#102e50"
                          : hoveredRowId === row.id
                            ? "#0874aa"
                            : "transparent"
                      }
                      opacity={isActiveRow ? 0.08 : hoveredRowId === row.id ? 0.045 : 0}
                    />

                    <text
                      x={labelX}
                      y={baseY + 18}
                      fill="#102e50"
                      fontSize="12.5"
                      fontWeight={row.isSummary || isActiveRow ? "700" : "600"}
                    >
                      {displayName}
                    </text>
                    <text
                      x={labelX}
                      y={baseY + 35}
                      fill={s.totalScoped < 10 ? "#df632f" : "#64748b"}
                      fontSize="11.5"
                    >
                      {subStr}
                    </text>

                    {stages.map((st) => {
                      let leftCursor = axisX;
                      let rightCursor = axisX;

                      const leftSegments = leftLevelsDesc.map((lv) => {
                        const count = st.counts[lv.levelNumber] ?? 0;
                        const pct =
                          s.totalScoped > 0 ? (count / s.totalScoped) * 100 : 0;
                        const w = pct * scale;
                        if (w <= 0) return null;
                        leftCursor -= w;
                        const x = leftCursor;
                        const meta = levelByNum.get(lv.levelNumber) ?? lv;
                        const txt =
                          displayMode === "pct"
                            ? `${Math.round(pct)}%`
                            : `${count}`;
                        return (
                          <g key={`${st.key}-L-${lv.levelNumber}`}>
                            <rect
                              x={x}
                              y={st.y}
                              width={Math.max(w - 0.75, 1.5)}
                              height={st.h}
                              fill={meta.color}
                              opacity={st.opacity}
                              rx={2.5}
                            />
                            {st.showLabels && pct >= 10 && (
                              <text
                                x={x + w / 2}
                                y={st.y + st.h / 2 + 4}
                                textAnchor="middle"
                                fill={meta.textOnFill}
                                fontSize="11.5"
                                fontWeight="700"
                              >
                                {txt}
                              </text>
                            )}
                          </g>
                        );
                      });

                      const rightSegments = rightLevelsAsc.map((lv) => {
                        const count = st.counts[lv.levelNumber] ?? 0;
                        const pct =
                          s.totalScoped > 0 ? (count / s.totalScoped) * 100 : 0;
                        const w = pct * scale;
                        if (w <= 0) return null;
                        const x = rightCursor;
                        rightCursor += w;
                        const meta = levelByNum.get(lv.levelNumber) ?? lv;
                        const txt =
                          displayMode === "pct"
                            ? `${Math.round(pct)}%`
                            : `${count}`;
                        return (
                          <g key={`${st.key}-R-${lv.levelNumber}`}>
                            <rect
                              x={x}
                              y={st.y}
                              width={Math.max(w - 0.75, 1.5)}
                              height={st.h}
                              fill={meta.color}
                              opacity={st.opacity}
                              rx={2.5}
                            />
                            {st.showLabels && pct >= 10 && (
                              <text
                                x={x + w / 2}
                                y={st.y + st.h / 2 + 4}
                                textAnchor="middle"
                                fill={meta.textOnFill}
                                fontSize="11.5"
                                fontWeight="700"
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

                    <text
                      x={summaryX}
                      y={baseY + 19}
                      fill="#102e50"
                      fontSize="13"
                      fontWeight="700"
                    >
                      {reachMain}
                    </text>
                    <text
                      x={summaryX}
                      y={baseY + 36}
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
              y1={32}
              x2={axisX}
              y2={gridBottom}
              stroke="#102e50"
              strokeWidth="1.75"
              strokeDasharray="4,3"
            />
            <text
              x={axisX}
              y={gridBottom + 17}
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

      {activeDetailRow && overallStats.totalScoped > 0 && (
        <div aria-live="polite" className={styles.detailBar}>
          <span
            className={styles.detailDot}
            style={{ backgroundColor: hoveredRowId ? "#0874aa" : "#102e50" }}
            aria-hidden="true"
          />
          <span>
            <strong style={{ color: "#102e50" }}>
              {activeDetailRow.label} (n ={" "}
              {activeDetailRow.stats.totalScoped.toLocaleString("id-ID")}
              {activeDetailRow.stats.totalScoped < 10 ? ", n kecil" : ""}):
            </strong>{" "}
            {mode === "longitudinal" ? (
              <>
                {cleanP1} [{formatDistribution(activeDetailRow.stats.t1Counts)}] &rarr;{" "}
                {cleanP2} [{formatDistribution(activeDetailRow.stats.t2Counts)}]
                {" · "}jangkauan ≥ L{thresholdLevel}:{" "}
                <strong>
                  {formatIdPercent(
                    activeDetailRow.stats.t1ReachCount,
                    activeDetailRow.stats.totalScoped
                  )}{" "}
                  &rarr;{" "}
                  {formatIdPercent(
                    activeDetailRow.stats.t2ReachCount ?? 0,
                    activeDetailRow.stats.totalScoped
                  )}
                </strong>
                .
              </>
            ) : (
              <>
                Distribusi [{formatDistribution(activeDetailRow.stats.t1Counts)}]
                {" · "}jangkauan ≥ L{thresholdLevel}:{" "}
                <strong>
                  {formatIdPercent(
                    activeDetailRow.stats.t1ReachCount,
                    activeDetailRow.stats.totalScoped
                  )}
                </strong>
                .
              </>
            )}
          </span>
        </div>
      )}
    </section>
  );
}
