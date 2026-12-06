"use client";

import React from "react";
import type {
  CapaianLevelScaleItem,
  ReflectiveNotes,
  SubjectAreaKey,
} from "@/lib/capaian/types";
import styles from "./capaian.module.css";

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

  return (
    <div style={{ display: "flex", flexDirection: "column", gap: 18 }}>
      <section
        aria-label="Catatan reflektif capaian dan perkembangan"
        className={styles.notesGrid}
      >
        <div className={styles.noteCard} style={{ borderLeftColor: "#0874aa" }}>
          <p className={styles.noteHeading} style={{ color: "#0874aa" }}>
            Perkembangan Utama
          </p>
          <p className={styles.noteText}>{notes.gainText}</p>
        </div>

        <div className={styles.noteCard} style={{ borderLeftColor: "#a8281c" }}>
          <p className={styles.noteHeading} style={{ color: "#a8281c" }}>
            Fokus Pendampingan
          </p>
          <p className={styles.noteText}>{notes.focusText}</p>
          {notes.hasPriority && (
            <button
              type="button"
              onClick={onJumpToPriority}
              className={styles.noteLinkBtn}
            >
              Lihat daftarnya di Grafik 4 &rarr;
            </button>
          )}
        </div>

        <div className={styles.noteCard} style={{ borderLeftColor: "#102e50" }}>
          <p className={styles.noteHeading} style={{ color: "#102e50" }}>
            Pola Pemerataan (SES &amp; Gender)
          </p>
          <p className={styles.noteText}>{notes.equityText}</p>
        </div>
      </section>

      {levels.length > 0 && (
        <section
          aria-label={`Keterangan level ${subjectLabel} PEMANTIK`}
          className={styles.card}
        >
          <div className={`${styles.cardHeader} ${styles.cardHeaderRow}`}>
            <h2 className={styles.cardEyebrow} style={{ color: "#102e50" }}>
              Keterangan Level {minLevel}–{maxLevel} {subjectLabel} PEMANTIK
            </h2>
            <span className={styles.legendNote}>
              {levels.length} jenjang aktif sesuai konfigurasi kategori ujian
            </span>
          </div>

          <div
            className={
              levels.length <= 5
                ? styles.levelDescGrid5
                : styles.levelDescGridMany
            }
          >
            {levels.map((lv) => (
              <div
                key={lv.levelNumber}
                className={styles.levelDescItem}
                style={{
                  borderLeftColor:
                    lv.levelNumber === minLevel ? "#9ec2dc" : lv.color,
                }}
              >
                <p
                  style={{
                    margin: 0,
                    fontWeight: 700,
                    fontSize: 13,
                    color: "#102e50",
                  }}
                >
                  {lv.label}
                  {lv.subtitle ? ` · ${lv.subtitle}` : ""}
                </p>
                <p
                  style={{
                    margin: 0,
                    fontSize: 12,
                    lineHeight: 1.55,
                    color: "#475569",
                  }}
                >
                  {lv.description}
                </p>
              </div>
            ))}
          </div>

          <p className={styles.methodologyNote}>
            <strong style={{ color: "#102e50" }}>Catatan Metodologi PEMANTIK:</strong>{" "}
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
