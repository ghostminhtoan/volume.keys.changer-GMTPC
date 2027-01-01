import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.borderRadius = 18,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

class GradientSwitch extends StatelessWidget {
  const GradientSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.usePurpleGradient = false,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool usePurpleGradient;

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    final gradient = usePurpleGradient
        ? AppColors.activeSwitchPurpleGradient
        : AppColors.activeSwitchGradient;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? () => onChanged!(!value) : null,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 180),
        opacity: enabled ? 1 : 0.45,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          width: 52,
          height: 30,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: value ? gradient : null,
            color: value ? null : const Color(0xFF283244),
            border: Border.all(
              color: value ? const Color(0x5522D3EE) : const Color(0x22FFFFFF),
            ),
            boxShadow: value
                ? [
                    BoxShadow(
                      color: (usePurpleGradient
                              ? AppColors.violet
                              : AppColors.cyan)
                          .withValues(alpha: 0.35),
                      blurRadius: 12,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 22,
              height: 22,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x40000000),
                    blurRadius: 4,
                    offset: Offset(0, 1),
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

class AppLogoMark extends StatelessWidget {
  const AppLogoMark({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _AppLogoPainter(),
    );
  }
}

class _AppLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final shader = const LinearGradient(
      colors: [AppColors.cyan, AppColors.violet],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ).createShader(Offset.zero & size);

    final strokePaint = Paint()
      ..shader = shader
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.14
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(w * 0.2, h * 0.16)
      ..lineTo(w * 0.56, h * 0.16)
      ..quadraticBezierTo(w * 0.66, h * 0.16, w * 0.66, h * 0.28)
      ..lineTo(w * 0.66, h * 0.84);
    canvas.drawPath(path, strokePaint);

    // Subtle side dots echoing reference logo
    final dotPaint = Paint()..color = const Color(0xCC94A3B8);
    final dotX = w * 0.88;
    for (var i = 0; i < 4; i++) {
      final y = h * (0.28 + i * 0.16);
      canvas.drawCircle(Offset(dotX, y), w * 0.048, dotPaint);
    }

    // Inner small dash representing volume indicator
    final barPaint = Paint()
      ..color = AppColors.cyan
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.24, h * 0.44, w * 0.24, h * 0.11),
        Radius.circular(w * 0.06),
      ),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class VibrationWaveGraphic extends StatelessWidget {
  const VibrationWaveGraphic({super.key, required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(52, 22),
      painter: _WavePainter(active: active),
    );
  }
}

class _WavePainter extends CustomPainter {
  const _WavePainter({required this.active});

  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    if (active) {
      paint.shader = const LinearGradient(
        colors: [AppColors.cyan, AppColors.violet],
      ).createShader(Offset.zero & size);
    } else {
      paint.color = const Color(0x4494A3B8);
    }

    final midY = size.height / 2;
    final path = Path()..moveTo(0, midY);
    const steps = 26;
    for (var i = 1; i <= steps; i++) {
      final x = size.width * (i / steps);
      final t = i / steps;
      final env = (t < 0.5 ? t * 2 : (1 - t) * 2).clamp(0.0, 1.0);
      final y = midY + (i.isEven ? -1 : 1) * (size.height * 0.42) * env;
      path.lineTo(x, y);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) =>
      oldDelegate.active != active;
}

class GradientSliderTrackShape extends SliderTrackShape {
  const GradientSliderTrackShape({this.enabled = true});

  final bool enabled;

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final trackHeight = sliderTheme.trackHeight ?? 6;
    final trackLeft = offset.dx + 10;
    final trackTop =
        offset.dy + (parentBox.size.height - trackHeight) / 2;
    final trackWidth = (parentBox.size.width - 20).clamp(0.0, double.infinity);
    return Rect.fromLTWH(trackLeft, trackTop, trackWidth, trackHeight);
  }

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isEnabled = false,
    bool isDiscrete = false,
    required TextDirection textDirection,
  }) {
    final rect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
    );
    final radius = Radius.circular(rect.height / 2);

    // Inactive track
    final inactivePaint = Paint()..color = const Color(0xFF283244);
    context.canvas.drawRRect(
      RRect.fromRectAndRadius(rect, radius),
      inactivePaint,
    );

    // Active gradient track
    final activeWidth = (thumbCenter.dx - rect.left).clamp(0.0, rect.width);
    if (activeWidth <= 0) return;
    final activeRect =
        Rect.fromLTWH(rect.left, rect.top, activeWidth, rect.height);
    final activePaint = Paint()
      ..shader = LinearGradient(
        colors: enabled
            ? const [AppColors.cyan, AppColors.violet]
            : const [Color(0xFF475569), Color(0xFF475569)],
      ).createShader(rect);
    context.canvas.drawRRect(
      RRect.fromRectAndRadius(activeRect, radius),
      activePaint,
    );
  }
}
