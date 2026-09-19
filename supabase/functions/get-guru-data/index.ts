// deno-lint-ignore-file no-explicit-any
import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.3";

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

serve(async (req: Request) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    // Verifikasi Authorization header
    const authHeader = req.headers.get('Authorization');
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return new Response(JSON.stringify({ error: 'Unauthorized' }), {
        status: 401, headers: { ...corsHeaders, 'Content-Type': 'application/json' }
      });
    }
    const jwt = authHeader.replace('Bearer ', '');

    const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";

    // Admin client menggunakan service role — bypass RLS, sama seperti web
    const adminClient = createClient(supabaseUrl, serviceRoleKey, {
      auth: { autoRefreshToken: false, persistSession: false },
    });

    // Verifikasi JWT untuk mendapatkan user ID
    const { data: { user }, error: authError } = await adminClient.auth.getUser(jwt);
    if (authError || !user) {
      return new Response(JSON.stringify({ error: 'Token tidak valid atau expired' }), {
        status: 401, headers: { ...corsHeaders, 'Content-Type': 'application/json' }
      });
    }

    const teacherId = user.id;

    // Ambil body request untuk tipe data yang diminta
    const body = await req.json().catch(() => ({}));
    const dataType = body.type ?? 'dashboard'; // 'dashboard' | 'kelas' | 'siswa'

    // === 1. Ambil class_teachers (sama untuk semua endpoint) ===
    const { data: classTeacherRows } = await adminClient
      .from('class_teachers' as any)
      .select('class_id')
      .eq('teacher_id', teacherId);

    const classIds: string[] = (classTeacherRows ?? []).map((r: any) => r.class_id);

    if (dataType === 'kelas') {
      // === KELAS DATA ===
      if (classIds.length === 0) {
        return Response.json({ kelas: [] }, { headers: corsHeaders });
      }

      const { data: classesData } = await adminClient
        .from('classes')
        .select('id, name, grade')
        .in('id', classIds)
        .order('name');

      const { data: studentsData } = await adminClient
        .from('students')
        .select('id, class_id, username, full_name, nisn')
        .in('class_id', classIds);

      const studentIds = (studentsData ?? []).map((s: any) => s.id);

      const { data: sessionsData } = studentIds.length === 0 ? { data: [] } : await adminClient
        .from('assessment_sessions')
        .select('student_id, status, synced_at')
        .in('student_id', studentIds)
        .eq('status', 'completed');

      return Response.json({
        kelas: classesData ?? [],
        students: studentsData ?? [],
        sessions: sessionsData ?? [],
      }, { headers: corsHeaders });
    }

    if (dataType === 'siswa') {
      // === SISWA DATA ===
      if (classIds.length === 0) {
        return Response.json({ siswa: [] }, { headers: corsHeaders });
      }

      const { data: studentsData } = await adminClient
        .from('students')
        .select('id, nisn, full_name, username, class_id, gender, classes(name)')
        .in('class_id', classIds)
        .order('full_name');

      const studentIds = (studentsData ?? []).map((s: any) => s.id);

      const { data: sessionsData } = studentIds.length === 0 ? { data: [] } : await adminClient
        .from('assessment_sessions')
        .select('student_id, status, score, completed_at')
        .in('student_id', studentIds);

      return Response.json({
        siswa: studentsData ?? [],
        sessions: sessionsData ?? [],
      }, { headers: corsHeaders });
    }
    
    if (!teacherId) throw new Error("No user ID found");

    // Dapatkan school_id dari data guru secara global
    const { data: teacherProfile } = await adminClient
      .from('users')
      .select('school_id')
      .eq('id', teacherId)
      .single();
      
    const schoolId = teacherProfile?.school_id;

    if (dataType === 'intervensi') {
      // === INTERVENSI DATA ===
      if (!schoolId) {
        return Response.json({ activeStages: [], history: [] }, { headers: corsHeaders });
      }

      // 2. Ambil stage yang sedang intervensi
      const { data: stagesData } = await adminClient
        .from('school_assessment_stages')
        .select('id, phase, current_stage')
        .eq('school_id', schoolId)
        .eq('current_stage', 'intervensi');

      // 3. Ambil riwayat intervensi milik sekolah ini
      const { data: historyData } = await adminClient
        .from('interventions')
        .select('id, phase, kondisi_awal, upaya_dilakukan, perubahan_signifikan, alasan_bermakna, created_at, stage_id, submitted_by, intervention_tag_links(intervention_tags(name))')
        .eq('school_id', schoolId)
        .order('created_at', { ascending: false });

      return Response.json({
        activeStages: stagesData ?? [],
        history: historyData ?? []
      }, { headers: corsHeaders });
    }

    if (dataType === 'download-offline') {
      const { selectedClassIds } = body;
      if (!selectedClassIds || !Array.isArray(selectedClassIds) || selectedClassIds.length === 0) {
        return new Response(JSON.stringify({ error: "Invalid request. selectedClassIds is required." }), { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } });
      }
      if (!schoolId) {
        return new Response(JSON.stringify({ error: "Teacher doesn't belong to a school." }), { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } });
      }

      // 1. Ambil SEMUA active stages ('proses_asesmen') untuk sekolah ini
      const { data: activeStages, error: stageError } = await adminClient
        .from('school_assessment_stages')
        .select('id, phase_request_id, phase')
        .eq('school_id', schoolId)
        .eq('current_stage', 'proses_asesmen')
        .order('stage_updated_at', { ascending: false });

      // 2. Ambil juga assessment_access yang aktif untuk sekolah ini
      const { data: activeAccesses } = await adminClient
        .from('assessment_access')
        .select('id, category_id, valid_from, valid_until, is_active')
        .eq('target_type', 'school')
        .eq('target_id', schoolId)
        .eq('is_active', true);

      // Kumpulkan phase_request_id
      const phaseRequestIds = (activeStages ?? []).map((s: any) => s.phase_request_id).filter(Boolean);
      let phaseRequests: any[] = [];
      if (phaseRequestIds.length > 0) {
        const { data: prData } = await adminClient
          .from('assessment_phase_requests')
          .select('id, category_id, phase, valid_from, valid_until, status')
          .in('id', phaseRequestIds);
        phaseRequests = prData ?? [];
      }

      // Kumpulkan semua category_id unik
      const categoryIdSet = new Set<string>();
      phaseRequests.forEach((pr: any) => {
        if (pr.category_id) categoryIdSet.add(pr.category_id);
      });
      (activeAccesses ?? []).forEach((acc: any) => {
        if (acc.category_id) categoryIdSet.add(acc.category_id);
      });
      const categoryIds = Array.from(categoryIdSet);

      if (categoryIds.length === 0) {
        return Response.json({
          success: false,
          error: 'FASE_BERAKHIR',
          message: 'Fase asesmen sudah berakhir atau belum ada paket fase yang disetujui.',
        }, { headers: corsHeaders });
      }

      // 3. Ambil data kategori (nama paket & subject_area)
      const { data: categoriesData } = await adminClient
        .from('question_categories')
        .select('id, name, subject_area')
        .in('id', categoryIds);

      const categories = categoriesData ?? [];

      // 4. Ambil semua level untuk seluruh kategori ini
      const { data: levelsData } = await adminClient
        .from('question_levels')
        .select('id, category_id, level_number, time_limit_sec, passing_threshold')
        .in('category_id', categoryIds)
        .order('level_number', { ascending: true });

      const levels = levelsData ?? [];
      const levelIds = levels.map((l: any) => l.id);

      // 5. Ambil semua soal untuk seluruh level
      let questionsData: any[] = [];
      if (levelIds.length > 0) {
        const { data: qData } = await adminClient
          .from('questions')
          .select('*')
          .in('level_id', levelIds);
        questionsData = qData ?? [];
      }

      // Map level_id -> level info & category
      const levelMap = new Map<string, any>();
      levels.forEach((lvl: any) => levelMap.set(lvl.id, lvl));

      const categoryMap = new Map<string, any>();
      categories.forEach((cat: any) => categoryMap.set(cat.id, cat));

      // Perkarya soal dengan category_id, category_name, dan level_number
      const enrichedQuestions = questionsData.map((q: any) => {
        const lvl = levelMap.get(q.level_id);
        const cat = lvl ? categoryMap.get(lvl.category_id) : null;
        return {
          ...q,
          category_id: lvl?.category_id ?? null,
          category_name: cat?.name ?? '',
          level_number: lvl?.level_number ?? 0,
        };
      });

      // 6. Bentuk struktur packages lengkap untuk mobile
      const packagesList = categories.map((cat: any) => {
        const catLevels = levels.filter((l: any) => l.category_id === cat.id);
        const catQuestions = enrichedQuestions.filter((q: any) => q.category_id === cat.id);

        const pr = phaseRequests.find((p: any) => p.category_id === cat.id);
        const acc = (activeAccesses ?? []).find((a: any) => a.category_id === cat.id);
        const phaseName = pr?.phase ?? activeStages?.[0]?.phase ?? cat.name;
        const validUntil = acc?.valid_until ?? pr?.valid_until ?? null;

        return {
          id: cat.id,
          name: cat.name,
          subject_area: cat.subject_area,
          phase: phaseName,
          access_id: acc?.id ?? null,
          phase_request_id: pr?.id ?? null,
          valid_until: validUntil,
          total_levels: catLevels.length,
          total_questions: catQuestions.length,
          levels: catLevels.map((lvl: any) => ({
            id: lvl.id,
            level_number: lvl.level_number,
            total_soal: catQuestions.filter((q: any) => q.level_id === lvl.id).length,
          })),
        };
      });

      // 7. Ambil siswa dari kelas yang dipilih
      const { data: studentsData } = await adminClient
        .from('students')
        .select('id, nisn, full_name, username, class_id, gender, school_id')
        .in('class_id', selectedClassIds);

      const mainPhase = activeStages?.[0]?.phase ?? packagesList[0]?.phase ?? 'Asesmen';
      const mainAccessId = activeAccesses?.[0]?.id ?? null;
      const mainPhaseReqId = phaseRequests?.[0]?.id ?? null;
      const mainValidUntil = activeAccesses?.[0]?.valid_until ?? phaseRequests?.[0]?.valid_until ?? null;

      return Response.json({
        success: true,
        schoolId: schoolId,
        phase: mainPhase,
        accessId: mainAccessId,
        phaseRequestId: mainPhaseReqId,
        validUntil: mainValidUntil,
        packages: packagesList,
        questions: enrichedQuestions,
        students: studentsData || [],
      }, { headers: corsHeaders });
    }

    // === DASHBOARD DATA (default) ===
    if (classIds.length === 0) {
      return Response.json({
        classIds: [],
        totalKelas: 0,
        students: [],
        sessions: [],
        stages: [],
      }, { headers: corsHeaders });
    }

    const [_classesRes, studentsRes, stagesRes] = await Promise.all([
      adminClient.from('classes').select('id, name').in('id', classIds),
      adminClient.from('students')
        .select('id, gender, birth_date, ses_score, ses_class')
        .in('class_id', classIds),
      adminClient.from('school_assessment_stages')
        .select('id, phase, current_stage, stage_updated_at, created_at')
        .eq('school_id', schoolId)
        .order('created_at', { ascending: false })
        .limit(1),
    ]);

    const studentIds: string[] = (studentsRes.data ?? []).map((s: any) => s.id);

    const { data: sessionsData } = studentIds.length === 0 ? { data: [] } : await adminClient
      .from('assessment_sessions')
      .select('id, student_id, status, score, completed_at, phase, students!inner(class_id, classes(name))')
      .in('student_id', studentIds)
      .order('completed_at', { ascending: false });

    return Response.json({
      classIds,
      totalKelas: classIds.length,
      students: studentsRes.data ?? [],
      sessions: sessionsData ?? [],
      stages: stagesRes.data ?? [],
    }, { headers: corsHeaders });

  } catch (err: unknown) {
    const errorMessage = err instanceof Error ? err.message : String(err);
    console.error("[get-guru-data] Error:", errorMessage);
    return new Response(JSON.stringify({ error: 'Internal server error', details: errorMessage }), {
      status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' }
    });
  }
});
