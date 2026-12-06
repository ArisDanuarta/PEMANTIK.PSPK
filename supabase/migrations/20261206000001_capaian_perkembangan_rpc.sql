-- =====================================================================================
-- PEMANTIK — RPC & Index Pendukung untuk Halaman Capaian & Perkembangan
-- Tanggal: 2026-12-06
-- Bersifat ADITIF (tidak mengubah tabel eksisting, aman untuk web dan apps/mobile).
-- =====================================================================================

BEGIN;

-- 1. Partial index untuk mempercepat agregasi sesi selesai per sekolah & kategori
CREATE INDEX IF NOT EXISTS idx_sessions_capaian_completed
  ON public.assessment_sessions (school_id, category_id, student_id, phase)
  WHERE status = 'completed' AND is_void = false;

-- 2. RPC read-only agregasi capaian terbaik (MAX level_number) per siswa per fase
CREATE OR REPLACE FUNCTION public.get_capaian_perkembangan_data(
  p_scope text,
  p_scope_id uuid,
  p_category_id uuid
)
RETURNS TABLE (
  student_id uuid,
  student_name text,
  student_username text,
  nisn text,
  gender text,
  ses_class text,
  school_id uuid,
  school_name text,
  school_city text,
  class_id uuid,
  class_name text,
  grade integer,
  phase text,
  best_level_number integer,
  completed_at timestamptz
)
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF p_scope NOT IN ('community', 'school') THEN
    RAISE EXCEPTION 'Invalid scope: %', p_scope;
  END IF;

  RETURN QUERY
  WITH scoped_schools AS (
    SELECT sc.id, sc.name, sc.city
    FROM public.schools sc
    WHERE (p_scope = 'community' AND sc.community_id = p_scope_id)
       OR (p_scope = 'school' AND sc.id = p_scope_id)
  ),
  session_levels AS (
    SELECT
      ses.student_id,
      ses.school_id,
      COALESCE(NULLIF(BTRIM(ses.phase), ''), 'Tahap 1') AS norm_phase,
      COALESCE(ql_cur.level_number, ql_lvl.level_number, 0) AS resolved_level,
      ses.completed_at
    FROM public.assessment_sessions ses
    INNER JOIN scoped_schools sc ON sc.id = ses.school_id
    LEFT JOIN public.question_levels ql_cur ON ql_cur.id = ses.current_level_id
    LEFT JOIN public.question_levels ql_lvl ON ql_lvl.id = ses.level_id
    WHERE ses.category_id = p_category_id
      AND ses.status = 'completed'
      AND ses.is_void = false
      AND ses.student_id IS NOT NULL
  ),
  best_per_student_phase AS (
    SELECT
      sl.student_id,
      -- Jika siswa tercatat pindah sekolah antar sesi, ambil school_id dari sesi terbaru
      (ARRAY_AGG(sl.school_id ORDER BY sl.completed_at DESC NULLS LAST))[1] AS latest_school_id,
      sl.norm_phase AS phase,
      MAX(sl.resolved_level)::integer AS best_level_number,
      MAX(sl.completed_at) AS completed_at
    FROM session_levels sl
    GROUP BY sl.student_id, sl.norm_phase
  )
  SELECT
    bp.student_id,
    COALESCE(st.full_name, 'Tanpa Nama')::text AS student_name,
    COALESCE(st.username, '')::text AS student_username,
    st.nisn::text AS nisn,
    st.gender::text AS gender,
    st.ses_class::text AS ses_class,
    sc.id AS school_id,
    sc.name::text AS school_name,
    sc.city::text AS school_city,
    cl.id AS class_id,
    cl.name::text AS class_name,
    cl.grade::integer AS grade,
    bp.phase::text AS phase,
    bp.best_level_number,
    bp.completed_at
  FROM best_per_student_phase bp
  INNER JOIN public.students st ON st.id = bp.student_id
  INNER JOIN scoped_schools sc ON sc.id = bp.latest_school_id
  LEFT JOIN public.classes cl ON cl.id = st.class_id;
END;
$$;

COMMENT ON FUNCTION public.get_capaian_perkembangan_data(text, uuid, uuid) IS
  'Mengembalikan 1 baris capaian terbaik (MAX level_number) per siswa per fase untuk halaman Capaian & Perkembangan role Komunitas dan Sekolah.';

-- Batasi eksekusi hanya ke service_role (dipanggil melalui Server Component / Server Action terotorisasi)
REVOKE ALL ON FUNCTION public.get_capaian_perkembangan_data(text, uuid, uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.get_capaian_perkembangan_data(text, uuid, uuid) TO service_role;

COMMIT;
