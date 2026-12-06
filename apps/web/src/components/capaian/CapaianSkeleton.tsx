"use client";

import React from "react";
import styles from "./capaian.module.css";

export default function CapaianSkeleton() {
  return (
    <div
      className={styles.root}
      role="status"
      aria-live="polite"
      aria-label="Memuat data capaian dan perkembangan"
    >
      <div className={styles.headerCard}>
        <div className={styles.headerTop}>
          <div className={styles.headerTitleBlock} style={{ flex: 1 }}>
            <div className={styles.skeletonPulse} style={{ height: 12, width: 220 }} />
            <div className={styles.skeletonPulse} style={{ height: 28, width: 340, maxWidth: "100%" }} />
            <div className={styles.skeletonPulse} style={{ height: 16, width: 380, maxWidth: "100%" }} />
          </div>
          <div className={styles.headerActions}>
            <div className={styles.skeletonPulse} style={{ height: 36, width: 170 }} />
            <div className={styles.skeletonPulse} style={{ height: 36, width: 130 }} />
          </div>
        </div>

        <div className={styles.filterBox}>
          <div className={styles.filterRowPrimary}>
            <div className={styles.skeletonPulse} style={{ height: 40 }} />
            <div className={styles.skeletonPulse} style={{ height: 40 }} />
            <div className={styles.skeletonPulse} style={{ height: 40 }} />
          </div>
          <div className={styles.filterRowCommunity}>
            {Array.from({ length: 6 }).map((_, idx) => (
              <div key={idx} className={styles.skeletonPulse} style={{ height: 38 }} />
            ))}
          </div>
        </div>

        <div className={styles.skeletonPulse} style={{ height: 42, width: "100%" }} />
      </div>

      <div className={styles.kpiGrid}>
        {Array.from({ length: 4 }).map((_, idx) => (
          <div key={idx} className={styles.kpiCard}>
            <div className={styles.skeletonPulse} style={{ height: 14, width: 130 }} />
            <div className={styles.skeletonPulse} style={{ height: 28, width: 110 }} />
            <div className={styles.skeletonPulse} style={{ height: 14, width: 160 }} />
          </div>
        ))}
      </div>

      <div className={styles.card}>
        <div className={styles.skeletonPulse} style={{ height: 20, width: 320, maxWidth: "100%" }} />
        <div className={styles.skeletonPulse} style={{ height: 240, width: "100%" }} />
      </div>

      <div className={styles.twoColGrid}>
        <div className={styles.card}>
          <div className={styles.skeletonPulse} style={{ height: 20, width: 240 }} />
          <div className={styles.skeletonPulse} style={{ height: 240, width: "100%" }} />
        </div>
        <div className={styles.card}>
          <div className={styles.skeletonPulse} style={{ height: 20, width: 240 }} />
          <div className={styles.skeletonPulse} style={{ height: 240, width: "100%" }} />
        </div>
      </div>
    </div>
  );
}
