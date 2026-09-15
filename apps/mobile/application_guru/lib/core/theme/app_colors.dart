import 'package:flutter/material.dart';

/// Color tokens Pemantik PSPK - konsisten dengan aplikasi_anak.
/// Pallete utama: Navy (#102E50), Emas (#F2AF3E), Merah Marun (#A8281C).
class AppColors {
  // === WARNA PRIMER PSPK ===
  static const birNavy = Color(0xFF102E50);
  static const kuningEmas = Color(0xFFF2AF3E);
  static const merahMarun = Color(0xFFA8281C);

  // === WARNA SEKUNDER PSPK ===
  static const jingga = Color(0xFFDF632F);
  static const birTeal = Color(0xFF0874AA);
  static const kuningMuda = Color(0xFFF4B867);

  // === TURUNAN ===
  static const birNavyMuda = Color(0xFFEEF4FA);
  static const birNavyGelap = Color(0xFF0A1F38);

  // === SEMANTIK ===
  static const sukses = Color(0xFF22C55E);
  static const suksesContainer = Color(0xFFDCFCE7);
  static const peringatan = Color(0xFFF59E0B);
  static const peringatanContainer = Color(0xFFFEF3C7);
  static const gagal = Color(0xFFA8281C);
  static const gagalContainer = Color(0xFFFFDAD6);

  // === NETRAL ===
  static const background = Color(0xFFF9FAFB);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceVariant = Color(0xFFD3E4FE);
  static const surfaceContainer = Color(0xFFE0EDFF);
  static const textPrimary = birNavy;
  static const textMuted = Color(0xFF6B7280);
  static const border = Color(0xFFE5E7EB);
  static const borderStrong = Color(0xFFC4C6CF);

  // === DESIGN TOKENS (DESIGN.md) ===
  static const primary = Color(0xFF001934);
  static const onPrimary = Color(0xFFFFFFFF);
  static const primaryContainer = Color(0xFF102E50);
  static const onPrimaryContainer = Color(0xFF7C96BE);
  static const inversePrimary = Color(0xFFADC8F2);
  static const secondary = Color(0xFF805600);
  static const onSecondary = Color(0xFFFFFFFF);
  static const secondaryContainer = Color(0xFFFEBA48);
  static const onSecondaryContainer = Color(0xFF714B00);
  static const onSurface = Color(0xFF0B1C30);
  static const onSurfaceVariant = Color(0xFF43474E);
  static const error = Color(0xFFBA1A1A);
  static const onError = Color(0xFFFFFFFF);
  static const errorContainer = Color(0xFFFFDAD6);
  static const onErrorContainer = Color(0xFF93000A);
  static const surfaceTint = Color(0xFF456084);
  static const inverseSurface = Color(0xFF213145);
  static const inverseOnSurface = Color(0xFFEAF1FF);
  static const outline = Color(0xFF74777F);
  static const outlineVariant = Color(0xFFC4C6CF);

  // === GRADIENTS ===
  static const List<Color> flameGradient = [
    Color(0xFFF2AF3E),
    Color(0xFFDF632F),
  ];

  static const List<Color> navyGradient = [
    Color(0xFF102E50),
    Color(0xFF0A1F38),
  ];

  // === SESI UJIAN OFFLINE ===
  /// Warna badge/indikator saat server lokal aktif
  static const serverAktif = Color(0xFF22C55E);
  static const serverAktifContainer = Color(0xFFDCFCE7);
  static const serverMati = Color(0xFF6B7280);
}
