"use server";

import { headers } from "next/headers";
import { isValidUuid, loadCapaianByCategory } from "@/lib/capaian/server-query";
import type { CapaianDatasetPayload, CapaianScope } from "@/lib/capaian/types";

export type CapaianActionResponse<T> =
  | { ok: true; data: T }
  | { ok: false; error: string };

async function resolveAuthorizedTenant(): Promise<
  { ok: true; scope: CapaianScope; tenantId: string } | { ok: false; error: string }
> {
  const headersList = await headers();
  const role = headersList.get("x-user-role");
  const communityId = headersList.get("x-community-id");
  const schoolId = headersList.get("x-school-id");

  if (role === "community") {
    if (!isValidUuid(communityId)) {
      return {
        ok: false,
        error: "Identitas komunitas pada sesi Anda tidak ditemukan. Silakan masuk ulang.",
      };
    }
    return { ok: true, scope: "community", tenantId: communityId };
  }

  if (role === "school") {
    if (!isValidUuid(schoolId)) {
      return {
        ok: false,
        error: "Identitas sekolah pada sesi Anda tidak ditemukan. Silakan masuk ulang.",
      };
    }
    return { ok: true, scope: "school", tenantId: schoolId };
  }

  return {
    ok: false,
    error: "Anda tidak memiliki izin untuk mengakses data Capaian & Perkembangan.",
  };
}

/**
 * Mengambil dataset capaian terbaik untuk 1 kategori ujian.
 * Scope dan tenant ID selalu dikunci dari header sesi middleware, bukan parameter klien.
 */
export async function getCapaianCategoryDataAction(
  categoryId: string
): Promise<CapaianActionResponse<CapaianDatasetPayload>> {
  try {
    const auth = await resolveAuthorizedTenant();
    if (!auth.ok) {
      return { ok: false, error: auth.error };
    }

    if (!isValidUuid(categoryId)) {
      return {
        ok: false,
        error: "Kategori ujian yang dipilih tidak valid.",
      };
    }

    const data = await loadCapaianByCategory({
      scope: auth.scope,
      tenantId: auth.tenantId,
      categoryId,
    });

    return { ok: true, data };
  } catch (err) {
    console.error("[getCapaianCategoryDataAction] Gagal memuat data capaian:", err);
    return {
      ok: false,
      error: "Gagal memuat data capaian dan perkembangan. Silakan coba lagi.",
    };
  }
}
