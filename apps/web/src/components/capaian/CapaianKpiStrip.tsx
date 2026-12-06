"use client";

import React from "react";
import { formatIdNumber, formatIdPercent } from "@/lib/capaian/aggregate";
import { formatPhaseLabel } from "@/lib/capaian/normalize";
import type { CapaianStats, DisplayMode } from "@/lib/capaian/types";
import styles from "./capaian.module.css";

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
  const cleanPhase1 = formatPhaseLabel(phase1Label);

  if (n === 0) {
    const emptyCards = [
      { title: `Rata-rata Level (${minLevel}–${maxLevel})`, accent: "#102e50" },
      {
        title:
          mode === "longitudinal" ? "Anak Naik Level" : `Prioritas Level ${minLevel}`,
        accent: "#df632f",
      },
      {
        title:
          stats.kpiReach1Level !== null
            ? `Jangkauan ≥ Level ${stats.kpiReach1Level}`
            : "Total Peserta",
        accent: "#0874aa",
      },
      {
        title:
          stats.kpiReach2Level !== null
            ? `Jangkauan ≥ Level ${stats.kpiReach2Level}`
            : "Prioritas Pendampingan",
        accent: "#f2af3e",
      },
    ];

    return (
      <section aria-label="Ringkasan indikator utama" className={styles.kpiGrid}>
        {emptyCards.map((c) => (
          <div key={c.title} className={styles.kpiCard}>
            <div
              className={styles.kpiAccentBar}
              style={{ backgroundColor: c.accent }}
              aria-hidden="true"
            />
            <p className={styles.kpiLabel}>{c.title}</p>
            <p className={styles.kpiValue}>0</p>
            <p className={styles.kpiSub}>Tidak ada data pada filter ini</p>
          </div>
        ))}
      </section>
    );
  }

  const meanMain =
    mode === "longitudinal" && stats.meanT2 !== null
      ? `${formatIdNumber(stats.meanT1, 2)} → ${formatIdNumber(stats.meanT2, 2)}`
      : `Level ${formatIdNumber(stats.meanT1, 2)}`;

  const meanDeltaSign =
    stats.deltaMean !== null && stats.deltaMean >= 0 ? "+" : "";
  const meanSub =
    mode === "longitudinal" && stats.deltaMean !== null
      ? `${meanDeltaSign}${formatIdNumber(stats.deltaMean, 2)} level rata-rata`
      : `Dari ${n.toLocaleString("id-ID")} anak (${cleanPhase1})`;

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

  const hasR1 = stats.kpiReach1Level !== null;
  const card3Title = hasR1
    ? `Jangkauan ≥ Level ${stats.kpiReach1Level}`
    : "Total Peserta Aktif";
  let card3Main = `${n.toLocaleString("id-ID")} anak`;
  let card3Sub = "Kategori memiliki 1 jenjang level";

  if (hasR1) {
    if (
      mode === "longitudinal" &&
      stats.kpiReach1T2Pct !== null &&
      stats.kpiReach1T2Count !== null
    ) {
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

  const hasR2 = stats.kpiReach2Level !== null;
  const card4Title = hasR2
    ? `Jangkauan ≥ Level ${stats.kpiReach2Level}`
    : "Prioritas Pendampingan";
  let card4Main = `${stats.priorityCount.toLocaleString("id-ID")} anak`;
  let card4Sub = `Bertahan di L${minLevel} atau turun level`;

  if (hasR2) {
    if (
      mode === "longitudinal" &&
      stats.kpiReach2T2Pct !== null &&
      stats.kpiReach2T2Count !== null
    ) {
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
    <section aria-label="Ringkasan indikator utama" className={styles.kpiGrid}>
      <div className={styles.kpiCard}>
        <div
          className={styles.kpiAccentBar}
          style={{ backgroundColor: "#102e50" }}
          aria-hidden="true"
        />
        <p className={styles.kpiLabel}>
          Rata-rata Level ({minLevel}–{maxLevel})
        </p>
        <p className={styles.kpiValue}>{meanMain}</p>
        <p className={`${styles.kpiSub} ${styles.kpiSubTeal}`}>{meanSub}</p>
      </div>

      <div className={styles.kpiCard}>
        <div
          className={styles.kpiAccentBar}
          style={{
            backgroundColor: mode === "baseline" ? "#df632f" : "#0874aa",
          }}
          aria-hidden="true"
        />
        <p className={styles.kpiLabel}>{card2Title}</p>
        <p className={styles.kpiValue}>{card2Main}</p>
        <p
          className={`${styles.kpiSub} ${
            mode === "baseline" && stats.priorityCount > 0 ? styles.kpiSubWarn : ""
          }`}
        >
          {card2Sub}
        </p>
      </div>

      <div className={styles.kpiCard}>
        <div
          className={styles.kpiAccentBar}
          style={{ backgroundColor: "#0874aa" }}
          aria-hidden="true"
        />
        <p className={styles.kpiLabel}>{card3Title}</p>
        <p className={styles.kpiValue}>{card3Main}</p>
        <p className={`${styles.kpiSub} ${styles.kpiSubTeal}`}>{card3Sub}</p>
      </div>

      <div className={styles.kpiCard}>
        <div
          className={styles.kpiAccentBar}
          style={{ backgroundColor: "#f2af3e" }}
          aria-hidden="true"
        />
        <p className={styles.kpiLabel}>{card4Title}</p>
        <p className={styles.kpiValue}>{card4Main}</p>
        <p className={styles.kpiSub}>{card4Sub}</p>
      </div>
    </section>
  );
}
