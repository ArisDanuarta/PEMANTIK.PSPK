"use client";

import React from "react";
import { formatIdNumber, formatIdPercent } from "@/lib/capaian/aggregate";
import type { CapaianStats, DisplayMode } from "@/lib/capaian/types";

interface CapaianKpiStripProps {
  stats: CapaianStats;
  displayMode: DisplayMode;
  phase1Label: string | null;
}

export default function CapaianKpiStrip({
  stats,
  displayMode,
  phase1Label,
}: CapaianKpiStripProps) {
  const { totalScoped: n, mode, minLevel, maxLevel } = stats;

  if (n === 0) {
    const emptyCards = [
      `Rata-rata Level (${minLevel}–${maxLevel})`,
      mode === "longitudinal" ? "Anak Naik Level" : `Prioritas Level ${minLevel}`,
      stats.kpiReach1Level !== null
        ? `Jangkauan ≥ Level ${stats.kpiReach1Level}`
        : "Total Peserta",
      stats.kpiReach2Level !== null
        ? `Jangkauan ≥ Level ${stats.kpiReach2Level}`
        : "Prioritas Pendampingan",
    ];

    return (
      <section
        aria-label="Ringkasan indikator utama"
        className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-3.5"
      >
        {emptyCards.map((title) => (
          <div
            key={title}
            className="rounded-xl border border-slate-200 bg-white p-4 space-y-1 min-w-0 shadow-xs"
          >
            <p className="text-xs font-medium text-slate-600">{title}</p>
            <p className="text-xl font-bold tabular-nums text-[#102e50]">0</p>
            <p className="text-xs text-slate-500">Tidak ada data pada filter ini</p>
          </div>
        ))}
      </section>
    );
  }

  // Kartu 1: Rata-rata Level
  const meanMain =
    mode === "longitudinal" && stats.meanT2 !== null
      ? `${formatIdNumber(stats.meanT1, 2)} → ${formatIdNumber(stats.meanT2, 2)}`
      : `Level ${formatIdNumber(stats.meanT1, 2)}`;

  const meanDeltaSign =
    stats.deltaMean !== null && stats.deltaMean >= 0 ? "+" : "";
  const meanSub =
    mode === "longitudinal" && stats.deltaMean !== null
      ? `${meanDeltaSign}${formatIdNumber(stats.deltaMean, 2)} level rata-rata`
      : `Dari ${n.toLocaleString("id-ID")} anak (${phase1Label ?? "Tahap 1"})`;

  // Kartu 2: Anak Naik Level (longitudinal) atau Prioritas Level Terendah (baseline)
  const card2Title =
    mode === "longitudinal"
      ? "Anak Naik Level"
      : `Prioritas Pendampingan (L${minLevel})`;
  const card2Main =
    mode === "longitudinal"
      ? displayMode === "pct"
        ? formatIdPercent(stats.up, n)
        : `${stats.up.toLocaleString("id-ID")} dari ${n.toLocaleString("id-ID")}`
      : displayMode === "pct"
        ? formatIdPercent(stats.priorityCount, n)
        : `${stats.priorityCount.toLocaleString("id-ID")} dari ${n.toLocaleString("id-ID")}`;

  const card2Sub =
    mode === "longitudinal"
      ? displayMode === "pct"
        ? `${stats.up.toLocaleString("id-ID")} dari ${n.toLocaleString("id-ID")} anak naik ≥ 1 level`
        : `${formatIdPercent(stats.up, n)} anak naik ≥ 1 level`
      : displayMode === "pct"
        ? `${stats.priorityCount.toLocaleString("id-ID")} anak berada di Level ${minLevel}`
        : `${formatIdPercent(stats.priorityCount, n)} berada di Level ${minLevel}`;

  // Kartu 3: Jangkauan >= kpiReach1Level
  const hasR1 = stats.kpiReach1Level !== null;
  const card3Title = hasR1
    ? `Jangkauan ≥ Level ${stats.kpiReach1Level}`
    : "Total Peserta Aktif";
  let card3Main = `${n.toLocaleString("id-ID")} anak`;
  let card3Sub = "Kategori memiliki 1 jenjang level";

  if (hasR1) {
    if (mode === "longitudinal" && stats.kpiReach1T2Pct !== null && stats.kpiReach1T2Count !== null) {
      const diffPct = stats.kpiReach1T2Pct - stats.kpiReach1T1Pct;
      const diffSign = diffPct >= 0 ? "+" : "";
      const minCountT1 = stats.t1Counts[minLevel] ?? 0;
      const minCountT2 = stats.t2Counts[minLevel] ?? 0;
      if (displayMode === "pct") {
        card3Main = `${formatIdNumber(stats.kpiReach1T1Pct, 1)}% → ${formatIdNumber(stats.kpiReach1T2Pct, 1)}%`;
        card3Sub = `${diffSign}${formatIdNumber(diffPct, 1)} poin · L${minLevel}: ${minCountT1} → ${minCountT2}`;
      } else {
        card3Main = `${stats.kpiReach1T1Count} → ${stats.kpiReach1T2Count} anak`;
        const diffCount = stats.kpiReach1T2Count - stats.kpiReach1T1Count;
        card3Sub = `${diffCount >= 0 ? "+" : ""}${diffCount} anak mencapai ≥ L${stats.kpiReach1Level}`;
      }
    } else {
      card3Main =
        displayMode === "pct"
          ? `${formatIdNumber(stats.kpiReach1T1Pct, 1)}%`
          : `${stats.kpiReach1T1Count.toLocaleString("id-ID")} anak`;
      card3Sub =
        displayMode === "pct"
          ? `${stats.kpiReach1T1Count.toLocaleString("id-ID")} dari ${n.toLocaleString("id-ID")} anak`
          : `${formatIdNumber(stats.kpiReach1T1Pct, 1)}% dari total cakupan`;
    }
  }

  // Kartu 4: Jangkauan >= kpiReach2Level
  const hasR2 = stats.kpiReach2Level !== null;
  const card4Title = hasR2
    ? `Jangkauan ≥ Level ${stats.kpiReach2Level}`
    : "Prioritas Pendampingan";
  let card4Main = `${stats.priorityCount.toLocaleString("id-ID")} anak`;
  let card4Sub = `Bertahan di L${minLevel} atau turun level`;

  if (hasR2) {
    if (mode === "longitudinal" && stats.kpiReach2T2Pct !== null && stats.kpiReach2T2Count !== null) {
      const diffPct = stats.kpiReach2T2Pct - stats.kpiReach2T1Pct;
      const diffSign = diffPct >= 0 ? "+" : "";
      if (displayMode === "pct") {
        card4Main = `${formatIdNumber(stats.kpiReach2T1Pct, 1)}% → ${formatIdNumber(stats.kpiReach2T2Pct, 1)}%`;
        card4Sub = `${diffSign}${formatIdNumber(diffPct, 1)} poin (${stats.kpiReach2T1Count} → ${stats.kpiReach2T2Count} anak)`;
      } else {
        card4Main = `${stats.kpiReach2T1Count} → ${stats.kpiReach2T2Count} anak`;
        const diffCount = stats.kpiReach2T2Count - stats.kpiReach2T1Count;
        card4Sub = `${diffCount >= 0 ? "+" : ""}${diffCount} anak mencapai ≥ L${stats.kpiReach2Level}`;
      }
    } else {
      card4Main =
        displayMode === "pct"
          ? `${formatIdNumber(stats.kpiReach2T1Pct, 1)}%`
          : `${stats.kpiReach2T1Count.toLocaleString("id-ID")} anak`;
      card4Sub =
        displayMode === "pct"
          ? `${stats.kpiReach2T1Count.toLocaleString("id-ID")} dari ${n.toLocaleString("id-ID")} anak`
          : `${formatIdNumber(stats.kpiReach2T1Pct, 1)}% dari total cakupan`;
    }
  }

  return (
    <section
      aria-label="Ringkasan indikator utama"
      className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-3.5"
    >
      <div className="rounded-xl border border-slate-200 bg-white p-4 space-y-1 min-w-0 shadow-xs">
        <p className="text-xs font-medium text-slate-600">
          Rata-rata Level ({minLevel}–{maxLevel})
        </p>
        <p className="text-lg sm:text-xl font-bold tabular-nums text-[#102e50]">
          {meanMain}
        </p>
        <p className="text-xs font-medium tabular-nums text-[#0874aa]">
          {meanSub}
        </p>
      </div>

      <div className="rounded-xl border border-slate-200 bg-white p-4 space-y-1 min-w-0 shadow-xs">
        <p className="text-xs font-medium text-slate-600">{card2Title}</p>
        <p className="text-lg sm:text-xl font-bold tabular-nums text-[#102e50]">
          {card2Main}
        </p>
        <p
          className={`text-xs tabular-nums ${
            mode === "baseline" && stats.priorityCount > 0
              ? "font-medium text-[#df632f]"
              : "text-slate-600"
          }`}
        >
          {card2Sub}
        </p>
      </div>

      <div className="rounded-xl border border-slate-200 bg-white p-4 space-y-1 min-w-0 shadow-xs">
        <p className="text-xs font-medium text-slate-600">{card3Title}</p>
        <p className="text-lg sm:text-xl font-bold tabular-nums text-[#102e50]">
          {card3Main}
        </p>
        <p className="text-xs font-medium tabular-nums text-[#0874aa]">
          {card3Sub}
        </p>
      </div>

      <div className="rounded-xl border border-slate-200 bg-white p-4 space-y-1 min-w-0 shadow-xs">
        <p className="text-xs font-medium text-slate-600">{card4Title}</p>
        <p className="text-lg sm:text-xl font-bold tabular-nums text-[#102e50]">
          {card4Main}
        </p>
        <p className="text-xs text-slate-600 tabular-nums">{card4Sub}</p>
      </div>
    </section>
  );
}
