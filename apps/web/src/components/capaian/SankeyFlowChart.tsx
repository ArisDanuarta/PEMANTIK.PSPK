"use client";

import React, { useMemo, useState } from "react";
import { formatIdPercent } from "@/lib/capaian/aggregate";
import { formatPhaseLabel } from "@/lib/capaian/normalize";
import type {
  CapaianLevelScaleItem,
  CapaianMode,
  CapaianStats,
  DisplayMode,
} from "@/lib/capaian/types";
import styles from "./capaian.module.css";

interface SankeyFlowChartProps {
  mode: CapaianMode;
  phase1Label: string | null;
  phase2Label: string | null;
  levels: CapaianLevelScaleItem[];
  stats: CapaianStats;
  thresholdLevel: number;
  displayMode: DisplayMode;
}

type HighlightState =
  | { type: "none" }
  | { type: "flow"; from: number; to: number }
  | { type: "left"; level: number }
  | { type: "right"; level: number };

export default function SankeyFlowChart({
  mode,
  phase1Label,
  phase2Label,
  levels,
  stats,
  thresholdLevel,
  displayMode,
}: SankeyFlowChartProps) {
  const [highlight, setHighlight] = useState<HighlightState>({ type: "none" });
  const cleanP1 = formatPhaseLabel(phase1Label);
  const cleanP2 = formatPhaseLabel(phase2Label);

  const minLevel = levels[0]?.levelNumber ?? 0;
  const maxLevel = levels[levels.length - 1]?.levelNumber ?? 0;

  const levelByNum = useMemo(() => {
    const map = new Map<number, CapaianLevelScaleItem>();
    for (const lv of levels) map.set(lv.levelNumber, lv);
    return map;
  }, [levels]);

  const orderedDesc = useMemo(
    () => [...levels].sort((a, b) => b.levelNumber - a.levelNumber),
    [levels]
  );

  const layout = useMemo(() => {
    const n = stats.totalScoped;
    const countLevels = orderedDesc.length;
    const yTop = 38;
    const gap = countLevels > 6 ? 7 : 10;
    const totalBarHeight = countLevels > 6 ? countLevels * 26 : 210;
    const pxPerChild = n > 0 ? totalBarHeight / n : 0;
    const leftBarX = 126;
    const rightBarX = 418;
    const barW = 16;

    const leftPos = new Map<number, { y: number; h: number }>();
    const rightPos = new Map<number, { y: number; h: number }>();

    let cy = yTop;
    for (const lv of orderedDesc) {
      const c = stats.t1Counts[lv.levelNumber] ?? 0;
      const h = c > 0 ? Math.max(c * pxPerChild, 5) : 0;
      leftPos.set(lv.levelNumber, { y: cy, h });
      cy += h + gap;
    }
    const maxYLeft = cy;

    cy = yTop;
    for (const lv of orderedDesc) {
      const c = stats.t2Counts[lv.levelNumber] ?? 0;
      const h = c > 0 ? Math.max(c * pxPerChild, 5) : 0;
      rightPos.set(lv.levelNumber, { y: cy, h });
      cy += h + gap;
    }
    const maxYRight = cy;

    const leftOffset = new Map<number, number>();
    const rightOffset = new Map<number, number>();
    for (const lv of orderedDesc) {
      leftOffset.set(lv.levelNumber, 0);
      rightOffset.set(lv.levelNumber, 0);
    }

    const sortedFlows = [...stats.flows].sort(
      (a, b) => b.from - a.from || b.to - a.to
    );

    const ribbons = sortedFlows.map((f) => {
      const lNode = leftPos.get(f.from) ?? { y: yTop, h: 0 };
      const rNode = rightPos.get(f.to) ?? { y: yTop, h: 0 };
      const t1Total = Math.max(stats.t1Counts[f.from] ?? 0, 1);
      const t2Total = Math.max(stats.t2Counts[f.to] ?? 0, 1);

      const hL = (f.count / t1Total) * lNode.h;
      const hR = (f.count / t2Total) * rNode.h;
      const y0 = lNode.y + (leftOffset.get(f.from) ?? 0);
      const y1 = rNode.y + (rightOffset.get(f.to) ?? 0);

      leftOffset.set(f.from, (leftOffset.get(f.from) ?? 0) + hL);
      rightOffset.set(f.to, (rightOffset.get(f.to) ?? 0) + hR);

      const x0 = leftBarX + barW;
      const x1 = rightBarX;
      const midX = (x0 + x1) / 2;
      const d = `M ${x0} ${y0} C ${midX} ${y0}, ${midX} ${y1}, ${x1} ${y1} L ${x1} ${y1 + hR} C ${midX} ${y1 + hR}, ${midX} ${y0 + hL}, ${x0} ${y0 + hL} Z`;

      const diff = f.to - f.from;
      const targetColor =
        diff < 0
          ? "#a8281c"
          : (levelByNum.get(f.to)?.color ?? "#0874aa");
      const baseOpacity = diff > 0 ? 0.52 : diff === 0 ? 0.25 : 0.62;

      return { ...f, d, diff, targetColor, baseOpacity };
    });

    let threshLine: {
      leftY: number;
      rightY: number;
      leftMax: number;
    } | null = null;
    const thIdx = orderedDesc.findIndex((l) => l.levelNumber === thresholdLevel);
    if (thIdx >= 0 && thIdx < orderedDesc.length - 1) {
      const upperLv = orderedDesc[thIdx].levelNumber;
      const lowerLv = orderedDesc[thIdx + 1].levelNumber;
      const lUpper = leftPos.get(upperLv);
      const rUpper = rightPos.get(upperLv);
      if (lUpper && rUpper) {
        threshLine = {
          leftY: lUpper.y + lUpper.h + gap / 2,
          rightY: rUpper.y + rUpper.h + gap / 2,
          leftMax: lowerLv,
        };
      }
    }

    const svgH = Math.max(maxYLeft, maxYRight, 265) + 14;

    return {
      leftBarX,
      rightBarX,
      barW,
      leftPos,
      rightPos,
      ribbons,
      threshLine,
      svgH,
    };
  }, [orderedDesc, stats, thresholdLevel, levelByNum]);

  const totalStay = stats.stayMin + stats.stayOther;

  const detailInfo = useMemo(() => {
    if (mode !== "longitudinal") {
      const minCount = stats.t1Counts[minLevel] ?? 0;
      return {
        dotColor: "#0874aa",
        text: `Komposisi ${cleanP1}: ${minCount.toLocaleString("id-ID")} anak (${formatIdPercent(minCount, stats.totalScoped)}) berada di Level ${minLevel}, sedangkan ${stats.t1ReachCount.toLocaleString("id-ID")} anak (${formatIdPercent(stats.t1ReachCount, stats.totalScoped)}) mencapai ≥ Level ${thresholdLevel}.`,
      };
    }

    if (stats.totalScoped === 0) {
      return {
        dotColor: "#64748b",
        text: "Belum ada siswa yang menyelesaikan kedua fase pada kombinasi filter ini.",
      };
    }

    if (highlight.type === "flow") {
      const flow = stats.flows.find(
        (f) => f.from === highlight.from && f.to === highlight.to
      );
      if (flow) {
        const diff = flow.to - flow.from;
        const targetColor =
          diff < 0 ? "#a8281c" : (levelByNum.get(flow.to)?.color ?? "#0874aa");
        let note = `tetap di Level ${flow.from}`;
        if (diff > 0) note = `naik ${diff} level`;
        else if (diff < 0) note = `turun ${Math.abs(diff)} level (perlu dicek ulang)`;
        else if (flow.from === maxLevel) note = `konsisten di Level ${maxLevel}`;
        else if (flow.from === minLevel)
          note = `masih bertahan di Level ${minLevel} (prioritas pendampingan)`;

        return {
          dotColor: targetColor,
          text: `${flow.count.toLocaleString("id-ID")} anak (${formatIdPercent(flow.count, stats.totalScoped)}) dari Level ${flow.from} → Level ${flow.to}: ${note}.`,
        };
      }
    }

    if (highlight.type === "left") {
      const lv = levelByNum.get(highlight.level);
      const count = stats.t1Counts[highlight.level] ?? 0;
      const movedUp = stats.flows
        .filter((f) => f.from === highlight.level && f.to > highlight.level)
        .reduce((acc, f) => acc + f.count, 0);
      return {
        dotColor: lv?.color ?? "#0874aa",
        text: `${cleanP1} Level ${highlight.level}: ${count.toLocaleString("id-ID")} anak (${formatIdPercent(count, stats.totalScoped)}). Sebanyak ${movedUp.toLocaleString("id-ID")} anak naik ke level lebih tinggi di ${cleanP2}.`,
      };
    }

    if (highlight.type === "right") {
      const lv = levelByNum.get(highlight.level);
      const c1 = stats.t1Counts[highlight.level] ?? 0;
      const c2 = stats.t2Counts[highlight.level] ?? 0;
      const diffC = c2 - c1;
      const diffTxt =
        diffC > 0
          ? `bertambah ${diffC} anak`
          : diffC < 0
            ? `berkurang ${Math.abs(diffC)} anak`
            : "tetap";
      return {
        dotColor: lv?.color ?? "#0874aa",
        text: `${cleanP2} Level ${highlight.level}: ${c2.toLocaleString("id-ID")} anak (${formatIdPercent(c2, stats.totalScoped)}), ${diffTxt} dibanding ${cleanP1}.`,
      };
    }

    return {
      dotColor: "#0874aa",
      text: `Ringkasan alur: ${stats.up.toLocaleString("id-ID")} anak naik level, ${totalStay.toLocaleString("id-ID")} anak tetap (${stats.stayMin} di Level ${minLevel}), dan ${stats.down.toLocaleString("id-ID")} anak turun level. Arahkan kursor ke pita untuk rincian.`,
    };
  }, [
    cleanP1,
    cleanP2,
    highlight,
    levelByNum,
    maxLevel,
    minLevel,
    mode,
    stats,
    thresholdLevel,
    totalStay,
  ]);

  const titleText =
    mode !== "longitudinal"
      ? `Komposisi peserta per jenjang pada ${cleanP1}`
      : stats.totalScoped > 0
        ? `${stats.up.toLocaleString("id-ID")} dari ${stats.totalScoped.toLocaleString("id-ID")} anak (${formatIdPercent(stats.up, stats.totalScoped)}) naik level pada cakupan ini`
        : "Tidak ada kohort berpasangan untuk ditampilkan";

  return (
    <section
      aria-label="Grafik 2 Alur Perpindahan Individu"
      className={styles.card}
      style={{ justifyContent: "space-between" }}
    >
      <div className={styles.cardHeader}>
        <div className={styles.cardTitleGroup}>
          <p className={styles.cardEyebrow}>
            Grafik 2 &middot;{" "}
            {mode === "longitudinal"
              ? `Alur Perpindahan Individu (Level ${minLevel}–${maxLevel})`
              : `Komposisi Jenjang Level (Level ${minLevel}–${maxLevel})`}
          </p>
          <h2 className={styles.cardTitle}>{titleText}</h2>
          <p className={styles.cardSubtitle}>
            {mode === "longitudinal"
              ? `Level ${maxLevel} berada di paling atas dan Level ${minLevel} di paling bawah; garis putus-putus mengikuti acuan jangkauan yang dipilih di Grafik 1.`
              : `Menampilkan sebaran anak per level pada ${cleanP1}. Diagram alur perpindahan (Sankey) otomatis aktif setelah fase pembanding tersedia.`}
          </p>
        </div>
      </div>

      {mode !== "longitudinal" ? (
        <div className={styles.baselineBox}>
          <div className={styles.baselineBars}>
            {orderedDesc.map((lv) => {
              const count = stats.t1Counts[lv.levelNumber] ?? 0;
              const pct = stats.totalScoped > 0 ? (count / stats.totalScoped) * 100 : 0;
              const isAboveThresh = lv.levelNumber >= thresholdLevel;
              return (
                <div key={lv.levelNumber} className={styles.baselineRow}>
                  <span
                    style={{
                      fontWeight: 700,
                      color: isAboveThresh ? "#102e50" : "#64748b",
                      whiteSpace: "nowrap",
                    }}
                  >
                    {lv.label}
                  </span>
                  <div className={styles.baselineTrack}>
                    <div
                      className={styles.baselineFill}
                      style={{
                        width: `${Math.max(pct, count > 0 ? 2 : 0)}%`,
                        backgroundColor: lv.color,
                      }}
                    />
                  </div>
                  <span className={styles.baselineValue}>
                    {displayMode === "pct"
                      ? `${formatIdPercent(count, stats.totalScoped)} (${count.toLocaleString("id-ID")})`
                      : `${count.toLocaleString("id-ID")} anak`}
                  </span>
                </div>
              );
            })}
          </div>
          <div className={styles.baselineNotice}>
            <strong>Info Mode Baseline:</strong> Baru ditemukan 1 fase asesmen ({cleanP1}). Setelah fase berikutnya selesai dikerjakan, kartu ini otomatis berubah menjadi <strong>Diagram Sankey Perpindahan Individu</strong>.
          </div>
        </div>
      ) : stats.totalScoped === 0 ? (
        <div style={{ padding: "40px 16px", textAlign: "center", fontSize: 13, color: "#64748b" }}>
          Belum ada siswa yang menyelesaikan kedua fase pada kombinasi filter ini.
        </div>
      ) : (
        <div className={styles.svgScroll}>
          <svg
            viewBox={`0 0 560 ${layout.svgH}`}
            style={{ width: "100%", minWidth: 420, height: "auto", display: "block", userSelect: "none" }}
            role="img"
            aria-label={`Diagram alur perpindahan anak dari Level ${minLevel} hingga Level ${maxLevel} antara ${cleanP1} dan ${cleanP2}`}
          >
            <text
              x={layout.leftBarX + layout.barW}
              y={18}
              textAnchor="end"
              fill="#102e50"
              fontSize="12"
              fontWeight="700"
            >
              T1 · {cleanP1.slice(0, 18)}
            </text>
            <text
              x={layout.rightBarX}
              y={18}
              textAnchor="start"
              fill="#102e50"
              fontSize="12"
              fontWeight="700"
            >
              T2 · {cleanP2.slice(0, 18)}
            </text>

            <g>
              {layout.ribbons.map((r) => {
                let opacity = r.baseOpacity;
                if (highlight.type === "flow") {
                  opacity =
                    highlight.from === r.from && highlight.to === r.to
                      ? 0.88
                      : 0.09;
                } else if (highlight.type === "left") {
                  opacity = highlight.level === r.from ? 0.85 : 0.09;
                } else if (highlight.type === "right") {
                  opacity = highlight.level === r.to ? 0.85 : 0.09;
                }

                return (
                  <path
                    key={`${r.from}-${r.to}`}
                    d={r.d}
                    fill={r.targetColor}
                    opacity={opacity}
                    style={{ cursor: "pointer", transition: "opacity 150ms ease" }}
                    tabIndex={0}
                    role="button"
                    aria-label={`${r.count} anak dari Level ${r.from} ke Level ${r.to}`}
                    onMouseEnter={() =>
                      setHighlight({ type: "flow", from: r.from, to: r.to })
                    }
                    onFocus={() =>
                      setHighlight({ type: "flow", from: r.from, to: r.to })
                    }
                    onClick={() =>
                      setHighlight((prev) =>
                        prev.type === "flow" &&
                        prev.from === r.from &&
                        prev.to === r.to
                          ? { type: "none" }
                          : { type: "flow", from: r.from, to: r.to }
                      )
                    }
                    onMouseLeave={() => setHighlight({ type: "none" })}
                    onBlur={() => setHighlight({ type: "none" })}
                  />
                );
              })}
            </g>

            {layout.threshLine && (
              <g>
                <line
                  x1={20}
                  y1={layout.threshLine.leftY}
                  x2={540}
                  y2={layout.threshLine.rightY}
                  stroke="#f2af3e"
                  strokeWidth="1.75"
                  strokeDasharray="5,3"
                />
                <rect
                  x={(layout.leftBarX + layout.barW + layout.rightBarX) / 2 - 50}
                  y={(layout.threshLine.leftY + layout.threshLine.rightY) / 2 - 18}
                  width={100}
                  height={18}
                  rx={9}
                  fill="#ffffff"
                  stroke="#f2af3e"
                  strokeWidth="1"
                />
                <text
                  x={(layout.leftBarX + layout.barW + layout.rightBarX) / 2}
                  y={(layout.threshLine.leftY + layout.threshLine.rightY) / 2 - 5}
                  textAnchor="middle"
                  fill="#102e50"
                  fontSize="11"
                  fontWeight="700"
                >
                  Acuan L{layout.threshLine.leftMax} | L{thresholdLevel}
                </text>
              </g>
            )}

            {orderedDesc.map((lv) => {
              const lp = layout.leftPos.get(lv.levelNumber);
              const rp = layout.rightPos.get(lv.levelNumber);
              const c1 = stats.t1Counts[lv.levelNumber] ?? 0;
              const c2 = stats.t2Counts[lv.levelNumber] ?? 0;
              if (!lp || !rp) return null;

              const lLabel =
                displayMode === "pct"
                  ? `${lv.shortLabel} · ${formatIdPercent(c1, stats.totalScoped)}`
                  : `${lv.shortLabel} · ${c1}`;
              const rLabel =
                displayMode === "pct"
                  ? `${lv.shortLabel} · ${formatIdPercent(c2, stats.totalScoped)}`
                  : `${lv.shortLabel} · ${c2}`;

              return (
                <g key={lv.levelNumber}>
                  {c1 > 0 && (
                    <rect
                      x={layout.leftBarX}
                      y={lp.y}
                      width={layout.barW}
                      height={lp.h}
                      rx={3}
                      fill={lv.color}
                      stroke={lv.levelNumber === minLevel ? "#9ec2dc" : "none"}
                      style={{ cursor: "pointer" }}
                      tabIndex={0}
                      role="button"
                      aria-label={`${cleanP1} ${lv.label}: ${c1} anak`}
                      onMouseEnter={() =>
                        setHighlight({ type: "left", level: lv.levelNumber })
                      }
                      onFocus={() =>
                        setHighlight({ type: "left", level: lv.levelNumber })
                      }
                      onMouseLeave={() => setHighlight({ type: "none" })}
                      onBlur={() => setHighlight({ type: "none" })}
                    />
                  )}
                  <text
                    x={layout.leftBarX - 8}
                    y={lp.y + Math.max(lp.h, 8) / 2 + 4}
                    textAnchor="end"
                    fill={c1 > 0 ? "#102e50" : "#94a3b8"}
                    fontSize="11.5"
                    fontWeight="600"
                  >
                    {lLabel}
                  </text>

                  {c2 > 0 && (
                    <rect
                      x={layout.rightBarX}
                      y={rp.y}
                      width={layout.barW}
                      height={rp.h}
                      rx={3}
                      fill={lv.color}
                      stroke={lv.levelNumber === minLevel ? "#9ec2dc" : "none"}
                      style={{ cursor: "pointer" }}
                      tabIndex={0}
                      role="button"
                      aria-label={`${cleanP2} ${lv.label}: ${c2} anak`}
                      onMouseEnter={() =>
                        setHighlight({ type: "right", level: lv.levelNumber })
                      }
                      onFocus={() =>
                        setHighlight({ type: "right", level: lv.levelNumber })
                      }
                      onMouseLeave={() => setHighlight({ type: "none" })}
                      onBlur={() => setHighlight({ type: "none" })}
                    />
                  )}
                  <text
                    x={layout.rightBarX + layout.barW + 8}
                    y={rp.y + Math.max(rp.h, 8) / 2 + 4}
                    textAnchor="start"
                    fill={c2 > 0 ? "#102e50" : "#94a3b8"}
                    fontSize="11.5"
                    fontWeight="600"
                  >
                    {rLabel}
                  </text>
                </g>
              );
            })}
          </svg>
        </div>
      )}

      <div aria-live="polite" className={styles.detailBar}>
        <span
          className={styles.detailDot}
          style={{ backgroundColor: detailInfo.dotColor }}
          aria-hidden="true"
        />
        <span>{detailInfo.text}</span>
      </div>
    </section>
  );
}
