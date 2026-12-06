"use client";

import React, { useMemo, useState } from "react";
import { formatIdNumber } from "@/lib/capaian/aggregate";
import { formatPhaseLabel } from "@/lib/capaian/normalize";
import type {
  CapaianMode,
  CapaianScope,
  EquityItem,
  EquitySection,
} from "@/lib/capaian/types";
import styles from "./capaian.module.css";

interface EquityDumbbellChartProps {
  scope: CapaianScope;
  mode: CapaianMode;
  phase1Label: string | null;
  phase2Label: string | null;
  thresholdLevel: number;
  sections: EquitySection[];
}

export default function EquityDumbbellChart({
  scope,
  mode,
  phase1Label,
  phase2Label,
  thresholdLevel,
  sections,
}: EquityDumbbellChartProps) {
  const [hoveredItem, setHoveredItem] = useState<EquityItem | null>(null);
  const cleanP1 = formatPhaseLabel(phase1Label);
  const cleanP2 = formatPhaseLabel(phase2Label);

  const equityTitle = useMemo(() => {
    const sesSec = sections.find((s) => s.title.includes("SES"));
    const validSes = (sesSec?.items ?? []).filter(
      (i) => i.id !== "belum_ditentukan"
    );
    if (validSes.length >= 2) {
      const top = validSes[0];
      const bot = validSes[validSes.length - 1];
      if (
        mode === "longitudinal" &&
        top.stats.t2ReachPct !== null &&
        bot.stats.t2ReachPct !== null
      ) {
        const g1 = top.stats.t1ReachPct - bot.stats.t1ReachPct;
        const g2 = top.stats.t2ReachPct - bot.stats.t2ReachPct;
        const dirWord =
          Math.abs(g2) < Math.abs(g1)
            ? "menyempit"
            : Math.abs(g2) > Math.abs(g1)
              ? "melebar"
              : "tetap";
        return `Selisih ${top.label.replace("SES ", "")} vs ${bot.label.replace("SES ", "")} pada ≥ Level ${thresholdLevel} ${dirWord} dari ${formatIdNumber(g1, 1)} menjadi ${formatIdNumber(g2, 1)} poin`;
      }
      const g1 = top.stats.t1ReachPct - bot.stats.t1ReachPct;
      return `Selisih ${top.label.replace("SES ", "")} vs ${bot.label.replace("SES ", "")} pada ≥ Level ${thresholdLevel} sebesar ${formatIdNumber(Math.abs(g1), 1)} poin`;
    }
    return mode === "longitudinal"
      ? `Pergeseran jangkauan ≥ Level ${thresholdLevel} antar-subkelompok`
      : `Peta jangkauan ≥ Level ${thresholdLevel} antar-subkelompok (${cleanP1})`;
  }, [sections, mode, thresholdLevel, cleanP1]);

  const layout = useMemo(() => {
    const plotLeft = 186;
    const plotRight = 446;
    const plotWidth = plotRight - plotLeft;
    const xAt = (pct: number) => plotLeft + (pct / 100) * plotWidth;

    type RowPos =
      | { type: "header"; key: string; title: string; y: number }
      | { type: "item"; key: string; item: EquityItem; y: number };

    const rowPositions: RowPos[] = [];
    let y = 24;
    for (const sec of sections) {
      rowPositions.push({
        type: "header",
        key: `hdr-${sec.title}`,
        title: sec.title,
        y,
      });
      y += 18;
      for (const item of sec.items) {
        rowPositions.push({
          type: "item",
          key: `item-${sec.title}-${item.id}`,
          item,
          y,
        });
        y += 26;
      }
      y += 8;
    }

    const axisBottom = Math.max(y + 4, 130);
    return { plotLeft, plotRight, xAt, rowPositions, axisBottom };
  }, [sections]);

  const thirdLabel =
    scope === "community" ? "wilayah atau sekolah" : "kelas atau rombel";

  return (
    <section
      aria-label="Grafik 3 Peta Pemerataan Ala PISA"
      className={styles.card}
      style={{ justifyContent: "space-between" }}
    >
      <div className={styles.cardHeader}>
        <div className={styles.cardTitleGroup}>
          <p className={styles.cardEyebrow}>
            Grafik 3 &middot; Peta Pemerataan Ala PISA (Equity View)
          </p>
          <h2 className={styles.cardTitle}>{equityTitle}</h2>
          <p className={styles.cardSubtitle}>
            {mode === "longitudinal" ? (
              <>
                Persentase anak yang mencapai <strong>≥ Level {thresholdLevel}</strong>{" "}
                dari {cleanP1} (&#9675;) ke {cleanP2} (&#9679;) menurut gender, SES, dan{" "}
                {thirdLabel}.
              </>
            ) : (
              <>
                Persentase anak yang mencapai <strong>≥ Level {thresholdLevel}</strong>{" "}
                pada {cleanP1} (&#9679;) menurut gender, SES, dan {thirdLabel}.
              </>
            )}
          </p>
        </div>
      </div>

      {sections.length === 0 ? (
        <div style={{ padding: "40px 16px", textAlign: "center", fontSize: 13, color: "#64748b" }}>
          Tidak ada data subkelompok untuk ditampilkan pada filter ini.
        </div>
      ) : (
        <div className={styles.svgScroll}>
          <svg
            viewBox={`0 0 564 ${layout.axisBottom + 24}`}
            style={{ width: "100%", minWidth: 420, height: "auto", display: "block", userSelect: "none" }}
            role="img"
            aria-label={`Grafik peta pemerataan persentase jangkauan minimal Level ${thresholdLevel} menurut gender, SES, dan ${thirdLabel}`}
          >
            {[0, 25, 50, 75, 100].map((tick) => {
              const tx = layout.xAt(tick);
              const isMid = tick === 50;
              return (
                <g key={tick}>
                  <line
                    x1={tx}
                    y1={14}
                    x2={tx}
                    y2={layout.axisBottom}
                    stroke={isMid ? "#cbd5e1" : "#e2e8f0"}
                    strokeWidth={isMid ? "1.25" : "1"}
                    strokeDasharray={isMid ? "4,3" : "2,3"}
                  />
                  <text
                    x={tx}
                    y={layout.axisBottom + 16}
                    textAnchor="middle"
                    fill={isMid ? "#102e50" : "#64748b"}
                    fontSize="11.5"
                    fontWeight={isMid ? "600" : "400"}
                  >
                    {tick}%
                  </text>
                </g>
              );
            })}

            {layout.rowPositions.map((rp) => {
              if (rp.type === "header") {
                return (
                  <text
                    key={rp.key}
                    x={6}
                    y={rp.y + 4}
                    fill="#64748b"
                    fontSize="10.5"
                    fontWeight="700"
                    letterSpacing="0.05em"
                  >
                    {rp.title}
                  </text>
                );
              }

              const { item, y: ry } = rp;
              const s = item.stats;
              const x1 = layout.xAt(s.t1ReachPct);
              const x2 =
                mode === "longitudinal" && s.t2ReachPct !== null
                  ? layout.xAt(s.t2ReachPct)
                  : x1;
              const col = item.color;
              const shortLabel =
                item.label.length > 18 ? `${item.label.slice(0, 16)}…` : item.label;

              const delta = s.deltaReachPct ?? 0;
              const readout =
                mode === "longitudinal" && s.t2ReachPct !== null
                  ? `${formatIdNumber(s.t2ReachPct, 0)}% (${delta >= 0 ? "+" : ""}${formatIdNumber(delta, 1)})`
                  : `${formatIdNumber(s.t1ReachPct, 1)}%`;

              const dir = x2 >= x1 ? 1 : -1;
              const showArrow = mode === "longitudinal" && Math.abs(x2 - x1) > 6;
              const tip = x2 - dir * 4;
              const isHovered = hoveredItem?.id === item.id && hoveredItem?.label === item.label;

              return (
                <g
                  key={rp.key}
                  style={{ cursor: "pointer" }}
                  tabIndex={0}
                  role="button"
                  aria-label={
                    mode === "longitudinal" && s.t2ReachPct !== null
                      ? `${item.label} (n=${s.totalScoped}): minimal Level ${thresholdLevel} dari ${formatIdNumber(s.t1ReachPct, 1)}% ke ${formatIdNumber(s.t2ReachPct, 1)}%`
                      : `${item.label} (n=${s.totalScoped}): minimal Level ${thresholdLevel} sebesar ${formatIdNumber(s.t1ReachPct, 1)}%`
                  }
                  onMouseEnter={() => setHoveredItem(item)}
                  onFocus={() => setHoveredItem(item)}
                  onMouseLeave={() => setHoveredItem(null)}
                  onBlur={() => setHoveredItem(null)}
                >
                  <title>{item.label}</title>
                  <rect
                    x={2}
                    y={ry - 11}
                    width={560}
                    height={22}
                    rx={5}
                    fill="#0874aa"
                    opacity={isHovered ? 0.06 : 0}
                  />
                  <text
                    x={layout.plotLeft - 10}
                    y={ry + 4}
                    textAnchor="end"
                    fill={s.totalScoped < 10 ? "#df632f" : "#102e50"}
                    fontSize="11.5"
                    fontWeight="600"
                  >
                    {shortLabel} ({s.totalScoped.toLocaleString("id-ID")})
                  </text>

                  {mode === "longitudinal" ? (
                    <>
                      {showArrow && (
                        <>
                          <line
                            x1={x1 + dir * 4}
                            y1={ry}
                            x2={x2 - dir * 6}
                            y2={ry}
                            stroke={col}
                            strokeWidth="2.5"
                          />
                          <polygon
                            points={`${tip},${ry} ${tip - dir * 5.5},${ry - 3.5} ${tip - dir * 5.5},${ry + 3.5}`}
                            fill={col}
                          />
                        </>
                      )}
                      <circle
                        cx={x1}
                        cy={ry}
                        r={4.2}
                        fill="#ffffff"
                        stroke={col}
                        strokeWidth="2"
                      />
                      <circle cx={x2} cy={ry} r={5} fill={col} />
                    </>
                  ) : (
                    <>
                      <line
                        x1={layout.plotLeft}
                        y1={ry}
                        x2={x1}
                        y2={ry}
                        stroke={col}
                        strokeWidth="3"
                        strokeLinecap="round"
                        opacity="0.3"
                      />
                      <circle cx={x1} cy={ry} r={5.2} fill={col} />
                    </>
                  )}

                  <text
                    x={458}
                    y={ry + 4}
                    textAnchor="start"
                    fill="#102e50"
                    fontSize="11.5"
                    fontWeight="700"
                  >
                    {readout}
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
          style={{ backgroundColor: hoveredItem?.color ?? "#102e50" }}
          aria-hidden="true"
        />
        <span>
          {hoveredItem ? (
            <>
              <strong style={{ color: "#102e50" }}>
                {hoveredItem.label} (n ={" "}
                {hoveredItem.stats.totalScoped.toLocaleString("id-ID")}
                {hoveredItem.stats.totalScoped < 10
                  ? " · n kecil (<10), baca hati-hati"
                  : ""}
                ):
              </strong>{" "}
              {mode === "longitudinal" && hoveredItem.stats.t2ReachPct !== null ? (
                <>
                  Jangkauan ≥ Level {thresholdLevel} berubah dari{" "}
                  <strong>
                    {hoveredItem.stats.t1ReachCount.toLocaleString("id-ID")} (
                    {formatIdNumber(hoveredItem.stats.t1ReachPct, 1)}%)
                  </strong>{" "}
                  ke{" "}
                  <strong>
                    {hoveredItem.stats.t2ReachCount?.toLocaleString("id-ID")} (
                    {formatIdNumber(hoveredItem.stats.t2ReachPct, 1)}%)
                  </strong>{" "}
                  ({(hoveredItem.stats.deltaReachPct ?? 0) >= 0 ? "+" : ""}
                  {formatIdNumber(hoveredItem.stats.deltaReachPct ?? 0, 1)} poin).
                </>
              ) : (
                <>
                  Jangkauan ≥ Level {thresholdLevel} mencapai{" "}
                  <strong>
                    {hoveredItem.stats.t1ReachCount.toLocaleString("id-ID")} (
                    {formatIdNumber(hoveredItem.stats.t1ReachPct, 1)}%)
                  </strong>{" "}
                  dengan rata-rata Level {formatIdNumber(hoveredItem.stats.meanT1, 2)}.
                </>
              )}
            </>
          ) : (
            "Arahkan kursor ke salah satu baris untuk melihat rincian jumlah dan persentase tiap kelompok."
          )}
        </span>
      </div>
    </section>
  );
}
