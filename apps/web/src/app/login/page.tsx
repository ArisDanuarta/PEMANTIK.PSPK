import React from "react";
import type { Metadata } from "next";
import { getSystemSettings } from "../actions/settings";
import { getLatestActiveRelease } from "../actions/releases";
import LoginForm from "./LoginForm";

export const metadata: Metadata = {
  title: "Masuk ke Sistem - Platform Asesmen Pemantik PSPK",
  description:
    "Portal asesmen literasi dan numerasi berjenjang oleh Pusat Studi Pendidikan dan Kebijakan (PSPK).",
};

export default async function LoginPage() {
  // Ambil pengaturan sistem dan rilis APK secara paralel di Server Component
  const [settingsRes, releaseRes] = await Promise.all([
    getSystemSettings().catch(() => ({ success: false, data: null })),
    getLatestActiveRelease().catch(() => ({ downloadUrl: null })),
  ]);

  const maintenanceData =
    settingsRes.success && settingsRes.data?.maintenance_mode
      ? {
          active: true,
          message:
            settingsRes.data.maintenance_message ||
            "Sistem sedang dalam perbaikan rutin.",
        }
      : null;

  const apkUrl = releaseRes?.downloadUrl || null;

  return (
    <LoginForm
      initialMaintenance={maintenanceData}
      initialApkUrl={apkUrl}
    />
  );
}
