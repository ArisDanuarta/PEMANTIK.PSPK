import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

/// Indikator titik berdenyut (pulse animation) — ditampilkan di atas ikon
/// tab "Sesi Ujian" saat server lokal sedang aktif.
///
/// Gunakan sebagai [Badge] overlay di atas ikon tab:
/// ```dart
/// Stack(
///   children: [
///     Icon(Icons.wifi_tethering),
///     if (isServerAktif) const PulsingServerDot(),
///   ],
/// )
/// ```
class PulsingServerDot extends StatefulWidget {
  final Color? color;

  const PulsingServerDot({super.key, this.color});

  @override
  State<PulsingServerDot> createState() => _PulsingServerDotState();
}

class _PulsingServerDotState extends State<PulsingServerDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _opacityAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _scaleAnim = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _opacityAnim = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dotColor = widget.color ?? AppColors.serverAktif;
    return Positioned(
      top: 0,
      right: 0,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) => Transform.scale(
          scale: _scaleAnim.value,
          child: Opacity(
            opacity: _opacityAnim.value,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: dotColor.withValues(alpha: 0.5),
                    blurRadius: 4,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
