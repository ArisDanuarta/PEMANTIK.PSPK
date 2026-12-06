"use client";

import React from "react";
import type {
  CapaianLevelScaleItem,
  ReflectiveNotes,
  SubjectAreaKey,
} from "@/lib/capaian/types";

interface ReflectiveNotesAndLegendProps {
  subjectArea: SubjectAreaKey;
  levels: CapaianLevelScaleItem[];
  notes: ReflectiveNotes;
  onJumpToPriority: () => void;
}

export default function ReflectiveNotesAndLegend({
  subjectArea,
  levels,
  notes,
  onJumpToPriority,
}: ReflectiveNotesAndLegendProps) {
  const minLevel = levels[0]?.levelNumber ?? 0;
  const maxLevel = levels[levels.length - 1]?.levelNumber ?? 0;
  const subjectLabel = subjectArea === "literasi" ? "Literasi" : "Numerasi";

  const gridColsClass =
    levels.length <= 5
      ? "grid-cols-1 sm:grid-cols-2 lg:grid-cols-5"
      : "grid-cols-1 sm:grid-cols-2 lg:grid-cols-3";

  return (
    <div className="space-y-4">
      {/* 3 Kartu Catatan Reflektif */}
      <section
        aria-label="Catatan reflektif capaian dan perkembangan"
        className="grid grid-cols-1 md:grid-cols-3 gap-3.5"
      >
        <div className="rounded-xl border border-slate-200 bg-white p-4 space-y-1.5 min-w-0 shadow-xs">
          <p className="text-xs font-semibold uppercase tracking-wider text-[#0874aa]">
            Perkembangan Utama
          </p>
          <p className="text-xs sm:text-sm leading-relaxed text-slate-700">
            {notes.gainText}
          </p>
        </div>

        <div className="rounded-xl border border-slate-200 bg-white p-4 space-y-2 min-w-0 shadow-xs">
          <p className="text-xs font-semibold uppercase tracking-wider text-[#a8281c]">
            Fokus Pendampingan
          </p>
          <p className="text-xs sm:text-sm leading-relaxed text-slate-700">
            {notes.focusText}
          </p>
          {notes.hasPriority && (
            <button
              type="button"
              onClick={onJumpToPriority}
              className="inline-flex items-center gap-1 text-xs font-semibold text-[#102e50] underline underline-offset-2 hover:text-[#0874aa] cursor-pointer focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#102e50] rounded"
            >
              Lihat daftarnya di Grafik 4 &rarr;
            </button>
          )}
        </div>

        <div className="rounded-xl border border-slate-200 bg-white p-4 space-y-1.5 min-w-0 shadow-xs">
          <p className="text-xs font-semibold uppercase tracking-wider text-[#102e50]">
            Pola Pemerataan (SES &amp; Gender)
          </p>
          <p className="text-xs sm:text-sm leading-relaxed text-slate-700">
            {notes.equityText}
          </p>
        </div>
      </section>

      {/* Keterangan Level Dinamis & Catatan Metodologi */}
      {levels.length > 0 && (
        <section
          aria-label={`Keterangan level ${subjectLabel} PEMANTIK`}
          className="rounded-xl border border-slate-200 bg-white p-4 sm:p-5 space-y-3 shadow-xs"
        >
          <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-1 border-b border-slate-100 pb-2">
            <h2
              className="text-xs font-semibold uppercase tracking-wider text-slate-600"
              style={{ fontFamily: "var(--font-heading)" }}
            >
              Keterangan Level {minLevel}–{maxLevel} {subjectLabel} PEMANTIK
            </h2>
            <span className="text-xs text-slate-500">
              {levels.length} jenjang aktif sesuai konfigurasi kategori ujian
            </span>
          </div>

          <div className={`grid ${gridColsClass} gap-3 text-xs leading-relaxed`}>
            {levels.map((lv) => (
              <div
                key={lv.levelNumber}
                className="border-l-4 pl-3 space-y-0.5"
                style={{
                  borderLeftColor:
                    lv.levelNumber === minLevel ? "#9ec2dc" : lv.color,
                }}
              >
                <p className="font-bold text-[#102e50]">
                  {lv.label}
                  {lv.subtitle ? ` · ${lv.subtitle}` : ""}
                </p>
                <p className="text-slate-600">{lv.description}</p>
              </div>
            ))}
          </div>

          <p className="pt-2.5 border-t border-slate-100 text-xs text-slate-600 leading-relaxed">
            <strong className="text-[#102e50]">Catatan Metodologi PEMANTIK:</strong>{" "}
            Karena asesmen adaptif menuntut ketuntasan tiap jenjang untuk naik ke level berikutnya, capaian disajikan memakai{" "}
            <strong>label level ({minLevel}–{maxLevel})</strong> tanpa pengelompokan lulus atau gagal, mengambil{" "}
            <strong>capaian terbaik</strong> per anak pada tiap fase, serta mengurutkan daftar sekolah secara{" "}
            <strong>alfabetis</strong> untuk refleksi pendampingan dan bukan pemeringkatan sekolah. Kelompok dengan jumlah peserta kecil (<em>n</em> &lt; 10) ditandai agar dibaca dengan hati-hati.
          </p>
        </section>
      )}
    </div>
  );
}
