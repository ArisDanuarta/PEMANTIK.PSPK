import type {
  CapaianLevelDef,
  CapaianLevelScaleItem,
  SubjectAreaKey,
  ThresholdOption,
} from "./types";

/**
 * 5 warna jangkar sekuensial biru PSPK (dari tint paling terang hingga Navy #102e50).
 * Selaras dengan Brand_Guidelines_PSPK.md §2.1-2.3.
 */
const PSPK_BLUE_ANCHORS: readonly [number, number, number][] = [
  [0xdb, 0xe6, 0xf0], // #dbe6f0
  [0x9e, 0xc2, 0xdc], // #9ec2dc
  [0x4d, 0x94, 0xbe], // #4d94be
  [0x08, 0x74, 0xaa], // #0874aa
  [0x10, 0x2e, 0x50], // #102e50
];

const NAVY_RGB: readonly [number, number, number] = [0x10, 0x2e, 0x50];
const WHITE_RGB: readonly [number, number, number] = [0xff, 0xff, 0xff];

const NUMERASI_QMATRIX_FALLBACK: Record<
  number,
  { subtitle: string; description: string }
> = {
  0: {
    subtitle: "Awal",
    description:
      "Pemahaman paling dasar pada bilangan cacah awal, pengenalan bangun datar, dan membaca nilai langsung.",
  },
  1: {
    subtitle: "Dasar Lanjut",
    description:
      "Operasi hitung sederhana, melengkapi pola gambar atau bilangan dasar, dan membandingkan ukuran langsung.",
  },
  2: {
    subtitle: "Penerapan",
    description:
      "Menerapkan prosedur hitung pada soal kontekstual, membaca skala atau tabel sederhana, dan pengukuran satuan.",
  },
  3: {
    subtitle: "Menengah",
    description:
      "Penerapan dan penalaran pada pecahan atau desimal, proporsi, keliling atau volume, serta menafsirkan diagram.",
  },
  4: {
    subtitle: "Penalaran",
    description:
      "Analisis multi-langkah, penalaran spasial atau kesebangunan, serta penarikan kesimpulan data dan peluang.",
  },
};

function toHex(rgb: readonly [number, number, number]): string {
  return (
    "#" +
    rgb
      .map((c) => Math.max(0, Math.min(255, Math.round(c))).toString(16).padStart(2, "0"))
      .join("")
  );
}

function relativeLuminance([r, g, b]: readonly [number, number, number]): number {
  const linear = [r, g, b].map((channel) => {
    const s = channel / 255;
    return s <= 0.03928 ? s / 12.92 : Math.pow((s + 0.055) / 1.055, 2.4);
  });
  return 0.2126 * linear[0] + 0.7152 * linear[1] + 0.0722 * linear[2];
}

function contrastRatio(
  rgb1: readonly [number, number, number],
  rgb2: readonly [number, number, number]
): number {
  const l1 = relativeLuminance(rgb1);
  const l2 = relativeLuminance(rgb2);
  const lighter = Math.max(l1, l2);
  const darker = Math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

function interpolateAnchorRgb(t: number): [number, number, number] {
  const clamped = Math.max(0, Math.min(1, t));
  const lastIdx = PSPK_BLUE_ANCHORS.length - 1;
  const scaled = clamped * lastIdx;
  const lowIdx = Math.floor(scaled);
  const highIdx = Math.min(lastIdx, Math.ceil(scaled));
  const frac = scaled - lowIdx;

  const c1 = PSPK_BLUE_ANCHORS[lowIdx];
  const c2 = PSPK_BLUE_ANCHORS[highIdx];
  return [
    Math.round(c1[0] + (c2[0] - c1[0]) * frac),
    Math.round(c1[1] + (c2[1] - c1[1]) * frac),
    Math.round(c1[2] + (c2[2] - c1[2]) * frac),
  ];
}

/**
 * Membangun skala level dinamis sesuai jumlah level milik kategori ujian.
 * Untuk 5 level (mis. Numerasi 0-4) menghasilkan tepat 5 warna biru PSPK.
 * Untuk jumlah level lain (mis. Literasi 0-8) menginterpolasi proporsional di spektrum biru PSPK.
 */
export function buildLevelScale(
  levels: CapaianLevelDef[],
  subjectArea?: SubjectAreaKey
): CapaianLevelScaleItem[] {
  const sorted = [...levels]
    .filter((l) => Number.isFinite(l.levelNumber))
    .sort((a, b) => a.levelNumber - b.levelNumber);

  // Deduplikasi levelNumber jika ada data ganda
  const uniqueLevels: CapaianLevelDef[] = [];
  const seen = new Set<number>();
  for (const lvl of sorted) {
    if (!seen.has(lvl.levelNumber)) {
      seen.add(lvl.levelNumber);
      uniqueLevels.push(lvl);
    }
  }

  const count = uniqueLevels.length;
  if (count === 0) return [];

  return uniqueLevels.map((lvl, index) => {
    const rgb: readonly [number, number, number] =
      count === 1
        ? PSPK_BLUE_ANCHORS[3] // #0874aa
        : count === PSPK_BLUE_ANCHORS.length
          ? PSPK_BLUE_ANCHORS[index]
          : interpolateAnchorRgb(index / (count - 1));

    const whiteContrast = contrastRatio(rgb, WHITE_RGB);
    const navyContrast = contrastRatio(rgb, NAVY_RGB);
    // Pilih teks dengan kontras lebih tinggi terhadap warna isi segmen
    const textOnFill: "#102e50" | "#FFFFFF" =
      whiteContrast >= navyContrast ? "#FFFFFF" : "#102e50";

    const fallback =
      subjectArea === "numerasi"
        ? NUMERASI_QMATRIX_FALLBACK[lvl.levelNumber]
        : undefined;

    const cleanObjective = lvl.learningObjective?.trim() || null;
    const description =
      cleanObjective ??
      fallback?.description ??
      `Capaian kompetensi ${subjectArea === "literasi" ? "literasi" : subjectArea === "numerasi" ? "numerasi" : "asesmen"} pada Level ${lvl.levelNumber}.`;

    return {
      levelNumber: lvl.levelNumber,
      shortLabel: `L${lvl.levelNumber}`,
      label: `Level ${lvl.levelNumber}`,
      subtitle: fallback?.subtitle ?? null,
      description,
      color: toHex(rgb),
      textOnFill,
    };
  });
}

/**
 * Menghasilkan daftar opsi Garis Acuan antar-level berurutan secara dinamis.
 * Contoh untuk Level 0-4 -> [{ value: 1, leftMax: 0, label: "L0 | L1" }, ...]
 * Mengembalikan array kosong jika kategori hanya memiliki <= 1 level.
 */
export function getAvailableThresholds(
  levels: CapaianLevelScaleItem[]
): ThresholdOption[] {
  if (levels.length <= 1) return [];
  const options: ThresholdOption[] = [];
  for (let i = 1; i < levels.length; i++) {
    const left = levels[i - 1];
    const right = levels[i];
    options.push({
      value: right.levelNumber,
      leftMax: left.levelNumber,
      label: `${left.shortLabel} | ${right.shortLabel}`,
    });
  }
  return options;
}

export function getDefaultThreshold(levels: CapaianLevelScaleItem[]): number {
  if (levels.length === 0) return 0;
  if (levels.length === 1) return levels[0].levelNumber;
  return levels[1].levelNumber;
}
