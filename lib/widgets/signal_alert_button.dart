import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class SignalAlertButton extends StatefulWidget {
  const SignalAlertButton({
    super.key,
    required this.label,
    required this.semanticsLabel,
    required this.discreet,
    required this.animate,
    required this.onTap,
    required this.onHold,
  });

  final String label;
  final String semanticsLabel;
  final bool discreet;
  final bool animate;
  final VoidCallback onTap;
  final VoidCallback onHold;

  @override
  State<SignalAlertButton> createState() => _SignalAlertButtonState();
}

class _SignalAlertButtonState extends State<SignalAlertButton>
    with TickerProviderStateMixin {
  late final AnimationController _rings = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
  );
  late final AnimationController _hold = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  bool _pressed = false;
  bool _triggered = false;

  @override
  void initState() {
    super.initState();
    if (widget.animate) _rings.repeat();
    _hold.addStatusListener(_onHoldStatus);
  }

  void _onHoldStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      if (!_triggered) {
        _triggered = true;
        HapticFeedback.heavyImpact();
        widget.onHold();
      }
    } else if (status == AnimationStatus.dismissed) {
      _triggered = false;
    }
  }

  @override
  void didUpdateWidget(covariant SignalAlertButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_rings.isAnimating) {
      _rings.repeat();
    } else if (!widget.animate && _rings.isAnimating) {
      _rings.stop();
    }
  }

  @override
  void dispose() {
    _rings.dispose();
    _hold.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (widget.discreet) return;
    HapticFeedback.mediumImpact();
    widget.onTap();
  }

  void _handleHoldSemantics() {
    if (!widget.discreet) return;
    HapticFeedback.heavyImpact();
    widget.onHold();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.maxWidth.clamp(210.0, 320.0).toDouble();
        final faceSize = size * 0.6;
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (widget.animate)
                AnimatedBuilder(
                  animation: _rings,
                  builder: (context, _) => CustomPaint(
                    size: Size.square(size),
                    painter: _SignalRingsPainter(
                      progress: _rings.value,
                      color: AppColors.accent,
                    ),
                  ),
                )
              else
                CustomPaint(
                  size: Size.square(size),
                  painter: _SignalRingsPainter(
                    progress: 0.35,
                    color: AppColors.accent,
                  ),
                ),
              if (widget.discreet)
                AnimatedBuilder(
                  animation: _hold,
                  builder: (context, _) => CustomPaint(
                    size: Size.square(size),
                    painter: _HoldRingPainter(
                      progress: _hold.value,
                      color: AppColors.accent,
                    ),
                  ),
                ),
              Semantics(
                button: true,
                label: widget.semanticsLabel,
                onTap: widget.discreet ? null : _handleTap,
                onLongPress: widget.discreet ? _handleHoldSemantics : null,
                child: ExcludeSemantics(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (_) {
                      setState(() => _pressed = true);
                      if (widget.discreet) _hold.forward(from: 0);
                    },
                    onTapUp: (_) {
                      setState(() => _pressed = false);
                      if (widget.discreet && _hold.value < 1) {
                        _hold.reverse();
                      }
                    },
                    onTapCancel: () {
                      setState(() => _pressed = false);
                      if (widget.discreet) _hold.reverse();
                    },
                    onTap: widget.discreet ? null : _handleTap,
                    child: AnimatedScale(
                      scale: _pressed ? 0.965 : 1,
                      duration: const Duration(milliseconds: 140),
                      curve: Curves.easeOutCubic,
                      child: Container(
                        width: faceSize,
                        height: faceSize,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.accent,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.14),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.accent.withValues(alpha: 0.32),
                              blurRadius: 44,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.wifi_tethering_rounded,
                              size: faceSize * 0.2,
                              color: AppColors.encre,
                            ),
                            SizedBox(height: faceSize * 0.035),
                            Text(
                              widget.label,
                              style: AppTypography.display(
                                faceSize * 0.155,
                                color: AppColors.encre,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SignalRingsPainter extends CustomPainter {
  _SignalRingsPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final base = size.width * 0.31;
    final maxRadius = size.width * 0.5;
    for (var index = 0; index < 3; index++) {
      final phase = (progress + index / 3) % 1.0;
      final radius = base + (maxRadius - base) * phase;
      final opacity = (1 - phase) * 0.38;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = color.withValues(alpha: opacity);
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SignalRingsPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

class _HoldRingPainter extends CustomPainter {
  _HoldRingPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width * 0.335;
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = AppColors.surface3;
    canvas.drawCircle(center, radius, track);
    if (progress <= 0) return;
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(covariant _HoldRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
