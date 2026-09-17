import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/section_header.dart';
import '../dashboard_state.dart';

/// Definisi 5 tahap timeline — sama persis dengan web
class _TimelineStep {
  final int stepNumber;
  final String key;
  final String shortLabel;
  final String title;
  final Color color;
  final WidgetBuilder contentBuilder;
  final String emoji;

  const _TimelineStep({
    required this.stepNumber,
    required this.key,
    required this.shortLabel,
    required this.title,
    required this.color,
    required this.contentBuilder,
    required this.emoji,
  });
}

final _steps = [
  _TimelineStep(
    stepNumber: 1,
    key: 'persiapan_akun',
    shortLabel: 'Persiapan',
    title: 'Persiapan Akun & Dapodik',
    color: const Color(0xFF102e50),
    emoji: '📋',
    contentBuilder: (context) => RichText(
      text: TextSpan(
        style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted, height: 1.6),
        children: const [
          TextSpan(text: 'Sekolah Anda berada di bawah naungan '),
          TextSpan(text: 'Komunitas Induk', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          TextSpan(text: '. Komunitas bertugas membuat dan memverifikasi data Dapodik sekolah Anda. Namun, Anda tetap dapat memeriksa dan memastikan data siswa di kelas Anda benar.\n\n'),
          TextSpan(text: '⏳ Hak akses konfirmasi perpindahan ke Tahap 2 dipegang penuh oleh Komunitas Induk Anda.', style: TextStyle(color: Color(0xFFd97706), fontWeight: FontWeight.w600)),
        ],
      ),
    ),
  ),
  _TimelineStep(
    stepNumber: 2,
    key: 'pengajuan_fase',
    shortLabel: 'Pengajuan',
    title: 'Pengajuan Fase Asesmen',
    color: const Color(0xFFf2af3e),
    emoji: '📝',
    contentBuilder: (context) => RichText(
      text: TextSpan(
        style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted, height: 1.6),
        children: const [
          TextSpan(text: 'Pada tahap ini, '),
          TextSpan(text: 'Komunitas Induk', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          TextSpan(text: ' bertugas mengajukan fase asesmen beserta rentang tanggal pelaksanaan ke Super Admin.\n\n'),
          TextSpan(text: 'Note: ', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFb45309))),
          TextSpan(text: 'Walaupun paket ujian sudah ada, siswa di sekolah Anda '),
          TextSpan(text: 'belum/tidak dapat mengerjakan ujian', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          TextSpan(text: ' sebelum pengajuan fase dari Komunitas di-ACC oleh Super Admin.'),
        ],
      ),
    ),
  ),
  _TimelineStep(
    stepNumber: 3,
    key: 'proses_asesmen',
    shortLabel: 'Asesmen',
    title: 'Pelaksanaan Asesmen',
    color: const Color(0xFF0874aa),
    emoji: '✏️',
    contentBuilder: (context) => RichText(
      text: TextSpan(
        style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted, height: 1.6),
        children: const [
          TextSpan(text: 'Sistem otomatis membaca tanggal mulai dan akhir asesmen yang diajukan. ', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          TextSpan(text: 'Anak-siswa di kelas kini dapat masuk menggunakan akun kredensial mereka dan mengerjakan ujian sesuai paket yang aktif.\n\n'),
          TextSpan(text: 'ℹ️ Timeline pelaksanaan dipantau bersama oleh Komunitas Induk. Asesmen akan selesai sesuai batas waktu atau jika ditutup oleh Komunitas.', style: TextStyle(color: Color(0xFF0874aa), fontWeight: FontWeight.w600)),
        ],
      ),
    ),
  ),
  _TimelineStep(
    stepNumber: 4,
    key: 'intervensi',
    shortLabel: 'Intervensi',
    title: 'Laporan & Form Intervensi',
    color: const Color(0xFFdf632f),
    emoji: '📊',
    contentBuilder: (context) => RichText(
      text: TextSpan(
        style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted, height: 1.6),
        children: const [
          TextSpan(text: 'Pada tahap ini, Anda wajib mengisi Form Intervensi.\n\n', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          TextSpan(text: 'PENTING & WAJIB: ', style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFFdc2626))),
          TextSpan(text: 'Sekolah wajib melengkapi form intervensi kualitatif. Kontribusi narasi intervensi Anda akan menjadi bahan analisis kebijakan dan pemantauan capaian siswa.'),
        ],
      ),
    ),
  ),
  _TimelineStep(
    stepNumber: 5,
    key: 'selesai',
    shortLabel: 'Selesai',
    title: 'Selesai & Siklus Berikutnya',
    color: const Color(0xFF2d9e5f),
    emoji: '🎉',
    contentBuilder: (context) => RichText(
      text: TextSpan(
        style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted, height: 1.6),
        children: const [
          TextSpan(text: 'Seluruh rangkaian asesmen dan intervensi pada fase saat ini telah tuntas dengan sempurna. Data capaian dan intervensi sekolah Anda telah diarsipkan.\n\n'),
          TextSpan(text: 'Sekolah Anda akan mengikuti jadwal pembukaan siklus fase berikutnya yang diajukan oleh Komunitas Induk.', style: TextStyle(color: Color(0xFF2d9e5f), fontWeight: FontWeight.w600)),
        ],
      ),
    ),
  ),
];

class AssessmentTimeline extends StatefulWidget {
  final List<TimelineStage> stages;

  const AssessmentTimeline({super.key, required this.stages});

  @override
  State<AssessmentTimeline> createState() => _AssessmentTimelineState();
}

class _AssessmentTimelineState extends State<AssessmentTimeline> {
  int _selectedStepIndex = 0;

  @override
  void initState() {
    super.initState();
    _selectedStepIndex = _computeCurrentStepIndex();
  }

  @override
  void didUpdateWidget(AssessmentTimeline oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stages != widget.stages) {
      setState(() => _selectedStepIndex = _computeCurrentStepIndex());
    }
  }

  int _computeCurrentStepIndex() {
    if (widget.stages.isEmpty) return 0;
    final currentKey = widget.stages.first.currentStage;
    final idx = _steps.indexWhere((s) => s.key == currentKey);
    return idx >= 0 ? idx : 0;
  }

  /// Status tiap step: 'selesai', 'proses', 'belum'
  String _getStepStatus(int index) {
    if (widget.stages.isEmpty) return 'belum';
    final currentKey = widget.stages.first.currentStage;
    final currentIdx = _steps.indexWhere((s) => s.key == currentKey);

    if (_steps[index].key == currentKey) return 'proses';
    if (currentIdx > index) return 'selesai';
    return 'belum';
  }

  @override
  Widget build(BuildContext context) {
    if (widget.stages.isEmpty) return const SizedBox.shrink();

    final stageInfo = widget.stages.first;
    final currentStep = _steps[_selectedStepIndex];
    final currentStepStatus = _getStepStatus(_selectedStepIndex);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Timeline Asesmen',
          accentColor: AppColors.birNavy,
        ),
        const SizedBox(height: 12),

        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Header: Fase & Status ──────────────────────────────────
              _buildHeader(stageInfo, currentStepStatus),

              // ── Horizontal Stepper ────────────────────────────────────
              _buildHorizontalStepper(),

              // ── Detail Card Step yang Dipilih ─────────────────────────
              _buildDetailCard(context, currentStep, currentStepStatus, stageInfo),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(TimelineStage stage, String currentStatus) {
    final statusColor = currentStatus == 'proses'
        ? const Color(0xFFb45309)
        : currentStatus == 'selesai'
            ? const Color(0xFF15803d)
            : AppColors.textMuted;
    final statusBg = currentStatus == 'proses'
        ? const Color(0xFFfef3c7)
        : currentStatus == 'selesai'
            ? const Color(0xFFdcfce7)
            : AppColors.surfaceVariant;
    final statusLabel = currentStatus == 'proses'
        ? '⚡ Berlangsung'
        : currentStatus == 'selesai'
            ? '✓ Selesai'
            : '⏳ Belum Mulai';

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.birNavy.withValues(alpha: 0.04),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Timeline Asesmen: ${stage.namaFase}',
                  style: AppTextStyles.heading3.copyWith(
                    color: AppColors.birNavy,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tahap saat ini: ${_steps[_computeCurrentStepIndex()].shortLabel}',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.textMuted,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: statusBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: statusColor.withValues(alpha: 0.4)),
            ),
            child: Text(
              statusLabel,
              style: AppTextStyles.labelSmall.copyWith(
                color: statusColor,
                fontWeight: FontWeight.w700,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHorizontalStepper() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        children: List.generate(_steps.length, (index) {
          final step = _steps[index];
          final status = _getStepStatus(index);
          final isSelected = _selectedStepIndex == index;
          final isLast = index == _steps.length - 1;

          final circleColor = isSelected
              ? step.color
              : status == 'selesai'
                  ? const Color(0xFFdcfce7)
                  : status == 'proses'
                      ? const Color(0xFFfef3c7)
                      : AppColors.surfaceVariant;

          final textColor = isSelected
              ? Colors.white
              : status == 'selesai'
                  ? const Color(0xFF15803d)
                  : status == 'proses'
                      ? const Color(0xFFb45309)
                      : AppColors.textMuted;

          final borderColor = isSelected
              ? step.color
              : status == 'selesai'
                  ? const Color(0xFF22c55e)
                  : status == 'proses'
                      ? const Color(0xFFf59e0b)
                      : AppColors.border;

          final badgeBg = status == 'selesai'
              ? const Color(0xFFdcfce7)
              : status == 'proses'
                  ? const Color(0xFFfef3c7)
                  : AppColors.surfaceVariant;

          final badgeColor = status == 'selesai'
              ? const Color(0xFF15803d)
              : status == 'proses'
                  ? const Color(0xFFb45309)
                  : AppColors.textMuted;

          return Row(
            children: [
              GestureDetector(
                onTap: () => setState(() => _selectedStepIndex = index),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Circle
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: circleColor,
                        border: Border.all(
                          color: borderColor,
                          width: isSelected ? 3 : 2,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: step.color.withValues(alpha: 0.3),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                )
                              ]
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          status == 'selesai' && !isSelected
                              ? '✓'
                              : '${step.stepNumber}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: textColor,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Label
                    SizedBox(
                      width: 64,
                      child: Text(
                        step.shortLabel,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.labelSmall.copyWith(
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? AppColors.birNavy : AppColors.textMuted,
                          fontSize: 10,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Status badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: borderColor.withValues(alpha: 0.5)),
                      ),
                      child: Text(
                        status == 'selesai' ? 'Selesai' : status == 'proses' ? 'Proses' : 'Belum',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: badgeColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Connecting line
              if (!isLast)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 24,
                  height: 3,
                  margin: const EdgeInsets.only(bottom: 32),
                  decoration: BoxDecoration(
                    color: status == 'selesai' || (status == 'proses' && _selectedStepIndex > index)
                        ? const Color(0xFF0874aa)
                        : AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildDetailCard(BuildContext context, _TimelineStep step, String status, TimelineStage stage) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: Container(
          key: ValueKey(step.key),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: step.color.withValues(alpha: 0.25), width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Step label
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.emoji,
                    style: const TextStyle(fontSize: 22),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Panduan Tahap ${step.stepNumber}'.toUpperCase(),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: step.color,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          step.title,
                          style: AppTextStyles.labelLarge.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.visible,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              // Dynamic Content Builder for Rich Text Instructions
              step.contentBuilder(context),

              // Info fase & tanggal
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: step.color.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.calendar_today_rounded, size: 13, color: step.color),
                      const SizedBox(width: 6),
                      Text(
                        'Dimulai: ${_formatDate(stage.mulai)}',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: step.color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
