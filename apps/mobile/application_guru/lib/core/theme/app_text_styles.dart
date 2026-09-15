import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Typography system: Lora (serif) untuk konten editorial,
/// Rubik (sans-serif) untuk elemen UI.
class AppTextStyles {
  // ── Heading (Lora) ───────────────────────────────────────────────────────
  static final heading1 = GoogleFonts.lora(
    fontSize: 26,
    fontWeight: FontWeight.bold,
    color: AppColors.birNavyGelap,
    height: 1.3,
  );

  static final heading2 = GoogleFonts.lora(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.birNavyGelap,
    height: 1.4,
  );

  static final heading3 = GoogleFonts.lora(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.birNavyGelap,
    height: 1.4,
  );

  // ── Body (Rubik) ─────────────────────────────────────────────────────────
  static final bodyLarge = GoogleFonts.rubik(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: AppColors.birNavy,
    height: 1.5,
  );

  static final bodyMedium = GoogleFonts.rubik(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: AppColors.birNavy,
    height: 1.5,
  );

  static final bodySmall = GoogleFonts.rubik(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: AppColors.birNavy,
    height: 1.5,
  );

  // ── Labels (Rubik) ───────────────────────────────────────────────────────
  static final labelLarge = GoogleFonts.rubik(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.birNavy,
  );

  static final labelMedium = GoogleFonts.rubik(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.birNavy,
  );

  static final labelSmall = GoogleFonts.rubik(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.textMuted,
  );

  static final label = GoogleFonts.rubik(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.textMuted,
  );

  // ── UI Controls ──────────────────────────────────────────────────────────
  static final buttonText = GoogleFonts.rubik(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );

  static final buttonTextSmall = GoogleFonts.rubik(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );

  // ── Tab / Navigation ─────────────────────────────────────────────────────
  static final tabLabel = GoogleFonts.rubik(
    fontSize: 12,
    fontWeight: FontWeight.w500,
  );

  // ── KPI / Angka Besar ────────────────────────────────────────────────────
  static final kpiNumber = GoogleFonts.lora(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: AppColors.birNavy,
    height: 1.2,
  );

  static final kpiLabel = GoogleFonts.rubik(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppColors.textMuted,
    letterSpacing: 0.5,
  );
}
