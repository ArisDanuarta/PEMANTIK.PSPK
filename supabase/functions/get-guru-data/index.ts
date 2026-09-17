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

    const [classesRes, studentsRes, stagesRes] = await Promise.all([
      adminClient.from('classes').select('id, name').in('id', classIds),
      adminClient.from('students')
        .select('id, gender, birth_date, ses_score, ses_class')
        .in('class_id', classIds),
      adminClient.from('school_assessment_stages')
        .select()
        .order('created_at', { ascending: false })
        .limit(3),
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
