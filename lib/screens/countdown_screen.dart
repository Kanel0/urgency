import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/danger_type.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../utils/routes.dart';
import '../widgets/app_button.dart';
import '../widgets/brand_wordmark.dart';
import '../widgets/status_chip.dart';
import 'alert_detail_screen.dart';

class CountdownScreen extends StatefulWidget {
  const CountdownScreen({super.key, required this.type});

  final DangerType type;

  @override
  State<CountdownScreen> createState() => _CountdownScreenState();
}

class _CountdownScreenState extends State<CountdownScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  );

  int _lastSecond = 5;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _controller
      ..addListener(_onTick)
      ..addStatusListener(_onStatus)
      ..forward();
    HapticFeedback.mediumImpact();
  }

  void _onTick() {
    if (!mounted) return;
    final remaining = (5 * (1 - _controller.value)).ceil().clamp(1, 5);
    if (remaining != _lastSecond) {
      _lastSecond = remaining;
      HapticFeedback.selectionClick();
      setState(() {});
    }
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) _send();
  }

  void _send() {
    if (_sending || !mounted) return;
    _sending = true;
    final state = context.read<AppState>();
    final alert = state.createAlert(widget.type);
    HapticFeedback.heavyImpact();
    Navigator.of(context).pushReplacement(
      fadeScaleRoute(AlertDetailScreen(alertId: alert.id)),
    );
  }

  void _cancel() {
    _controller.stop();
    HapticFeedback.lightImpact();
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final l10n = state.l10n;
    final reduce =
        state.reduceMotion || MediaQuery.of(context).disableAnimations;
    final ringSize =
        (MediaQuery.of(context).size.height * 0.32).clamp(190.0, 260.0);

    return Scaffold(
      backgroundColor: AppColors.fond,
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.15),
                  radius: 0.95,
                  colors: [
                    AppColors.accent.withValues(alpha: 0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 20),
              child: Column(
                children: [
                  Row(
                    children: [
                      const BrandWordmark(compact: true),
                      const Spacer(),
                      StatusChip(
                        label: widget.type.label(l10n),
                        color: widget.type.priority.color,
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    l10n.t('countdown_title'),
                    style: AppTypography.body(
                      15,
                      color: AppColors.texte2,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 20),
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) {
                      final progress = 1 - _controller.value;
                      return SizedBox(
                        width: ringSize,
                        height: ringSize,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CustomPaint(
                              size: Size.square(ringSize),
                              painter: _CountdownRingPainter(
                                progress: progress,
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AnimatedSwitcher(
                                  duration: reduce
                                      ? Duration.zero
                                      : const Duration(milliseconds: 220),
                                  transitionBuilder: (child, animation) {
                                    return FadeTransition(
                                      opacity: animation,
                                      child: ScaleTransition(
                                        scale: Tween<double>(
                                          begin: 0.82,
                                          end: 1,
                                        ).animate(animation),
                                        child: child,
                                      ),
                                    );
                                  },
                                  child: Text(
                                    '$_lastSecond',
                                    key: ValueKey(_lastSecond),
                                    style: AppTypography.display(
                                      ringSize * 0.38,
                                      height: 1,
                                      color: AppColors.texte,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  l10n.t('countdown_unit'),
                                  style: AppTypography.body(
                                    13,
                                    color: AppColors.texte3,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const Spacer(),
                  Text(
                    l10n.t('countdown_hint'),
                    textAlign: TextAlign.center,
                    style: AppTypography.body(13, color: AppColors.texte3),
                  ),
                  const SizedBox(height: 16),
                  AppButton(
                    label: l10n.t('cancel'),
                    icon: Icons.close_rounded,
                    variant: AppButtonVariant.danger,
                    expand: true,
                    onPressed: _cancel,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CountdownRingPainter extends CustomPainter {
  _CountdownRingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 6;
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..color = AppColors.surface3;
    canvas.drawCircle(center, radius, track);
    if (progress <= 0) return;
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..color = AppColors.accent;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(covariant _CountdownRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
