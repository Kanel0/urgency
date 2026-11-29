import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/strings.dart';
import '../models/alert.dart';
import '../models/danger_type.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../utils/format.dart';
import '../utils/status_color.dart';
import '../widgets/app_button.dart';
import '../widgets/app_snack_bar.dart';
import '../widgets/pin_dialog.dart';
import '../widgets/round_back_button.dart';
import '../widgets/status_chip.dart';

class AlertDetailScreen extends StatelessWidget {
  const AlertDetailScreen({super.key, required this.alertId});

  final String alertId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final l10n = state.l10n;
    final reduce =
        state.reduceMotion || MediaQuery.of(context).disableAnimations;
    final alert = state.alertById(alertId);

    if (alert == null) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Text(l10n.t('error'), style: AppTypography.body(14)),
          ),
        ),
      );
    }

    final statusColor = alertStatusColor(alert.status);

    return Scaffold(
      backgroundColor: AppColors.fond,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
              child: Row(
                children: [
                  const RoundBackButton(),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${l10n.t('nav_alert')} · ${alert.id}',
                      style: AppTypography.body(
                        13.5,
                        weight: FontWeight.w600,
                        color: AppColors.texte2,
                      ),
                    ),
                  ),
                  StatusChip(
                    label: l10n.t('demo_badge'),
                    color: AppColors.texte3,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                children: [
                  _StatusHero(
                    alert: alert,
                    l10n: l10n,
                    statusColor: statusColor,
                    reduce: reduce,
                  ),
                  if (alert.status == AlertStatus.queued) ...[
                    const SizedBox(height: 14),
                    _QueuedCard(alert: alert, state: state, l10n: l10n),
                  ],
                  const SizedBox(height: 16),
                  _DetailCard(
                    title: l10n.t('position'),
                    icon: Icons.place_outlined,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          formatCoordinates(alert.latitude, alert.longitude),
                          style: AppTypography.mono(
                            16.5,
                            color: AppColors.texte,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            _Meta(
                              label: l10n.t('accuracy'),
                              value: formatAccuracy(alert.accuracy),
                            ),
                            const SizedBox(width: 18),
                            _Meta(
                              label: l10n.t('updates'),
                              value: '${alert.updates.length}',
                            ),
                          ],
                        ),
                        if (alert.address?.isNotEmpty ?? false) ...[
                          const SizedBox(height: 12),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                size: 14,
                                color: AppColors.texte3,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  alert.address!,
                                  style: AppTypography.body(
                                    13,
                                    color: AppColors.texte2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                        if (alert.status.isActive) ...[
                          const SizedBox(height: 14),
                          AppButton(
                            label: l10n.t('refresh_position'),
                            icon: Icons.my_location_rounded,
                            variant: AppButtonVariant.surface,
                            onPressed: () async {
                              await state.refreshPosition(alert.id);
                              if (context.mounted) {
                                showAppSnackBar(
                                  context,
                                  l10n.t('update_simulated'),
                                );
                              }
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                  _DetailCard(
                    title: l10n.t('messages'),
                    icon: Icons.sms_outlined,
                    child: alert.sms.isEmpty
                        ? Text(
                            l10n.t('alert_sending'),
                            style: AppTypography.body(
                              13,
                              color: AppColors.texte3,
                            ),
                          )
                        : Column(
                            children: [
                              for (final event in alert.sms)
                                _MessageRow(event: event, l10n: l10n),
                            ],
                          ),
                  ),
                  if (alert.status.isActive) ...[
                    AppButton(
                      label: l10n.t('call_police'),
                      icon: Icons.call_rounded,
                      variant: AppButtonVariant.accent,
                      expand: true,
                      onPressed: () =>
                          showAppSnackBar(context, l10n.t('call_simulated')),
                    ),
                    const SizedBox(height: 10),
                    AppButton(
                      label: l10n.t('cancel_alert'),
                      icon: Icons.cancel_outlined,
                      variant: AppButtonVariant.danger,
                      expand: true,
                      onPressed: () => _confirmCancel(
                        context,
                        state,
                        l10n,
                        alert,
                      ),
                    ),
                  ] else ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface2,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.ligne),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            size: 18,
                            color: AppColors.texte3,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.t('alert_cancelled'),
                              style: AppTypography.body(
                                13.5,
                                color: AppColors.texte2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    AppButton(
                      label: l10n.t('back_home'),
                      icon: Icons.arrow_back_rounded,
                      variant: AppButtonVariant.surface,
                      expand: true,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Center(
                    child: Text(
                      l10n.t('simulated_note'),
                      style: AppTypography.body(11, color: AppColors.texte3),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmCancel(
    BuildContext context,
    AppState state,
    L10n l10n,
    Alert alert,
  ) async {
    final confirmed = await showPinDialog(
      context,
      l10n: l10n,
      validate: (pin) => pin == state.profile.pin,
    );
    if (!confirmed || !context.mounted) return;
    state.cancelAlert(alert.id, state.profile.pin);
    showAppSnackBar(context, l10n.t('alert_cancelled_toast'));
  }
}

class _StatusHero extends StatelessWidget {
  const _StatusHero({
    required this.alert,
    required this.l10n,
    required this.statusColor,
    required this.reduce,
  });

  final Alert alert;
  final L10n l10n;
  final Color statusColor;
  final bool reduce;

  @override
  Widget build(BuildContext context) {
    final priorityColor = alert.type.priority.color;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.ligne),
      ),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: priorityColor.withValues(alpha: 0.12),
              border: Border.all(color: priorityColor.withValues(alpha: 0.3)),
            ),
            child: Icon(alert.type.icon, size: 29, color: priorityColor),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusChip(
                  label: l10n.t(alert.status.labelKey),
                  color: statusColor,
                  pulse: alert.status.isActive,
                  animate: !reduce,
                ),
                const SizedBox(height: 8),
                Text(
                  alert.type.label(l10n),
                  style: AppTypography.display(23, height: 1.05),
                ),
                const SizedBox(height: 4),
                Text(
                  '${formatDateTime(alert.createdAt)} · ${alert.id}',
                  style: AppTypography.mono(11.5, color: AppColors.texte3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QueuedCard extends StatelessWidget {
  const _QueuedCard({
    required this.alert,
    required this.state,
    required this.l10n,
  });

  final Alert alert;
  final AppState state;
  final L10n l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 18,
                color: AppColors.accent,
              ),
              const SizedBox(width: 8),
              Text(
                l10n.t('alert_queued'),
                style: AppTypography.body(
                  14,
                  weight: FontWeight.w600,
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.t('queued_body'),
            style: AppTypography.body(
              13,
              color: AppColors.texte2,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          AppButton(
            label: l10n.t('retry'),
            icon: Icons.refresh_rounded,
            variant: AppButtonVariant.surface,
            onPressed: () => state.retryAlert(alert.id),
          ),
        ],
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.ligne),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppColors.texte3),
              const SizedBox(width: 8),
              Text(
                title,
                style: AppTypography.body(
                  12.5,
                  weight: FontWeight.w600,
                  color: AppColors.texte3,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.body(10.5, color: AppColors.texte3),
        ),
        const SizedBox(height: 2),
        Text(value, style: AppTypography.mono(13, color: AppColors.texte2)),
      ],
    );
  }
}

class _MessageRow extends StatelessWidget {
  const _MessageRow({required this.event, required this.l10n});

  final SmsEvent event;
  final L10n l10n;

  @override
  Widget build(BuildContext context) {
    final outgoing = event.direction == SmsDirection.outgoing;
    final color = switch (event.status) {
      SmsStatus.queued => AppColors.accent,
      SmsStatus.failed => AppColors.critique,
      SmsStatus.received => AppColors.succes,
      SmsStatus.sent => AppColors.normal,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.12),
              border: Border.all(color: color.withValues(alpha: 0.3)),
            ),
            child: Icon(
              outgoing
                  ? Icons.north_east_rounded
                  : Icons.south_west_rounded,
              size: 15,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.text,
                  style: outgoing
                      ? AppTypography.mono(
                          11.5,
                          color: AppColors.texte2,
                          letterSpacing: 0.1,
                        )
                      : AppTypography.body(
                          12.5,
                          color: AppColors.texte,
                          height: 1.45,
                        ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Text(
                      formatDateTime(event.time),
                      style: AppTypography.body(
                        10.5,
                        color: AppColors.texte3,
                      ),
                    ),
                    if (event.status == SmsStatus.queued) ...[
                      const SizedBox(width: 8),
                      Text(
                        l10n.t('status_queued'),
                        style: AppTypography.body(
                          10.5,
                          weight: FontWeight.w600,
                          color: AppColors.accent,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
