"use client";

import React, { useMemo, useState } from "react";
import { formatIdNumber } from "@/lib/capaian/aggregate";
import type {
  CapaianMode,
  CapaianScope,
  EquityItem,
  EquitySection,
} from "@/lib/capaian/types";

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

  // Hitung takeaway selisih SES tertinggi vs terendah (selain belum_ditentukan)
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
      : `Peta jangkauan ≥ Level ${thresholdLevel} antar-subkelompok (${phase1Label ?? "Tahap 1"})`;
  }, [sections, mode, thresholdLevel, phase1Label]);

  // Hitung posisi Y tiap header seksi dan baris item (geometri identik dengan referensi)
  const layout = useMemo(() => {
    const plotLeft = 175;
    const plotRight = 440;
    const plotWidth = plotRight - plotLeft;
    const xAt = (pct: number) => plotLeft + (pct / 100) * plotWidth;

    type RowPos =
      | { type: "header"; key: string; title: string; y: number }
      | { type: "item"; key: string; item: EquityItem; y: number };

    const rowPositions: RowPos[] = [];
    let y = 22;
    for (const sec of sections) {
      rowPositions.push({
        type: "header",
        key: `hdr-${sec.title}`,
        title: sec.title,
        y,
      });
      y += 16;
      for (const item of sec.items) {
        rowPositions.push({
          type: "item",
          key: `item-${sec.title}-${item.id}`,
          item,
          y,
        });
        y += 24;
      }
      y += 6;
    }

    const axisBottom = Math.max(y + 2, 120);
    return { plotLeft, plotRight, xAt, rowPositions, axisBottom };
  }, [sections]);

  const thirdLabel =
    scope === "community" ? "wilayah atau sekolah" : "kelas atau rombel";

  return (
    <section
      aria-label="Grafik 3 Peta Pemerataan Ala PISA"
      className="rounded-xl border border-slate-200 bg-white p-4 sm:p-5 flex flex-col justify-between space-y-3 min-w-0 shadow-xs"
    >
      <div className="space-y-1 border-b border-slate-100 pb-3">
        <p className="text-xs font-semibold uppercase tracking-wider text-slate-500">
          Grafik 3 &middot; Peta Pemerataan Ala PISA (Equity View)
        </p>
        <h2
          className="text-sm sm:text-base font-bold text-[#102e50] leading-snug"
          style={{ fontFamily: "var(--font-heading)" }}
        >
          {equityTitle}
        </h2>
        <p className="text-xs text-slate-600">
          {mode === "longitudinal" ? (
            <>
              Persentase anak yang mencapai <strong>≥ Level {thresholdLevel}</strong> dari{" "}
              {phase1Label ?? "Tahap 1"} (&#9675;) ke {phase2Label ?? "Tahap 2"} (&#9679;) menurut gender, SES, dan {thirdLabel}.
            </>
          ) : (
            <>
              Persentase anak yang mencapai <strong>≥ Level {thresholdLevel}</strong> pada{" "}
              {phase1Label ?? "Tahap 1"} (&#9679;) menurut gender, SES, dan {thirdLabel}.
            </>
          )}
        </p>
      </div>

      {sections.length === 0 ? (
        <div className="py-12 text-center text-xs text-slate-500">
          Tidak ada data subkelompok untuk ditampilkan pada filter ini.
        </div>
      ) : (
        <div className="w-full overflow-x-auto">
          <svg
            viewBox={`0 0 540 ${layout.axisBottom + 24}`}
            className="w-full min-w-[400px] h-auto block select-none"
            role="img"
            aria-label={`Grafik peta pemerataan persentase jangkauan minimal Level ${thresholdLevel} menurut gender, SES, dan ${thirdLabel}`}
          >
            {/* Grid Vertikal 0% - 100% */}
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

            {/* Baris Header Seksi & Dumbbell */}
            {layout.rowPositions.map((rp) => {
              if (rp.type === "header") {
                return (
                  <text
                    key={rp.key}
                    x={6}
                    y={rp.y + 4}
                    fill="#64748b"
                    fontSize="11"
                    fontWeight="700"
                    letterSpacing="0.03em"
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
                  : `${formatIdNumber(s.t1ReachPct, 0)}% (${s.t1ReachCount}/${s.totalScoped})`;

              const dir = x2 >= x1 ? 1 : -1;
              const showArrow = mode === "longitudinal" && Math.abs(x2 - x1) > 6;
              const tip = x2 - dir * 4;

              return (
                <g
                  key={rp.key}
                  className="cursor-pointer"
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
                  <text
                    x={layout.plotLeft - 8}
                    y={ry + 4}
                    textAnchor="end"
                    fill={s.totalScoped < 10 ? "#df632f" : "#102e50"}
                    fontSize="11.5"
                    fontWeight="600"
                  >
                    {shortLabel} ({s.totalScoped})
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
                        strokeWidth="2"
                        opacity="0.35"
                      />
                      <circle cx={x1} cy={ry} r={5} fill={col} />
                    </>
                  )}

                  <text
                    x={450}
                    y={ry + 4}
                    textAnchor="start"
                    fill="#102e50"
                    fontSize="11.5"
                    fontWeight="600"
                  >
                    {readout}
                  </text>
                </g>
              );
            })}
          </svg>
        </div>
      )}

      {/* Baris Rincian Live */}
      <div
        aria-live="polite"
        className="pt-2.5 border-t border-slate-100 text-xs text-slate-700 flex items-start gap-2"
      >
        <span
          className="inline-block w-2 h-2 rounded-full mt-1.5 shrink-0"
          style={{ backgroundColor: hoveredItem?.color ?? "#102e50" }}
          aria-hidden="true"
        />
        <span className="tabular-nums">
          {hoveredItem ? (
            <>
              <strong className="text-[#102e50]">
                {hoveredItem.label} (n = {hoveredItem.stats.totalScoped.toLocaleString("id-ID")}
                {hoveredItem.stats.totalScoped < 10 ? " · n kecil (<10), baca hati-hati" : ""}):
              </strong>{" "}
              {mode === "longitudinal" && hoveredItem.stats.t2ReachPct !== null ? (
                <>
                  Jangkauan ≥ Level {thresholdLevel} berubah dari{" "}
                  <strong>
                    {hoveredItem.stats.t1ReachCount} ({formatIdNumber(hoveredItem.stats.t1ReachPct, 1)}%)
                  </strong>{" "}
                  ke{" "}
                  <strong>
                    {hoveredItem.stats.t2ReachCount} ({formatIdNumber(hoveredItem.stats.t2ReachPct, 1)}%)
                  </strong>{" "}
                  ({(hoveredItem.stats.deltaReachPct ?? 0) >= 0 ? "+" : ""}
                  {formatIdNumber(hoveredItem.stats.deltaReachPct ?? 0, 1)} poin).
                </>
              ) : (
                <>
                  Jangkauan ≥ Level {thresholdLevel} mencapai{" "}
                  <strong>
                    {hoveredItem.stats.t1ReachCount} ({formatIdNumber(hoveredItem.stats.t1ReachPct, 1)}%)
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
