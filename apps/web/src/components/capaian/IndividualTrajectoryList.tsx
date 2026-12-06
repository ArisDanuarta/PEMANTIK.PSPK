"use client";

import React, { useEffect, useMemo, useState } from "react";
import type {
  CapaianLevelScaleItem,
  CapaianMode,
  CapaianScope,
  CapaianStats,
  PairedStudentRecord,
  TrajectoryFilterKey,
} from "@/lib/capaian/types";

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

  // Debounce pencarian 300ms sesuai aturan performa INP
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

  // Basis siswa untuk daftar lintasan: matched pada 2-fase, semua t1 pada 1-fase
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
        { id: "all", label: `Semua (${stats.totalScoped})` },
        { id: "up", label: `Naik Level (${stats.up})` },
        { id: "stay_min", label: `Tetap di L${minLevel} (${stats.stayMin})` },
        { id: "stay_other", label: `Tetap Lainnya (${stats.stayOther})` },
        { id: "down", label: `Turun (${stats.down})` },
      ];
    }
    return [
      { id: "all", label: `Semua (${stats.totalScoped})` },
      {
        id: "prioritas",
        label: `Prioritas L${minLevel} (${stats.t1Counts[minLevel] ?? 0})`,
      },
      ...levels.slice(1).map((lv) => ({
        id: `level:${lv.levelNumber}` as TrajectoryFilterKey,
        label: `${lv.shortLabel} (${stats.t1Counts[lv.levelNumber] ?? 0})`,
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
          // Saat Mode Anonim aktif, jangan mencocokkan nama asli atau NISN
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

  // Geometri titik level dinamis pada SVG lintasan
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
      className="rounded-xl border border-slate-200 bg-white p-4 sm:p-5 space-y-3 shadow-xs"
    >
      {/* Header & Filter Tab */}
      <div className="flex flex-col xl:flex-row xl:items-end justify-between gap-3 border-b border-slate-100 pb-3">
        <div className="space-y-1 min-w-0">
          <p className="text-xs font-semibold uppercase tracking-wider text-slate-500">
            Grafik 4 &middot; Peta Panah Capaian Individu
          </p>
          <h2
            className="text-sm sm:text-base font-bold text-[#102e50] leading-snug"
            style={{ fontFamily: "var(--font-heading)" }}
          >
            {mode === "longitudinal"
              ? `Jejak capaian ${baseRecords.length.toLocaleString("id-ID")} siswa dari ${phase1Label ?? "Tahap 1"} ke ${phase2Label ?? "Tahap 2"}`
              : `Capaian ${baseRecords.length.toLocaleString("id-ID")} siswa pada ${phase1Label ?? "Tahap 1"} (Mode Baseline)`}
          </h2>
          <p className="text-xs text-slate-600">
            {mode === "longitudinal" ? (
              <>
                Lingkaran kosong (&#9675;) menandai level Tahap 1, titik penuh (&#9679;) menandai level Tahap 2.{" "}
              </>
            ) : (
              <>Titik penuh (&#9679;) menandai level capaian terbaik siswa pada Tahap 1. </>
            )}
            {isAnonymous
              ? "Mode Anonim aktif: nama dan NISN disamarkan."
              : "Menampilkan nama asli siswa (gunakan tombol Mode Anonim di atas untuk paparan publik)."}
          </p>
        </div>

        <div className="flex flex-col sm:flex-row sm:items-center gap-2.5">
          <div className="relative">
            <label htmlFor="capaian-search-student" className="sr-only">
              {isAnonymous ? "Cari kode siswa atau sekolah" : "Cari nama siswa, NISN, atau sekolah"}
            </label>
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
              className="w-full sm:w-56 rounded-lg border border-slate-300 bg-white px-3 py-1.5 text-xs text-slate-900 placeholder:text-slate-400 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#102e50]"
            />
          </div>

          <div
            role="group"
            aria-label="Filter status perkembangan individu"
            className="flex flex-wrap items-center gap-1"
          >
            {filterTabs.map((tab) => {
              const active = activeFilter === tab.id;
              return (
                <button
                  key={tab.id}
                  type="button"
                  aria-pressed={active}
                  onClick={() => handleSelectFilter(tab.id)}
                  className={`px-2.5 py-1 text-xs rounded-t-md border-b-2 whitespace-nowrap cursor-pointer transition-colors motion-reduce:transition-none focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#102e50] ${
                    active
                      ? "border-[#102e50] bg-[#102e50]/8 text-[#102e50] font-semibold"
                      : "border-transparent text-slate-600 hover:text-slate-900 hover:bg-slate-50"
                  }`}
                >
                  {tab.label}
                </button>
              );
            })}
          </div>
        </div>
      </div>

      {/* Banner Prioritas Pendampingan */}
      {activeFilter === "prioritas" && (
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-2 rounded-lg border border-amber-200 bg-amber-50/70 px-3 py-2 text-xs">
          <span className="text-[#102e50]">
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
            className="text-xs font-semibold underline cursor-pointer text-[#102e50] self-start sm:self-auto whitespace-nowrap"
          >
            Tampilkan semua
          </button>
        </div>
      )}

      {/* Tabel Daftar Lintasan */}
      <div className="w-full overflow-x-auto">
        <div className="min-w-[680px]">
          <div className="grid grid-cols-12 items-center gap-2 px-2.5 pb-2 text-xs font-semibold text-slate-600 border-b border-slate-200">
            <div className="col-span-2">
              {isAnonymous ? "Kode Siswa" : "Nama Siswa"}
            </div>
            <div className="col-span-3">
              {scope === "community" ? "Sekolah & Wilayah" : "Kelas / Rombel"}
            </div>
            <div className="col-span-2">
              {scope === "community" ? "Kelas · Gender · SES" : "Gender · SES"}
            </div>
            <div
              className="col-span-4 grid text-center"
              style={{
                gridTemplateColumns: `repeat(${Math.max(levels.length, 1)}, minmax(0, 1fr))`,
              }}
            >
              {levels.map((lv) => (
                <span key={lv.levelNumber}>{lv.shortLabel}</span>
              ))}
            </div>
            <div className="col-span-1 text-right">Status</div>
          </div>

          <div
            className="max-h-[360px] overflow-y-auto divide-y divide-slate-100 pr-1"
            tabIndex={0}
            aria-label="Daftar lintasan capaian individu siswa"
          >
            {visibleSlice.length === 0 ? (
              <p className="py-8 text-center text-xs text-slate-500">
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
                let badgeClass = "bg-slate-100 text-slate-700";
                if (mode === "longitudinal") {
                  if (diff > 0) {
                    badgeText = `+${diff}`;
                    badgeClass = "bg-[#0874aa]/15 text-[#0874aa]";
                  } else if (diff < 0) {
                    badgeText = `${diff}`;
                    badgeClass = "bg-red-50 text-[#a8281c]";
                  } else if (t1Val === minLevel) {
                    badgeText = `Tetap L${minLevel}`;
                    badgeClass = "bg-orange-50 text-[#df632f]";
                  } else {
                    badgeText = "Tetap";
                    badgeClass = "bg-slate-100 text-slate-600";
                  }
                } else if (t1Val === minLevel) {
                  badgeClass = "bg-orange-50 text-[#df632f]";
                } else {
                  badgeClass = "bg-[#0874aa]/12 text-[#102e50]";
                }

                const dir = diff > 0 ? 1 : -1;
                const tipX = x2 - dir * 5;

                return (
                  <div
                    key={child.studentId}
                    className="grid grid-cols-12 items-center gap-2 px-2.5 py-2 text-xs hover:bg-slate-50/90 transition-colors motion-reduce:transition-none"
                  >
                    <div className="col-span-2 min-w-0">
                      <p
                        className="font-semibold text-[#102e50] truncate tabular-nums"
                        title={displayIdentity}
                      >
                        {displayIdentity}
                      </p>
                      {!isAnonymous && child.nisn && (
                        <p className="text-[11px] text-slate-500 tabular-nums truncate">
                          NISN {child.nisn}
                        </p>
                      )}
                    </div>

                    <div className="col-span-3 min-w-0 truncate">
                      {scope === "community" ? (
                        <>
                          <span className="font-medium text-slate-800">
                            {child.schoolName}
                          </span>{" "}
                          <span className="text-slate-500">
                            &middot; {child.cityLabel.replace(/^Kab\.\s+/, "")}
                          </span>
                        </>
                      ) : (
                        <span className="font-medium text-slate-800">
                          {child.rombelLabel}
                        </span>
                      )}
                    </div>

                    <div className="col-span-2 min-w-0 truncate text-slate-600">
                      {scope === "community"
                        ? `${child.classGroupLabel} · ${gShort} · ${child.sesShortLabel}`
                        : `${gShort} · ${child.sesShortLabel}`}
                    </div>

                    <div className="col-span-4">
                      <svg
                        viewBox={`0 0 ${svgWidth} 22`}
                        className="w-full h-5 block"
                        role="img"
                        aria-label={
                          mode === "longitudinal"
                            ? `${displayIdentity}: Tahap 1 Level ${t1Val} ke Tahap 2 Level ${t2Val}`
                            : `${displayIdentity}: Tahap 1 Level ${t1Val}`
                        }
                      >
                        {/* Garis dasar */}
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

                        {/* Garis acuan putus-putus */}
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

                        {/* Titik level */}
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

                    <div className="col-span-1 text-right tabular-nums">
                      <span
                        className={`inline-block px-2 py-0.5 rounded-full text-[11px] font-semibold whitespace-nowrap ${badgeClass}`}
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

      {/* Paginasi Muat Lebih Banyak */}
      {filteredRecords.length > visibleSlice.length && (
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-2 pt-2 border-t border-slate-100 text-xs">
          <span className="text-slate-600 tabular-nums">
            Menampilkan {visibleSlice.length.toLocaleString("id-ID")} dari{" "}
            {filteredRecords.length.toLocaleString("id-ID")} siswa
          </span>
          <button
            type="button"
            onClick={() => setVisibleLimit((prev) => prev + PAGE_STEP)}
            className="px-3 py-1.5 rounded-lg border border-slate-300 bg-slate-50 font-semibold text-[#102e50] hover:bg-slate-100 cursor-pointer whitespace-nowrap active:scale-[0.98] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#102e50]"
          >
            Tampilkan {Math.min(PAGE_STEP, filteredRecords.length - visibleSlice.length)} anak berikutnya
          </button>
        </div>
      )}
    </section>
  );
}
