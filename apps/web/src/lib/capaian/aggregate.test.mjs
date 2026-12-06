import test from "node:test";
import assert from "node:assert/strict";
import { registerHooks } from "node:module";
import { existsSync } from "node:fs";
import { fileURLToPath, pathToFileURL } from "node:url";
import { dirname, resolve } from "node:path";

// Hook ringan bawaan Node 24 untuk menyelesaikan import relatif TypeScript tanpa ekstensi
registerHooks({
  resolve(specifier, context, nextResolve) {
    if (
      (specifier.startsWith("./") || specifier.startsWith("../")) &&
      !specifier.endsWith(".ts") &&
      !specifier.endsWith(".js") &&
      !specifier.endsWith(".mjs") &&
      context.parentURL
    ) {
      const parentDir = dirname(fileURLToPath(context.parentURL));
      const candidateTs = resolve(parentDir, `${specifier}.ts`);
      if (existsSync(candidateTs)) {
        return {
          url: pathToFileURL(candidateTs).href,
          shortCircuit: true,
        };
      }
    }
    return nextResolve(specifier, context);
  },
});

const { buildLevelScale, getAvailableThresholds, getDefaultThreshold } = await import("./palette.ts");
const {
  normalizeCityName,
  normalizeGender,
  normalizeSesClass,
  sortPhasesNaturally,
  UNKNOWN_CITY_KEY,
} = await import("./normalize.ts");
const {
  pairStudentPhases,
  filterPairedRecords,
  computeCapaianStats,
  buildDivergingRows,
  buildEquitySections,
  buildReflectiveNotes,
} = await import("./aggregate.ts");
const { DEFAULT_CAPAIAN_FILTERS } = await import("./types.ts");

test("buildLevelScale menghasilkan 5 warna PSPK eksak untuk Numerasi 0-4 dan 9 warna dinamis untuk Literasi 0-8", () => {
  const numLevels = [0, 1, 2, 3, 4].map((n) => ({
    id: `n-${n}`,
    levelNumber: n,
    passingThreshold: 70,
    learningObjective: null,
  }));
  const numScale = buildLevelScale(numLevels, "numerasi");
  assert.equal(numScale.length, 5);
  assert.deepEqual(
    numScale.map((l) => l.color),
    ["#dbe6f0", "#9ec2dc", "#4d94be", "#0874aa", "#102e50"]
  );
  assert.equal(numScale[0].subtitle, "Awal");
  assert.equal(getAvailableThresholds(numScale).length, 4);
  assert.equal(getDefaultThreshold(numScale), 1);

  const litLevels = [0, 1, 2, 3, 4, 5, 6, 7, 8].map((n) => ({
    id: `l-${n}`,
    levelNumber: n,
    passingThreshold: 70,
    learningObjective: `Tujuan Literasi ${n}`,
  }));
  const litScale = buildLevelScale(litLevels, "literasi");
  assert.equal(litScale.length, 9);
  assert.equal(litScale[0].color, "#dbe6f0");
  assert.equal(litScale[8].color, "#102e50");
  assert.equal(litScale[3].description, "Tujuan Literasi 3");
  assert.equal(getAvailableThresholds(litScale).length, 8);

  // Kategori dengan 1 level tidak boleh crash
  const singleScale = buildLevelScale(
    [{ id: "s-0", levelNumber: 0, passingThreshold: 60, learningObjective: null }],
    "numerasi"
  );
  assert.equal(singleScale.length, 1);
  assert.deepEqual(getAvailableThresholds(singleScale), []);
  assert.equal(getDefaultThreshold(singleScale), 0);
});

test("normalisasi kabupaten, SES, gender, dan urutan fase bekerja pada data tidak seragam", () => {
  const c1 = normalizeCityName("KAB. PALI");
  const c2 = normalizeCityName("Kabupaten PALI");
  assert.equal(c1.key, c2.key);
  assert.equal(c1.label, "Kab. PALI");

  const cNull = normalizeCityName(null);
  assert.equal(cNull.key, UNKNOWN_CITY_KEY);

  assert.equal(normalizeSesClass("atas"), "atas");
  assert.equal(normalizeSesClass("Menengah Bawah"), "menengah_bawah");
  assert.equal(normalizeSesClass(null), "belum_ditentukan");

  assert.equal(normalizeGender("P"), "P");
  assert.equal(normalizeGender("Laki-laki"), "L");
  assert.equal(normalizeGender(null), "belum_ditentukan");

  const sortedPhases = sortPhasesNaturally([
    { phase: "Fase 10", firstCompletedAt: "2026-09-01" },
    { phase: "Fase 2", firstCompletedAt: "2026-06-01" },
    { phase: "Fase 1", firstCompletedAt: "2026-01-01" },
  ]);
  assert.deepEqual(sortedPhases, ["Fase 1", "Fase 2", "Fase 10"]);
});

test("pairStudentPhases menduplikasi capaian terbaik per siswa, memisahkan kohort matched vs unmatched, dan kode anonim aman", () => {
  const rows = [
    // Siswa A: 2 sesi di Fase 1 (L0 dan L2 -> terbaik L2), 1 sesi di Fase 2 (L3)
    {
      studentId: "s-1",
      studentName: "Budi Santoso",
      studentUsername: "budi01",
      nisn: "1234567890",
      gender: "L",
      sesClass: "bawah",
      schoolId: "sch-1",
      schoolName: "SDN 01 PALI",
      schoolCity: "Kabupaten PALI",
      classId: "cls-1",
      className: "4A",
      grade: 4,
      phase: "Fase 1",
      bestLevelNumber: 0,
      completedAt: "2026-01-10T00:00:00Z",
    },
    {
      studentId: "s-1",
      studentName: "Budi Santoso",
      studentUsername: "budi01",
      nisn: "1234567890",
      gender: "L",
      sesClass: "bawah",
      schoolId: "sch-1",
      schoolName: "SDN 01 PALI",
      schoolCity: "KAB. PALI",
      classId: "cls-1",
      className: "4A",
      grade: 4,
      phase: "Fase 1",
      bestLevelNumber: 2,
      completedAt: "2026-01-11T00:00:00Z",
    },
    {
      studentId: "s-1",
      studentName: "Budi Santoso",
      studentUsername: "budi01",
      nisn: "1234567890",
      gender: "L",
      sesClass: "bawah",
      schoolId: "sch-1",
      schoolName: "SDN 01 PALI",
      schoolCity: "Kabupaten PALI",
      classId: "cls-1",
      className: "4A",
      grade: 4,
      phase: "Fase 2",
      bestLevelNumber: 3,
      completedAt: "2026-06-10T00:00:00Z",
    },
    // Siswa B: hanya ikut Fase 1 (unmatched) dengan SES null
    {
      studentId: "s-2",
      studentName: "Siti Aminah",
      studentUsername: "siti02",
      nisn: "9876543210",
      gender: "P",
      sesClass: null,
      schoolId: "sch-1",
      schoolName: "SDN 01 PALI",
      schoolCity: "KAB. PALI",
      classId: null,
      className: null,
      grade: null,
      phase: "Fase 1",
      bestLevelNumber: 0,
      completedAt: "2026-01-10T00:00:00Z",
    },
    // Siswa C: hanya ikut Fase 2 (unmatched)
    {
      studentId: "s-3",
      studentName: "Raka Pratama",
      studentUsername: "raka03",
      nisn: null,
      gender: "L",
      sesClass: "atas",
      schoolId: "sch-1",
      schoolName: "SDN 01 PALI",
      schoolCity: "KAB. PALI",
      classId: "cls-1",
      className: "4A",
      grade: 4,
      phase: "Fase 2",
      bestLevelNumber: 4,
      completedAt: "2026-06-11T00:00:00Z",
    },
  ];

  const paired = pairStudentPhases(rows, "Fase 1", "Fase 2", "community");
  assert.equal(paired.mode, "longitudinal");
  assert.equal(paired.matchedCount, 1);
  assert.equal(paired.onlyPhase1Count, 1);
  assert.equal(paired.onlyPhase2Count, 1);

  const budi = paired.records.find((r) => r.studentId === "s-1");
  assert.ok(budi);
  assert.equal(budi.t1, 2);
  assert.equal(budi.t2, 3);
  assert.equal(budi.diff, 1);
  assert.equal(budi.realName, "Budi Santoso");
  assert.ok(!budi.anonCode.includes("Budi") && !budi.anonCode.includes("123456"));
  assert.match(budi.anonCode, /^PALI-\d{3}$/);

  const levels = buildLevelScale(
    [0, 1, 2, 3, 4].map((n) => ({
      id: `n-${n}`,
      levelNumber: n,
      passingThreshold: 70,
      learningObjective: null,
    })),
    "numerasi"
  );
  const stats = computeCapaianStats(paired.records, levels, 1, "longitudinal");
  assert.equal(stats.totalScoped, 1);
  assert.equal(stats.up, 1);
  assert.equal(stats.meanT1, 2);
  assert.equal(stats.meanT2, 3);
  assert.equal(stats.onlyPhase1Count, 1);
  assert.equal(stats.onlyPhase2Count, 1);
});

test("mode baseline 1 fase menghitung statistik tanpa NaN dan memasukkan siswa SES null", () => {
  const rows = [
    {
      studentId: "b-1",
      studentName: "Anak Satu",
      studentUsername: "anak1",
      nisn: null,
      gender: "P",
      sesClass: null,
      schoolId: "sch-1",
      schoolName: "SDN A",
      schoolCity: null,
      classId: "cls-1",
      className: "1A",
      grade: 1,
      phase: "Fase 1",
      bestLevelNumber: 0,
      completedAt: "2026-01-10T00:00:00Z",
    },
    {
      studentId: "b-2",
      studentName: "Anak Dua",
      studentUsername: "anak2",
      nisn: null,
      gender: "L",
      sesClass: "atas",
      schoolId: "sch-1",
      schoolName: "SDN A",
      schoolCity: null,
      classId: "cls-1",
      className: "1A",
      grade: 1,
      phase: "Fase 1",
      bestLevelNumber: 6,
      completedAt: "2026-01-10T00:00:00Z",
    },
  ];

  const paired = pairStudentPhases(rows, "Fase 1", null, "school");
  assert.equal(paired.mode, "baseline");

  const litLevels = buildLevelScale(
    [0, 1, 2, 3, 4, 5, 6, 7, 8].map((n) => ({
      id: `l-${n}`,
      levelNumber: n,
      passingThreshold: 70,
      learningObjective: null,
    })),
    "literasi"
  );

  const stats = computeCapaianStats(paired.records, litLevels, 1, "baseline");
  assert.equal(stats.totalScoped, 2);
  assert.equal(stats.meanT1, 3);
  assert.equal(stats.meanT2, null);
  assert.equal(stats.priorityCount, 1);
  assert.equal(stats.t1ReachPct, 50);

  const equity = buildEquitySections(
    paired.records,
    paired.records,
    litLevels,
    "school",
    DEFAULT_CAPAIAN_FILTERS,
    1,
    "baseline"
  );
  const sesSection = equity.find((s) => s.title.includes("SES"));
  assert.ok(sesSection);
  assert.equal(sesSection.items.some((i) => i.id === "belum_ditentukan"), true);
  assert.equal(sesSection.items.some((i) => i.id === "atas"), true);

  const notes = buildReflectiveNotes(paired.records, stats, litLevels, 1);
  assert.equal(notes.hasPriority, true);
  assert.ok(!notes.gainText.includes("NaN"));
});

test("buildDivergingRows dimensi sekolah membatasi top 10 peserta terbanyak lalu tetap mengurutkan alfabetis", () => {
  const levels = buildLevelScale(
    [0, 1, 2, 3, 4].map((n) => ({
      id: `n-${n}`,
      levelNumber: n,
      passingThreshold: 70,
      learningObjective: null,
    })),
    "numerasi"
  );

  // Buat 12 sekolah dengan jumlah siswa berbeda dan nama tidak urut
  const schoolNames = [
    "SDN Z", "SDN M", "SDN B", "SDN K", "SDN A", "SDN Y",
    "SDN C", "SDN W", "SDN D", "SDN P", "SDN Q", "SDN R",
  ];
  const rows = [];
  schoolNames.forEach((name, idx) => {
    const count = idx < 10 ? 5 + idx : 1; // 2 sekolah terakhir paling sedikit
    for (let i = 0; i < count; i++) {
      rows.push({
        studentId: `st-${idx}-${i}`,
        studentName: `Siswa ${idx}-${i}`,
        studentUsername: `u${idx}_${i}`,
        nisn: null,
        gender: i % 2 === 0 ? "P" : "L",
        sesClass: "bawah",
        schoolId: `sch-${idx}`,
        schoolName: name,
        schoolCity: idx % 2 === 0 ? "Kab. PALI" : "Kab. Kutai Barat",
        classId: "cls-1",
        className: "3A",
        grade: 3,
        phase: "Fase 1",
        bestLevelNumber: (idx + i) % 5,
        completedAt: "2026-01-10T00:00:00Z",
      });
    }
  });

  const paired = pairStudentPhases(rows, "Fase 1", null, "community");
  const scoped = filterPairedRecords(paired.records, DEFAULT_CAPAIAN_FILTERS);
  const overall = computeCapaianStats(scoped, levels, 1, "baseline");
  const diverging = buildDivergingRows(
    scoped,
    overall,
    levels,
    "sekolah",
    DEFAULT_CAPAIAN_FILTERS,
    1,
    "baseline"
  );

  assert.equal(diverging.showingTop10Schools, true);
  assert.equal(diverging.totalSchoolsCount, 12);
  // 1 baris Cakupan Aktif + 10 baris sekolah
  assert.equal(diverging.rows.length, 11);
  const labels = diverging.rows.slice(1).map((r) => r.label);
  const expectedAlpha = [...labels].sort((a, b) => a.localeCompare(b, "id"));
  assert.deepEqual(labels, expectedAlpha);
});
