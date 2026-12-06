"use client";

import React, { useEffect, useMemo, useState } from "react";
import { formatPhaseLabel } from "@/lib/capaian/normalize";
import type {
  CapaianLevelScaleItem,
  CapaianMode,
  CapaianScope,
  CapaianStats,
  PairedStudentRecord,
  TrajectoryFilterKey,
} from "@/lib/capaian/types";
import styles from "./capaian.module.css";

interface IndividualTrajectoryListProps {
  scope: CapaianScope;
  mode: CapaianMode;
  phase1Label: string | null;
  phase2Label: string | null;
  records: PairedStudentRecord[];
  levels: CapaianLevelScaleItem[];
  stats: CapaianStats;
  thresholdLevel: number;
  isAnonymous: boolean;
  activeFilter: TrajectoryFilterKey;
  onFilterChange: (nextFilter: TrajectoryFilterKey) => void;
}

const PAGE_STEP = 60;

export default function IndividualTrajectoryList({
  scope,
  mode,
  phase1Label,
  phase2Label,
  records,
  levels,
  stats,
  thresholdLevel,
  isAnonymous,
  activeFilter,
  onFilterChange,
}: IndividualTrajectoryListProps) {
  const [searchInput, setSearchInput] = useState("");
  const [debouncedQuery, setDebouncedQuery] = useState("");
  const [visibleLimit, setVisibleLimit] = useState(PAGE_STEP);

  const cleanP1 = formatPhaseLabel(phase1Label);
  const cleanP2 = formatPhaseLabel(phase2Label);

  useEffect(() => {
    const timer = setTimeout(() => {
      setDebouncedQuery(searchInput.trim().toLowerCase());
      setVisibleLimit(PAGE_STEP);
    }, 300);
    return () => clearTimeout(timer);
  }, [searchInput]);

  const minLevel = levels[0]?.levelNumber ?? 0;

  const levelByNum = useMemo(() => {
    const map = new Map<number, CapaianLevelScaleItem>();
    for (const lv of levels) map.set(lv.levelNumber, lv);
    return map;
  }, [levels]);

  const baseRecords = useMemo(
    () =>
      mode === "longitudinal"
        ? records.filter((r) => r.cohortStatus === "matched")
        : records.filter((r) => r.t1 !== null),
    [records, mode]
  );

  const filterTabs: { id: TrajectoryFilterKey; label: string }[] = useMemo(() => {
    if (mode === "longitudinal") {
      return [
        { id: "all", label: `Semua (${stats.totalScoped.toLocaleString("id-ID")})` },
        { id: "up", label: `Naik Level (${stats.up.toLocaleString("id-ID")})` },
        {
          id: "stay_min",
          label: `Tetap di L${minLevel} (${stats.stayMin.toLocaleString("id-ID")})`,
        },
        {
          id: "stay_other",
          label: `Tetap Lainnya (${stats.stayOther.toLocaleString("id-ID")})`,
        },
        { id: "down", label: `Turun (${stats.down.toLocaleString("id-ID")})` },
      ];
    }
    return [
      { id: "all", label: `Semua (${stats.totalScoped.toLocaleString("id-ID")})` },
      {
        id: "prioritas",
        label: `Prioritas L${minLevel} (${(stats.t1Counts[minLevel] ?? 0).toLocaleString("id-ID")})`,
      },
      ...levels.slice(1).map((lv) => ({
        id: `level:${lv.levelNumber}` as TrajectoryFilterKey,
        label: `${lv.shortLabel} (${(stats.t1Counts[lv.levelNumber] ?? 0).toLocaleString("id-ID")})`,
      })),
    ];
  }, [mode, stats, minLevel, levels]);

  const filteredRecords = useMemo(() => {
    return baseRecords
      .filter((child) => {
        if (mode === "longitudinal") {
          const diff = child.diff ?? 0;
          if (activeFilter === "up" && !(diff > 0)) return false;
          if (activeFilter === "stay_min" && !(diff === 0 && child.t1 === minLevel))
            return false;
          if (
            activeFilter === "stay_other" &&
            !(diff === 0 && child.t1 !== null && child.t1 > minLevel)
          ) {
            return false;
          }
          if (activeFilter === "down" && !(diff < 0)) return false;
          if (
            activeFilter === "prioritas" &&
            !((diff === 0 && child.t1 === minLevel) || diff < 0)
          ) {
            return false;
          }
        } else {
          if (activeFilter === "prioritas" && child.t1 !== minLevel) return false;
          if (activeFilter.startsWith("level:")) {
            const targetLv = Number(activeFilter.slice(6));
            if (child.t1 !== targetLv) return false;
          }
        }

        if (debouncedQuery) {
          const haystack = isAnonymous
            ? `${child.anonCode} ${child.schoolName} ${child.cityLabel} ${child.rombelLabel}`.toLowerCase()
            : `${child.realName} ${child.nisn ?? ""} ${child.anonCode} ${child.schoolName} ${child.cityLabel} ${child.rombelLabel}`.toLowerCase();
          if (!haystack.includes(debouncedQuery)) return false;
        }
        return true;
      })
      .sort((a, b) => {
        if (mode === "longitudinal") {
          const da = a.diff ?? 0;
          const db = b.diff ?? 0;
          if (activeFilter === "prioritas") {
            return (
              da - db ||
              (a.t2 ?? 0) - (b.t2 ?? 0) ||
              (isAnonymous
                ? a.anonCode.localeCompare(b.anonCode)
                : a.realName.localeCompare(b.realName, "id"))
            );
          }
          return (
            db - da ||
            (b.t2 ?? 0) - (a.t2 ?? 0) ||
            (isAnonymous
              ? a.anonCode.localeCompare(b.anonCode)
              : a.realName.localeCompare(b.realName, "id"))
          );
        }
        return (
          (a.t1 ?? 0) - (b.t1 ?? 0) ||
          (isAnonymous
            ? a.anonCode.localeCompare(b.anonCode)
            : a.realName.localeCompare(b.realName, "id"))
        );
      });
  }, [baseRecords, mode, activeFilter, minLevel, debouncedQuery, isAnonymous]);

  const visibleSlice = useMemo(
    () => filteredRecords.slice(0, visibleLimit),
    [filteredRecords, visibleLimit]
  );

  const svgWidth = Math.max(250, levels.length * 46);
  const stopXByLevel = useMemo(() => {
    const map = new Map<number, number>();
    const count = Math.max(levels.length, 1);
    const step = svgWidth / count;
    levels.forEach((lv, idx) => {
      map.set(lv.levelNumber, idx * step + step / 2);
    });
    return map;
  }, [levels, svgWidth]);

  const thresholdX = useMemo(() => {
    const idx = levels.findIndex((lv) => lv.levelNumber === thresholdLevel);
    if (idx <= 0) return null;
    const step = svgWidth / Math.max(levels.length, 1);
    return idx * step;
  }, [levels, thresholdLevel, svgWidth]);

  const handleSelectFilter = (next: TrajectoryFilterKey) => {
    onFilterChange(next);
    setVisibleLimit(PAGE_STEP);
  };

  return (
    <section
      id="trajectory-section"
      aria-label="Grafik 4 Peta Panah Capaian Individu"
      className={styles.card}
    >
      <div className={styles.cardHeader}>
        <div className={styles.cardTitleGroup}>
          <p className={styles.cardEyebrow}>
            Grafik 4 &middot; Peta Panah Capaian Individu
          </p>
          <h2 className={styles.cardTitle}>
            {mode === "longitudinal"
              ? `Jejak capaian ${baseRecords.length.toLocaleString("id-ID")} siswa dari ${cleanP1} ke ${cleanP2}`
              : `Capaian ${baseRecords.length.toLocaleString("id-ID")} siswa pada ${cleanP1} (Mode Baseline)`}
          </h2>
          <p className={styles.cardSubtitle}>
            {mode === "longitudinal" ? (
              <>
                Lingkaran kosong (&#9675;) menandai level Tahap 1, titik penuh (&#9679;) menandai level Tahap 2.{" "}
              </>
            ) : (
              <>Titik penuh (&#9679;) menandai level capaian terbaik siswa pada {cleanP1}. </>
            )}
            {isAnonymous
              ? "Mode Anonim aktif: nama dan NISN disamarkan."
              : "Menampilkan nama asli siswa (aktifkan Mode Anonim di atas untuk paparan publik)."}
          </p>
        </div>

        <div className={styles.g4Toolbar}>
          <div className={styles.searchWrap}>
            <label htmlFor="capaian-search-student" className="sr-only">
              {isAnonymous
                ? "Cari kode siswa atau sekolah"
                : "Cari nama siswa, NISN, atau sekolah"}
            </label>
            <svg
              width="15"
              height="15"
              viewBox="0 0 24 24"
              fill="none"
              stroke="currentColor"
              strokeWidth="2"
              strokeLinecap="round"
              strokeLinejoin="round"
              className={styles.searchIcon}
              aria-hidden="true"
            >
              <circle cx="11" cy="11" r="8" />
              <line x1="21" y1="21" x2="16.65" y2="16.65" />
            </svg>
            <input
              id="capaian-search-student"
              type="search"
              value={searchInput}
              onChange={(e) => setSearchInput(e.target.value)}
              placeholder={
                isAnonymous
                  ? "Cari kode anonim / sekolah..."
                  : scope === "community"
                    ? "Cari nama / NISN / sekolah..."
                    : "Cari nama / NISN / kelas..."
              }
              className={`${styles.searchInput} ${styles.searchInputWithIcon}`}
            />
          </div>

          <div
            role="group"
            aria-label="Filter status perkembangan individu"
            className={styles.filterTabs}
          >
            {filterTabs.map((tab) => {
              const active = activeFilter === tab.id;
              return (
                <button
                  key={tab.id}
                  type="button"
                  aria-pressed={active}
                  onClick={() => handleSelectFilter(tab.id)}
                  className={`${styles.tabBtn} ${
                    active ? styles.tabBtnActive : ""
                  }`}
                >
                  {tab.label}
                </button>
              );
            })}
          </div>
        </div>
      </div>

      {activeFilter === "prioritas" && (
        <div className={styles.priorityBanner}>
          <span>
            {mode === "longitudinal" ? (
              <>
                Menampilkan gabungan <strong>Prioritas Pendampingan</strong> (siswa yang masih tertahan di Level {minLevel} atau mengalami penurunan level).
              </>
            ) : (
              <>
                Menampilkan <strong>Prioritas Pendampingan Awal</strong> (siswa yang berada di Level {minLevel}).
              </>
            )}
          </span>
          <button
            type="button"
            onClick={() => handleSelectFilter("all")}
            className={styles.noteLinkBtn}
          >
            Tampilkan semua
          </button>
        </div>
      )}

      <div className={styles.svgScroll}>
        <div className={styles.trajectoryFrame}>
          <div className={styles.trajectoryHead}>
            <div>{isAnonymous ? "Kode Siswa" : "Nama Siswa"}</div>
            <div>{scope === "community" ? "Sekolah & Wilayah" : "Kelas / Rombel"}</div>
            <div>{scope === "community" ? "Kelas · Gender · SES" : "Gender · SES"}</div>
            <div
              style={{
                display: "grid",
                gridTemplateColumns: `repeat(${Math.max(levels.length, 1)}, minmax(0, 1fr))`,
                textAlign: "center",
              }}
            >
              {levels.map((lv) => (
                <span key={lv.levelNumber}>{lv.shortLabel}</span>
              ))}
            </div>
            <div style={{ textAlign: "right" }}>Status</div>
          </div>

          <div
            className={styles.trajectoryBody}
            tabIndex={0}
            aria-label="Daftar lintasan capaian individu siswa"
          >
            {visibleSlice.length === 0 ? (
              <p style={{ padding: "32px 16px", textAlign: "center", fontSize: 13, color: "#64748b", margin: 0 }}>
                Tidak ada siswa dalam kategori ini pada filter yang dipilih.
              </p>
            ) : (
              visibleSlice.map((child) => {
                const displayIdentity = isAnonymous ? child.anonCode : child.realName;
                const t1Val = child.t1 ?? minLevel;
                const t2Val = child.t2 ?? t1Val;
                const diff = mode === "longitudinal" ? (child.diff ?? 0) : 0;

                const x1 = stopXByLevel.get(t1Val) ?? 25;
                const x2 = stopXByLevel.get(t2Val) ?? x1;
                const col1 =
                  t1Val === minLevel
                    ? "#78abcf"
                    : (levelByNum.get(t1Val)?.color ?? "#0874aa");
                const col2 =
                  diff < 0
                    ? "#a8281c"
                    : t2Val === minLevel
                      ? "#df632f"
                      : (levelByNum.get(t2Val)?.color ?? "#0874aa");

                const gShort =
                  child.genderKey === "P"
                    ? "P"
                    : child.genderKey === "L"
                      ? "L"
                      : "-";

                let badgeText = `L${t1Val}`;
                let badgeBg = "#f1f5f9";
                let badgeColor = "#334155";
                if (mode === "longitudinal") {
                  if (diff > 0) {
                    badgeText = `+${diff}`;
                    badgeBg = "#e0f2fe";
                    badgeColor = "#0874aa";
                  } else if (diff < 0) {
                    badgeText = `${diff}`;
                    badgeBg = "#fef2f2";
                    badgeColor = "#a8281c";
                  } else if (t1Val === minLevel) {
                    badgeText = `Tetap L${minLevel}`;
                    badgeBg = "#fff7ed";
                    badgeColor = "#c2410c";
                  } else {
                    badgeText = "Tetap";
                  }
                } else if (t1Val === minLevel) {
                  badgeBg = "#fff7ed";
                  badgeColor = "#c2410c";
                } else {
                  badgeBg = "#e0f2fe";
                  badgeColor = "#102e50";
                }

                const dir = diff > 0 ? 1 : -1;
                const tipX = x2 - dir * 5;

                return (
                  <div key={child.studentId} className={styles.trajectoryRow}>
                    <div style={{ minWidth: 0 }}>
                      <p
                        style={{
                          margin: 0,
                          fontWeight: 600,
                          color: "#102e50",
                          whiteSpace: "nowrap",
                          overflow: "hidden",
                          textOverflow: "ellipsis",
                          fontVariantNumeric: "tabular-nums",
                        }}
                        title={displayIdentity}
                      >
                        {displayIdentity}
                      </p>
                      {!isAnonymous && child.nisn && (
                        <p
                          style={{
                            margin: 0,
                            fontSize: 11,
                            color: "#64748b",
                            fontVariantNumeric: "tabular-nums",
                          }}
                        >
                          NISN {child.nisn}
                        </p>
                      )}
                    </div>

                    <div
                      style={{
                        minWidth: 0,
                        whiteSpace: "nowrap",
                        overflow: "hidden",
                        textOverflow: "ellipsis",
                      }}
                    >
                      {scope === "community" ? (
                        <>
                          <span style={{ fontWeight: 600, color: "#1e293b" }}>
                            {child.schoolName}
                          </span>{" "}
                          <span style={{ color: "#64748b" }}>
                            &middot; {child.cityLabel.replace(/^Kab\.\s+/, "")}
                          </span>
                        </>
                      ) : (
                        <span style={{ fontWeight: 600, color: "#1e293b" }}>
                          {child.rombelLabel}
                        </span>
                      )}
                    </div>

                    <div
                      style={{
                        minWidth: 0,
                        whiteSpace: "nowrap",
                        overflow: "hidden",
                        textOverflow: "ellipsis",
                        color: "#475569",
                      }}
                    >
                      {scope === "community"
                        ? `${child.classGroupLabel} · ${gShort} · ${child.sesShortLabel}`
                        : `${gShort} · ${child.sesShortLabel}`}
                    </div>

                    <div>
                      <svg
                        viewBox={`0 0 ${svgWidth} 22`}
                        style={{ width: "100%", height: 20, display: "block" }}
                        role="img"
                        aria-label={
                          mode === "longitudinal"
                            ? `${displayIdentity}: ${cleanP1} Level ${t1Val} ke ${cleanP2} Level ${t2Val}`
                            : `${displayIdentity}: ${cleanP1} Level ${t1Val}`
                        }
                      >
                        <line
                          x1={stopXByLevel.get(levels[0]?.levelNumber ?? 0) ?? 20}
                          y1={11}
                          x2={
                            stopXByLevel.get(
                              levels[levels.length - 1]?.levelNumber ?? 0
                            ) ?? svgWidth - 20
                          }
                          y2={11}
                          stroke="#e2e8f0"
                          strokeWidth="1.5"
                        />

                        {thresholdX !== null && (
                          <line
                            x1={thresholdX}
                            y1={2}
                            x2={thresholdX}
                            y2={20}
                            stroke="#f2af3e"
                            strokeWidth="1.25"
                            strokeDasharray="2,2"
                          />
                        )}

                        {levels.map((lv) => (
                          <circle
                            key={lv.levelNumber}
                            cx={stopXByLevel.get(lv.levelNumber) ?? 20}
                            cy={11}
                            r={2}
                            fill="#cbd5e1"
                          />
                        ))}

                        {mode === "longitudinal" && diff !== 0 ? (
                          <>
                            <line
                              x1={x1 + dir * 5}
                              y1={11}
                              x2={x2 - dir * 7}
                              y2={11}
                              stroke={col2}
                              strokeWidth="2.25"
                            />
                            <polygon
                              points={`${tipX},11 ${tipX - dir * 6},7.5 ${tipX - dir * 6},14.5`}
                              fill={col2}
                            />
                            <circle
                              cx={x1}
                              cy={11}
                              r={4.2}
                              fill="#ffffff"
                              stroke={col1}
                              strokeWidth="2"
                            />
                            <circle cx={x2} cy={11} r={5} fill={col2} />
                          </>
                        ) : (
                          <>
                            <circle
                              cx={x2}
                              cy={11}
                              r={6.5}
                              fill="none"
                              stroke={col2}
                              strokeWidth="1.5"
                            />
                            <circle cx={x2} cy={11} r={3.5} fill={col2} />
                          </>
                        )}
                      </svg>
                    </div>

                    <div style={{ textAlign: "right" }}>
                      <span
                        className={styles.statusBadge}
                        style={{ backgroundColor: badgeBg, color: badgeColor }}
                      >
                        {badgeText}
                      </span>
                    </div>
                  </div>
                );
              })
            )}
          </div>
        </div>
      </div>

      {filteredRecords.length > visibleSlice.length && (
        <div className={styles.loadMoreBar}>
          <span style={{ fontVariantNumeric: "tabular-nums" }}>
            Menampilkan {visibleSlice.length.toLocaleString("id-ID")} dari{" "}
            {filteredRecords.length.toLocaleString("id-ID")} siswa
          </span>
          <button
            type="button"
            onClick={() => setVisibleLimit((prev) => prev + PAGE_STEP)}
            className={styles.btnSecondary}
          >
            Tampilkan{" "}
            {Math.min(PAGE_STEP, filteredRecords.length - visibleSlice.length)}{" "}
            anak berikutnya
          </button>
        </div>
      )}
    </section>
  );
}
