import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.3";

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

serve(async (req: Request) => {
  // Tangani request preflight CORS
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const { username, password } = await req.json();

    if (!username || !password) {
      return new Response(
        JSON.stringify({ error: "Username dan password wajib diisi" }),
        { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY") ?? "";

    // 1. Gunakan Admin Client untuk mencari user di tabel public.users
    const adminClient = createClient(supabaseUrl, serviceRoleKey, {
      auth: { autoRefreshToken: false, persistSession: false },
    });

    const { data: userRecord, error: lookupError } = await adminClient
      .from("users")
      .select("id, role, username, is_active, full_name, school_id")
      .eq("username", username.toLowerCase().trim())
      .single();

    if (lookupError || !userRecord) {
      return new Response(
        JSON.stringify({ error: "Username tidak ditemukan atau tidak terdaftar" }),
        { status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    if (!userRecord.is_active) {
      return new Response(
        JSON.stringify({ error: "Akun ini telah dinonaktifkan" }),
        { status: 403, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    if (userRecord.role !== "teacher") {
      return new Response(
        JSON.stringify({ error: "Akses ditolak. Akun ini bukan akun guru." }),
        { status: 403, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // 2. Dapatkan email asli dari auth.users
    const { data: authData, error: authLookupError } = await adminClient.auth.admin.getUserById(userRecord.id);

    if (authLookupError || !authData.user?.email) {
      return new Response(
        JSON.stringify({ error: "Konfigurasi akun bermasalah. Hubungi administrator." }),
        { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // 3. Gunakan Anon Client untuk SignIn (menghasilkan session JWT reguler yang valid)
    const anonClient = createClient(supabaseUrl, anonKey, {
      auth: { autoRefreshToken: false, persistSession: false },
    });

    const { data: signInData, error: signInError } = await anonClient.auth.signInWithPassword({
      email: authData.user.email,
      password: password,
    });

    if (signInError || !signInData.session) {
      return new Response(
        JSON.stringify({ error: "Password salah. Silakan coba lagi." }),
        { status: 401, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    // 4. Update last login
    await adminClient
      .from("users")
      .update({ last_login_at: new Date().toISOString() })
      .eq("id", userRecord.id);

    // 5. Kembalikan session + profil guru ke klien mobile
    return new Response(
      JSON.stringify({
        session: signInData.session,
        teacher: {
          id: userRecord.id,
          full_name: userRecord.full_name ?? authData.user.email ?? '',
          school_id: userRecord.school_id ?? null,
          role: userRecord.role,
        }
      }),
      { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );

  } catch (err: unknown) {
    const errorMessage = err instanceof Error ? err.message : String(err);
    console.error("[authenticate-teacher] Error:", errorMessage);
    return new Response(
      JSON.stringify({
        error: "Terjadi kesalahan internal server",
        details: errorMessage,
      }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  }
});
