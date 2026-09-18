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
        .select('id, class_id')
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
        .select('id, nisn, full_name, class_id, gender, classes(name)')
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

    if (dataType === 'intervensi') {
      // === INTERVENSI DATA ===
      // 1. Dapatkan school_id dari data guru
      const { data: teacherProfile } = await adminClient
        .from('users')
        .select('school_id')
        .eq('id', teacherId)
        .single();
        
      const schoolId = teacherProfile?.school_id;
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

      // 1. Dapatkan school_id dari data guru
      const { data: teacherProfile } = await adminClient
        .from('users')
        .select('school_id')
        .eq('id', teacherId)
        .single();
        
      const schoolId = teacherProfile?.school_id;
      if (!schoolId) {
        return new Response(JSON.stringify({ error: "Teacher doesn't belong to a school." }), { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } });
      }

      // 2. Cari active stage (proses_asesmen)
      const { data: activeStage, error: stageError } = await adminClient
        .from('school_assessment_stages')
        .select('phase_request_id, phase')
        .eq('school_id', schoolId)
        .eq('current_stage', 'proses_asesmen')
        .single();

      if (stageError || !activeStage || !activeStage.phase_request_id) {
        return Response.json({
          success: false,
          error: 'FASE_BERAKHIR',
          message: 'Fase asesmen sudah berakhir atau belum ada fase yang disetujui.'
        }, { headers: corsHeaders });
      }

      // 3. Ambil category_id dari assessment_phase_requests
      const { data: phaseReq } = await adminClient
        .from('assessment_phase_requests')
        .select('category_id, valid_from, valid_until')
        .eq('id', activeStage.phase_request_id)
        .single();

      if (!phaseReq?.category_id) {
        return Response.json({
          success: false,
          error: 'NO_CATEGORY',
          message: 'Pengajuan fase tidak memiliki bank soal yang valid.'
        }, { headers: corsHeaders });
      }

      // 3b. Cari assessment_access yang aktif untuk sekolah ini (target school)
      const { data: accessData } = await adminClient
        .from('assessment_access')
        .select('id, valid_from, valid_until, is_active')
        .eq('target_type', 'school')
        .eq('target_id', schoolId)
        .eq('category_id', phaseReq.category_id)
        .eq('is_active', true)
        .order('created_at', { ascending: false })
        .limit(1)
        .maybeSingle();

      // 4. Ambil question_levels dan questions
      const { data: levels } = await adminClient
        .from('question_levels')
        .select('id')
        .eq('category_id', phaseReq.category_id);

      const levelIds = (levels || []).map((l: any) => l.id);
      let questionsData: any[] = [];
      if (levelIds.length > 0) {
        const { data: qData } = await adminClient
          .from('questions')
          .select('*')
          .in('level_id', levelIds);
        questionsData = qData || [];
      }

      // 5. Ambil students
      const { data: studentsData } = await adminClient
        .from('students')
        .select('id, nisn, full_name, class_id, gender')
        .in('class_id', selectedClassIds);

      return Response.json({
        success: true,
        phase: activeStage.phase,
        // Metadata fase untuk disimpan di SQLite lokal guru
        accessId: accessData?.id ?? null,
        phaseRequestId: activeStage.phase_request_id,
        validUntil: accessData?.valid_until ?? phaseReq?.valid_until ?? null,
        questions: questionsData,
        students: studentsData || []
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
