import type { Metadata } from "next";
import { headers } from "next/headers";
import { redirect } from "next/navigation";
import React from "react";
import CapaianShell from "@/components/capaian/CapaianShell";
import { isValidUuid, loadCapaianInitialData } from "@/lib/capaian/server-query";

export const dynamic = "force-dynamic";

export const metadata: Metadata = {
  title: "Capaian & Perkembangan Sekolah | Pemantik",
  description:
    "Pemetaan distribusi level, alur perpindahan siswa, dan pemerataan capaian asesmen sekolah.",
};

export default async function SekolahCapaianPage() {
  const headersList = await headers();
  const role = headersList.get("x-user-role");
  const schoolId = headersList.get("x-school-id");

  if (role !== "school" || !isValidUuid(schoolId)) {
    redirect("/login");
  }

  let initialData = null;
  let loadError: string | null = null;

  try {
    initialData = await loadCapaianInitialData({
      scope: "school",
      tenantId: schoolId,
    });
  } catch (err) {
    console.error("[SekolahCapaianPage] Gagal memuat data awal:", err);
    loadError =
      "Gagal memuat data capaian dan perkembangan sekolah. Silakan muat ulang halaman.";
  }

  return (
    <div className="animate-fade-in">
      <div className="page-breadcrumb" style={{ marginBottom: "14px" }}>
        <span>{initialData?.tenantName ?? "Sekolah"}</span>
        <span className="page-breadcrumb-sep">›</span>
        <span>Capaian &amp; Perkembangan Sekolah</span>
      </div>

      {loadError || !initialData ? (
        <div
          role="alert"
          className="rounded-xl border border-red-200 bg-red-50 p-6 text-center space-y-3"
        >
          <p className="text-sm font-semibold text-[#a8281c]">
            {loadError ?? "Data tidak dapat dimuat."}
          </p>
          <a
            href="/sekolah/capaian"
            className="inline-block px-4 py-2 rounded-lg bg-[#102e50] text-white text-xs font-semibold hover:opacity-90"
          >
            Muat Ulang Halaman
          </a>
        </div>
      ) : (
        <CapaianShell initialData={initialData} />
      )}
    </div>
  );
}
