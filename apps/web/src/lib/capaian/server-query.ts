import { createServerClient } from "@pemantik/supabase";
import { sortPhasesNaturally } from "./normalize";
import type {
  CapaianCategoryMeta,
  CapaianDatasetPayload,
  CapaianInitialPayload,
  CapaianLevelDef,
  CapaianScope,
  StudentPhaseBestRow,
  SubjectAreaKey,
} from "./types";

const UUID_REGEX =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

const PAGE_SIZE = 1000;
const MAX_FALLBACK_PAGES = 25; // Batas aman 25.000 baris sesi per chunk sekolah pada jalur fallback
const ID_CHUNK_SIZE = 150;

function chunkArray<T>(items: T[], size: number): T[][] {
  const chunks: T[][] = [];
  for (let i = 0; i < items.length; i += size) {
    chunks.push(items.slice(i, i + size));
  }
  return chunks;
}

export function isValidUuid(value: string | null | undefined): value is string {
  return typeof value === "string" && UUID_REGEX.test(value.trim());
}

interface RawRpcRow {
  student_id?: unknown;
  student_name?: unknown;
  student_username?: unknown;
  nisn?: unknown;
  gender?: unknown;
  ses_class?: unknown;
  school_id?: unknown;
  school_name?: unknown;
  school_city?: unknown;
  class_id?: unknown;
  class_name?: unknown;
  grade?: unknown;
  phase?: unknown;
  best_level_number?: unknown;
  completed_at?: unknown;
}

interface RpcInvoker {
  rpc: (
    fn: string,
    params: Record<string, unknown>
  ) => Promise<{ data: unknown; error: { message?: string; code?: string } | null }>;
}

function asNullableString(val: unknown): string | null {
  return typeof val === "string" && val.length > 0 ? val : null;
}

function asNullableNumber(val: unknown): number | null {
  if (typeof val === "number" && Number.isFinite(val)) return val;
  if (typeof val === "string" && val.trim() !== "") {
    const parsed = Number(val);
    return Number.isFinite(parsed) ? parsed : null;
  }
  return null;
}

function parseRpcRows(raw: unknown): StudentPhaseBestRow[] {
  if (!Array.isArray(raw)) return [];
  const rows: StudentPhaseBestRow[] = [];

  for (const item of raw) {
    if (!item || typeof item !== "object") continue;
    const r = item as RawRpcRow;
    const studentId = asNullableString(r.student_id);
    const schoolId = asNullableString(r.school_id);
    const phase = asNullableString(r.phase);
    const bestLevelNumber = asNullableNumber(r.best_level_number);

    if (!studentId || !schoolId || !phase || bestLevelNumber === null) {
      continue;
    }

    rows.push({
      studentId,
      studentName: asNullableString(r.student_name) ?? "Tanpa Nama",
      studentUsername: asNullableString(r.student_username) ?? "",
      nisn: asNullableString(r.nisn),
      gender: asNullableString(r.gender),
      sesClass: asNullableString(r.ses_class),
      schoolId,
      schoolName: asNullableString(r.school_name) ?? "Sekolah Tanpa Nama",
      schoolCity: asNullableString(r.school_city),
      classId: asNullableString(r.class_id),
      className: asNullableString(r.class_name),
      grade: asNullableNumber(r.grade),
      phase,
      bestLevelNumber,
      completedAt: asNullableString(r.completed_at),
    });
  }

  return rows;
}

function normalizeSubjectArea(raw: string | null | undefined): SubjectAreaKey {
  return raw === "literasi" ? "literasi" : "numerasi";
}

function extractPhases(rows: StudentPhaseBestRow[]): string[] {
  const phaseFirstCompleted = new Map<string, string | null>();

  for (const row of rows) {
    const existing = phaseFirstCompleted.get(row.phase);
    if (existing === undefined) {
      phaseFirstCompleted.set(row.phase, row.completedAt);
    } else if (row.completedAt && (!existing || row.completedAt < existing)) {
      phaseFirstCompleted.set(row.phase, row.completedAt);
    }
  }

  return sortPhasesNaturally(
    Array.from(phaseFirstCompleted.entries()).map(([phase, firstCompletedAt]) => ({
      phase,
      firstCompletedAt,
    }))
  );
}

async function fetchTenantSchools(
  scope: CapaianScope,
  tenantId: string
): Promise<{
  tenantName: string;
  schools: { id: string; name: string; city: string | null }[];
}> {
  const supabase = createServerClient();

  if (scope === "community") {
    const [{ data: community }, { data: schoolsData, error: schoolsErr }] =
      await Promise.all([
        supabase
          .from("communities")
          .select("name")
          .eq("id", tenantId)
          .maybeSingle(),
        supabase
          .from("schools")
          .select("id, name, city")
          .eq("community_id", tenantId)
          .order("name", { ascending: true }),
      ]);

    if (schoolsErr) {
      throw new Error(`Gagal memuat daftar sekolah binaan: ${schoolsErr.message}`);
    }

    return {
      tenantName: community?.name ?? "Komunitas",
      schools: (schoolsData ?? []).map((s) => ({
        id: s.id,
        name: s.name,
        city: s.city ?? null,
      })),
    };
  }

  const { data: school, error: schoolErr } = await supabase
    .from("schools")
    .select("id, name, city")
    .eq("id", tenantId)
    .maybeSingle();

  if (schoolErr) {
    throw new Error(`Gagal memuat data sekolah: ${schoolErr.message}`);
  }

  return {
    tenantName: school?.name ?? "Sekolah",
    schools: school
      ? [{ id: school.id, name: school.name, city: school.city ?? null }]
      : [],
  };
}

async function fetchCategoryAndLevels(categoryId: string): Promise<{
  id: string;
  name: string;
  subjectArea: SubjectAreaKey;
  levels: CapaianLevelDef[];
} | null> {
  const supabase = createServerClient();

  const [{ data: category, error: catErr }, { data: levelsData, error: lvlErr }] =
    await Promise.all([
      supabase
        .from("question_categories")
        .select("id, name, subject_area")
        .eq("id", categoryId)
        .maybeSingle(),
      supabase
        .from("question_levels")
        .select("id, level_number, passing_threshold, learning_objective")
        .eq("category_id", categoryId)
        .order("level_number", { ascending: true }),
    ]);

  if (catErr) {
    throw new Error(`Gagal memuat kategori ujian: ${catErr.message}`);
  }
  if (lvlErr) {
    throw new Error(`Gagal memuat level ujian: ${lvlErr.message}`);
  }
  if (!category) return null;

  return {
    id: category.id,
    name: category.name,
    subjectArea: normalizeSubjectArea(category.subject_area),
    levels: (levelsData ?? []).map((lvl) => ({
      id: lvl.id,
      levelNumber: lvl.level_number,
      passingThreshold: lvl.passing_threshold,
      learningObjective: lvl.learning_objective,
    })),
  };
}

/**
 * Jalur fallback aman ketika migrasi RPC belum dideploy di database Supabase.
 * Hanya menarik kolom minimal (tanpa student_answers) dengan paginasi .range() dan chunking ID.
 */
async function fetchRowsViaFallbackQuery(
  scope: CapaianScope,
  tenantId: string,
  categoryId: string,
  levelNumberById: Map<string, number>
): Promise<StudentPhaseBestRow[]> {
  const supabase = createServerClient();
  const { schools } = await fetchTenantSchools(scope, tenantId);
  if (schools.length === 0) return [];

  const schoolIds = schools.map((s) => s.id);
  const schoolById = new Map(schools.map((s) => [s.id, s]));

  interface AggEntry {
    studentId: string;
    schoolId: string;
    phase: string;
    bestLevelNumber: number;
    completedAt: string | null;
  }

  const bestMap = new Map<string, AggEntry>();
  const schoolIdChunks = chunkArray(schoolIds, ID_CHUNK_SIZE);

  for (const schoolChunk of schoolIdChunks) {
    for (let page = 0; page < MAX_FALLBACK_PAGES; page++) {
      const from = page * PAGE_SIZE;
      const to = from + PAGE_SIZE - 1;

      const { data: batch, error: sessErr } = await supabase
        .from("assessment_sessions")
        .select("student_id, school_id, phase, current_level_id, level_id, completed_at")
        .in("school_id", schoolChunk)
        .eq("category_id", categoryId)
        .eq("status", "completed")
        .eq("is_void", false)
        .order("id", { ascending: true })
        .range(from, to);

      if (sessErr) {
        throw new Error(`Gagal memuat sesi asesmen: ${sessErr.message}`);
      }

      const items = batch ?? [];
      for (const ses of items) {
        if (!ses.student_id || !ses.school_id) continue;
        const phase = ses.phase?.trim() || "Tahap 1";
        const curNum = ses.current_level_id
          ? levelNumberById.get(ses.current_level_id)
          : undefined;
        const lvlNum = ses.level_id ? levelNumberById.get(ses.level_id) : undefined;
        const resolvedLevel = curNum ?? lvlNum ?? 0;

        const key = `${ses.student_id}::${phase}`;
        const existing = bestMap.get(key);
        if (!existing) {
          bestMap.set(key, {
            studentId: ses.student_id,
            schoolId: ses.school_id,
            phase,
            bestLevelNumber: resolvedLevel,
            completedAt: ses.completed_at ?? null,
          });
        } else {
          if (resolvedLevel > existing.bestLevelNumber) {
            existing.bestLevelNumber = resolvedLevel;
          }
          if (
            ses.completed_at &&
            (!existing.completedAt || ses.completed_at > existing.completedAt)
          ) {
            existing.completedAt = ses.completed_at;
            existing.schoolId = ses.school_id;
          }
        }
      }

      if (items.length < PAGE_SIZE) break;
    }
  }

  if (bestMap.size === 0) return [];

  const uniqueStudentIds = Array.from(
    new Set(Array.from(bestMap.values()).map((e) => e.studentId))
  );

  interface StudentMeta {
    id: string;
    full_name: string;
    username: string;
    nisn: string | null;
    gender: string;
    ses_class: string | null;
    class_id: string | null;
  }

  const studentById = new Map<string, StudentMeta>();
  for (let i = 0; i < uniqueStudentIds.length; i += ID_CHUNK_SIZE) {
    const chunk = uniqueStudentIds.slice(i, i + ID_CHUNK_SIZE);
    const { data: stRows, error: stErr } = await supabase
      .from("students")
      .select("id, full_name, username, nisn, gender, ses_class, class_id")
      .in("id", chunk);

    if (stErr) {
      throw new Error(`Gagal memuat profil siswa: ${stErr.message}`);
    }
    for (const st of stRows ?? []) {
      studentById.set(st.id, st);
    }
  }

  const uniqueClassIds = Array.from(
    new Set(
      Array.from(studentById.values())
        .map((st) => st.class_id)
        .filter((id): id is string => Boolean(id))
    )
  );

  const classById = new Map<string, { id: string; name: string; grade: number }>();
  for (let i = 0; i < uniqueClassIds.length; i += ID_CHUNK_SIZE) {
    const chunk = uniqueClassIds.slice(i, i + ID_CHUNK_SIZE);
    const { data: clsRows, error: clsErr } = await supabase
      .from("classes")
      .select("id, name, grade")
      .in("id", chunk);

    if (clsErr) {
      throw new Error(`Gagal memuat data kelas: ${clsErr.message}`);
    }
    for (const cls of clsRows ?? []) {
      classById.set(cls.id, cls);
    }
  }

  const rows: StudentPhaseBestRow[] = [];
  for (const agg of bestMap.values()) {
    const st = studentById.get(agg.studentId);
    const sc = schoolById.get(agg.schoolId);
    if (!st || !sc) continue;
    const cls = st.class_id ? classById.get(st.class_id) : undefined;

    rows.push({
      studentId: st.id,
      studentName: st.full_name || "Tanpa Nama",
      studentUsername: st.username || "",
      nisn: st.nisn ?? null,
      gender: st.gender ?? null,
      sesClass: st.ses_class ?? null,
      schoolId: sc.id,
      schoolName: sc.name,
      schoolCity: sc.city,
      classId: cls?.id ?? null,
      className: cls?.name ?? null,
      grade: cls?.grade ?? null,
      phase: agg.phase,
      bestLevelNumber: agg.bestLevelNumber,
      completedAt: agg.completedAt,
    });
  }

  return rows;
}

/**
 * Memuat dataset capaian terbaik untuk 1 kategori ujian pada tenant terotorisasi.
 */
export async function loadCapaianByCategory(ctx: {
  scope: CapaianScope;
  tenantId: string;
  categoryId: string;
}): Promise<CapaianDatasetPayload> {
  if (!isValidUuid(ctx.tenantId)) {
    throw new Error("Identitas wilayah kerja tidak valid.");
  }
  if (!isValidUuid(ctx.categoryId)) {
    throw new Error("Kategori ujian tidak valid.");
  }

  const catInfo = await fetchCategoryAndLevels(ctx.categoryId);
  if (!catInfo) {
    throw new Error("Kategori ujian tidak ditemukan.");
  }

  const supabase = createServerClient();
  const rpcClient = supabase as unknown as RpcInvoker;

  let rows: StudentPhaseBestRow[] = [];
  let source: "rpc" | "fallback" = "rpc";

  const { data: rpcData, error: rpcErr } = await rpcClient.rpc(
    "get_capaian_perkembangan_data",
    {
      p_scope: ctx.scope,
      p_scope_id: ctx.tenantId,
      p_category_id: ctx.categoryId,
    }
  );

  if (!rpcErr && Array.isArray(rpcData)) {
    rows = parseRpcRows(rpcData);
    source = "rpc";
  } else {
    // Fallback aman apabila fungsi RPC belum dideploy di database target
    const levelNumberById = new Map(
      catInfo.levels.map((lvl) => [lvl.id, lvl.levelNumber])
    );
    rows = await fetchRowsViaFallbackQuery(
      ctx.scope,
      ctx.tenantId,
      ctx.categoryId,
      levelNumberById
    );
    source = "fallback";
  }

  const phases = extractPhases(rows);

  return {
    categoryId: catInfo.id,
    categoryName: catInfo.name,
    subjectArea: catInfo.subjectArea,
    levels: catInfo.levels,
    phases,
    rows,
    source,
  };
}

/**
 * Memuat metadata awal halaman Capaian & Perkembangan beserta dataset kategori default.
 */
export async function loadCapaianInitialData(ctx: {
  scope: CapaianScope;
  tenantId: string;
}): Promise<CapaianInitialPayload> {
  if (!isValidUuid(ctx.tenantId)) {
    throw new Error("Identitas wilayah kerja tidak valid.");
  }

  const supabase = createServerClient();
  const { tenantName, schools } = await fetchTenantSchools(ctx.scope, ctx.tenantId);

  if (schools.length === 0) {
    return {
      scope: ctx.scope,
      tenantId: ctx.tenantId,
      tenantName,
      categories: [],
      initialDataset: null,
    };
  }

  const schoolIds = schools.map((s) => s.id);

  // Ambil seluruh master kategori dan level (jumlah kategori kecil, tidak terkena batas 1000 row)
  const [{ data: allCategories, error: catErr }, { data: allLevels, error: lvlErr }] =
    await Promise.all([
      supabase
        .from("question_categories")
        .select("id, name, subject_area")
        .order("name", { ascending: true }),
      supabase
        .from("question_levels")
        .select("id, category_id, level_number, passing_threshold, learning_objective")
        .order("level_number", { ascending: true }),
    ]);

  if (catErr) {
    throw new Error(`Gagal memuat daftar kategori ujian: ${catErr.message}`);
  }
  if (lvlErr) {
    throw new Error(`Gagal memuat daftar level ujian: ${lvlErr.message}`);
  }

  const levelsByCategory = new Map<string, CapaianLevelDef[]>();
  for (const lvl of allLevels ?? []) {
    if (!lvl.category_id) continue;
    const list = levelsByCategory.get(lvl.category_id) ?? [];
    list.push({
      id: lvl.id,
      levelNumber: lvl.level_number,
      passingThreshold: lvl.passing_threshold,
      learningObjective: lvl.learning_objective,
    });
    levelsByCategory.set(lvl.category_id, list);
  }

  // Hitung sesi selesai per kategori via HEAD count per chunk sekolah (aman dari limit 1000 row & HTTP 414)
  const schoolIdChunks = chunkArray(schoolIds, ID_CHUNK_SIZE);
  const categoryChecks = await Promise.all(
    (allCategories ?? []).map(async (cat): Promise<CapaianCategoryMeta> => {
      let totalCount = 0;
      for (const schoolChunk of schoolIdChunks) {
        const { count } = await supabase
          .from("assessment_sessions")
          .select("id", { count: "exact", head: true })
          .in("school_id", schoolChunk)
          .eq("category_id", cat.id)
          .eq("status", "completed")
          .eq("is_void", false);
        totalCount += count ?? 0;
      }

      return {
        id: cat.id,
        name: cat.name,
        subjectArea: normalizeSubjectArea(cat.subject_area),
        levels: levelsByCategory.get(cat.id) ?? [],
        sessionCount: totalCount,
      };
    })
  );

  // Tampilkan kategori yang sudah memiliki sesi selesai, urutkan berdasarkan jumlah sesi terbanyak
  const activeCategories = categoryChecks
    .filter((cat) => cat.sessionCount > 0)
    .sort((a, b) => b.sessionCount - a.sessionCount || a.name.localeCompare(b.name, "id"));

  let initialDataset: CapaianDatasetPayload | null = null;
  if (activeCategories.length > 0) {
    initialDataset = await loadCapaianByCategory({
      scope: ctx.scope,
      tenantId: ctx.tenantId,
      categoryId: activeCategories[0].id,
    });
  }

  return {
    scope: ctx.scope,
    tenantId: ctx.tenantId,
    tenantName,
    categories: activeCategories,
    initialDataset,
  };
}
