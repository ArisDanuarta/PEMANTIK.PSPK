"use server";

import { createServerClient } from "@pemantik/supabase/client";

export async function uploadApkRelease(formData: FormData) {
  const supabase = createServerClient(); // service role - bypass RLS

  const file = formData.get("file") as File;
  const versionName = formData.get("versionName") as string;
  const versionCode = parseInt(formData.get("versionCode") as string);
  const releaseNotes = formData.get("releaseNotes") as string;
  const isMandatory = formData.get("isMandatory") === "true";

  if (!file || !versionName || !versionCode) {
    return { error: "Data tidak lengkap" };
  }

  // 1. Upload file ke bucket 'releases'
  const fileName = `pemantik-${versionName}-${Date.now()}.apk`;
  const arrayBuffer = await file.arrayBuffer();
  const buffer = Buffer.from(arrayBuffer);

  const { data: uploadData, error: uploadError } = await supabase.storage
    .from("releases")
    .upload(fileName, buffer, {
      contentType: "application/vnd.android.package-archive",
      upsert: true,
    });

  if (uploadError) {
    console.error("Upload error:", uploadError);
    return { error: uploadError.message };
  }

  // 2. Dapatkan public URL
  const { data: publicUrlData } = supabase.storage
    .from("releases")
    .getPublicUrl(uploadData.path);

  // 3. Simpan ke database
  const { error: dbError } = await supabase.from("app_releases").insert({
    version_name: versionName,
    version_code: versionCode,
    release_notes: releaseNotes || null,
    download_url: publicUrlData.publicUrl,
    is_mandatory: isMandatory,
    is_active: true,
  });

  if (dbError) {
    console.error("DB error:", dbError);
    return { error: dbError.message };
  }

  return { success: true, downloadUrl: publicUrlData.publicUrl };
}

export async function createExternalRelease(data: {
  versionName: string;
  versionCode: number;
  releaseNotes: string;
  isMandatory: boolean;
  downloadUrl: string;
}) {
  const supabase = createServerClient();

  const { error: dbError } = await supabase.from("app_releases").insert({
    version_name: data.versionName,
    version_code: data.versionCode,
    release_notes: data.releaseNotes || null,
    download_url: data.downloadUrl,
    is_mandatory: data.isMandatory,
    is_active: true,
  });

  if (dbError) {
    console.error("DB error:", dbError);
    return { error: dbError.message };
  }

  return { success: true };
}

export async function updateRelease(id: string, data: Partial<{
  version_name: string;
  version_code: number;
  release_notes: string | null;
  download_url: string;
  is_mandatory: boolean;
  is_active: boolean;
}>) {
  const supabase = createServerClient();
  const { error } = await supabase.from("app_releases").update(data).eq("id", id);
  if (error) return { error: error.message };
  return { success: true };
}

export async function deleteRelease(id: string) {
  const supabase = createServerClient();
  const { error } = await supabase.from("app_releases").delete().eq("id", id);
  if (error) return { error: error.message };
  return { success: true };
}

export async function getLatestActiveRelease(): Promise<{ downloadUrl: string | null }> {
  try {
    const supabase = createServerClient();
    const { data } = await supabase
      .from("app_releases")
      .select("download_url")
      .eq("is_active", true)
      .order("version_code", { ascending: false })
      .limit(1)
      .maybeSingle();

    if (data?.download_url) {
      let url = data.download_url;
      if (url.includes("drive.google.com/file/d/")) {
        const match = url.match(/\/d\/([a-zA-Z0-9_-]+)/);
        if (match && match[1]) {
          url = `https://drive.google.com/uc?export=download&id=${match[1]}`;
        }
      }
      return { downloadUrl: url };
    }
  } catch (err) {
    console.error("Error fetching latest release:", err);
  }
  return { downloadUrl: null };
}
