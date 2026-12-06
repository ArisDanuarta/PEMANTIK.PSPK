import type {
  CapaianScope,
  ClassGroupKey,
  GenderBucketKey,
  SesBucketKey,
} from "./types";

export const UNKNOWN_CITY_KEY = "__unknown_city__";
export const UNKNOWN_CITY_LABEL = "Wilayah Belum Diisi";

export const SES_ORDER: readonly SesBucketKey[] = [
  "atas",
  "menengah_atas",
  "menengah",
  "menengah_bawah",
  "bawah",
  "belum_ditentukan",
];

export const SES_LABELS: Record<SesBucketKey, string> = {
  atas: "Atas",
  menengah_atas: "Menengah Atas",
  menengah: "Menengah",
  menengah_bawah: "Menengah Bawah",
  bawah: "Bawah",
  belum_ditentukan: "Belum Ditentukan",
};

export const SES_SHORT_LABELS: Record<SesBucketKey, string> = {
  atas: "Atas",
  menengah_atas: "MA",
  menengah: "M",
  menengah_bawah: "MB",
  bawah: "Bwh",
  belum_ditentukan: "N/A",
};

export const GENDER_ORDER: readonly GenderBucketKey[] = [
  "P",
  "L",
  "belum_ditentukan",
];

export const GENDER_LABELS: Record<GenderBucketKey, string> = {
  P: "Perempuan",
  L: "Laki-laki",
  belum_ditentukan: "Belum Ditentukan",
};

export const CLASS_GROUP_ORDER: readonly ClassGroupKey[] = [
  "kelas_1_2",
  "kelas_3_4",
  "kelas_5_6",
  "kelas_7_9",
  "lainnya",
];

export const CLASS_GROUP_LABELS: Record<ClassGroupKey, string> = {
  kelas_1_2: "Kelas 1-2",
  kelas_3_4: "Kelas 3-4",
  kelas_5_6: "Kelas 5-6",
  kelas_7_9: "Kelas 7-9",
  lainnya: "Lainnya",
};

const REGION_ACRONYMS = new Set(["PALI", "DKI", "DIY", "NTT", "NTB", "OKU", "OKI"]);

function titleCaseRegion(text: string): string {
  return text
    .split(/\s+/)
    .filter(Boolean)
    .map((word) => {
      const upper = word.toUpperCase();
      if (REGION_ACRONYMS.has(upper)) return upper;
      return upper.charAt(0) + upper.slice(1).toLowerCase();
    })
    .join(" ");
}

/**
 * Menormalisasi variasi nama kabupaten/kota bebas (mis. "KAB. PALI", "Kabupaten PALI", "PALI")
 * agar masuk ke satu bucket filter yang sama.
 */
export function normalizeCityName(raw: string | null | undefined): {
  key: string;
  label: string;
} {
  const trimmed = (raw ?? "").trim().replace(/\s+/g, " ");
  if (!trimmed || trimmed === "-") {
    return { key: UNKNOWN_CITY_KEY, label: UNKNOWN_CITY_LABEL };
  }

  const isKota = /^KOTA(\s+ADMINISTRASI)?\b/i.test(trimmed);
  const isKab = /^(KABUPATEN|KAB\.?)\b/i.test(trimmed);

  const stripped = trimmed
    .replace(/^(KABUPATEN|KAB\.?|KOTA(\s+ADMINISTRASI)?)\s*/i, "")
    .trim();

  if (!stripped) {
    return { key: UNKNOWN_CITY_KEY, label: UNKNOWN_CITY_LABEL };
  }

  const normalizedCore = titleCaseRegion(stripped);
  const key = stripped.toLowerCase().replace(/[^a-z0-9]+/g, "_").replace(/^_|_$/g, "");
  const label = isKota
    ? `Kota ${normalizedCore}`
    : isKab
      ? `Kab. ${normalizedCore}`
      : normalizedCore;

  return {
    key: key || UNKNOWN_CITY_KEY,
    label,
  };
}

export function normalizeSesClass(raw: string | null | undefined): SesBucketKey {
  const clean = (raw ?? "")
    .trim()
    .toLowerCase()
    .replace(/[\s-]+/g, "_");

  if (clean === "atas") return "atas";
  if (clean === "menengah_atas") return "menengah_atas";
  if (clean === "menengah") return "menengah";
  if (clean === "menengah_bawah") return "menengah_bawah";
  if (clean === "bawah") return "bawah";
  return "belum_ditentukan";
}

export function normalizeGender(raw: string | null | undefined): GenderBucketKey {
  const clean = (raw ?? "").trim().toLowerCase();
  if (clean === "p" || clean === "perempuan" || clean === "female") return "P";
  if (clean === "l" || clean === "laki-laki" || clean === "laki laki" || clean === "male") {
    return "L";
  }
  return "belum_ditentukan";
}

export function getClassGroup(grade: number | null | undefined): {
  key: ClassGroupKey;
  label: string;
} {
  if (grade == null || !Number.isFinite(grade)) {
    return { key: "lainnya", label: CLASS_GROUP_LABELS.lainnya };
  }
  if (grade >= 1 && grade <= 2) {
    return { key: "kelas_1_2", label: CLASS_GROUP_LABELS.kelas_1_2 };
  }
  if (grade >= 3 && grade <= 4) {
    return { key: "kelas_3_4", label: CLASS_GROUP_LABELS.kelas_3_4 };
  }
  if (grade >= 5 && grade <= 6) {
    return { key: "kelas_5_6", label: CLASS_GROUP_LABELS.kelas_5_6 };
  }
  if (grade >= 7 && grade <= 9) {
    return { key: "kelas_7_9", label: CLASS_GROUP_LABELS.kelas_7_9 };
  }
  return { key: "lainnya", label: CLASS_GROUP_LABELS.lainnya };
}

export function formatRombelLabel(
  grade: number | null | undefined,
  className: string | null | undefined
): string {
  const cleanName = (className ?? "").trim();
  const hasGrade = grade != null && Number.isFinite(grade);

  if (cleanName && hasGrade) {
    if (/kelas/i.test(cleanName)) return cleanName;
    return `Kelas ${grade} - ${cleanName}`;
  }
  if (cleanName) return cleanName;
  if (hasGrade) return `Kelas ${grade}`;
  return "Belum Ada Kelas";
}

function extractFirstNumber(text: string): number | null {
  const match = text.match(/\d+/);
  return match ? Number.parseInt(match[0], 10) : null;
}

export function formatPhaseLabel(raw: string | null | undefined): string {
  const clean = (raw ?? "").trim();
  if (!clean) return "Tahap 1";
  // Ubah format snake_case / huruf kecil seperti "fase_1" atau "tahap_2" menjadi "Fase 1" / "Tahap 2"
  if (/^[a-z]+[_-]\d+$/i.test(clean)) {
    const [word, num] = clean.split(/[_-]/);
    return `${word.charAt(0).toUpperCase()}${word.slice(1).toLowerCase()} ${num}`;
  }
  return clean;
}

/**
 * Mengurutkan nama fase secara natural: angka fase naik, lalu tanggal selesai paling awal, lalu alfabetis.
 */
export function sortPhasesNaturally(
  phases: { phase: string; firstCompletedAt: string | null }[]
): string[] {
  return [...phases]
    .sort((a, b) => {
      const numA = extractFirstNumber(a.phase);
      const numB = extractFirstNumber(b.phase);
      if (numA !== null && numB !== null && numA !== numB) {
        return numA - numB;
      }
      if (a.firstCompletedAt && b.firstCompletedAt && a.firstCompletedAt !== b.firstCompletedAt) {
        return a.firstCompletedAt.localeCompare(b.firstCompletedAt);
      }
      return a.phase.localeCompare(b.phase, "id");
    })
    .map((item) => item.phase);
}

/**
 * Membuat kode anonim deterministik tanpa membocorkan nama asli atau NISN.
 */
export function buildAnonCode(
  zeroBasedIndex: number,
  cityLabel: string,
  scope: CapaianScope
): string {
  const seq = String(zeroBasedIndex + 1).padStart(3, "0");
  if (scope === "school") {
    return `ANAK-${seq}`;
  }

  const cleaned = cityLabel
    .replace(/^(Kab\.|Kota)\s+/i, "")
    .replace(/[^A-Za-z\s]/g, " ")
    .trim();

  if (!cleaned || cityLabel === UNKNOWN_CITY_LABEL) {
    return `ANAK-${seq}`;
  }

  const words = cleaned.split(/\s+/).filter(Boolean);
  let prefix = "ANAK";
  if (words.length === 1) {
    prefix = words[0].slice(0, 4).toUpperCase();
  } else {
    prefix = words
      .map((w) => w.charAt(0))
      .join("")
      .slice(0, 4)
      .toUpperCase();
  }

  return `${prefix || "ANAK"}-${seq}`;
}
