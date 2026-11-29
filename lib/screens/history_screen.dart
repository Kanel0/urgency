import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/strings.dart';
import '../models/alert.dart';
import '../models/danger_type.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../utils/format.dart';
import '../utils/routes.dart';
import '../utils/status_color.dart';
import '../widgets/status_chip.dart';
import 'alert_detail_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final l10n = state.l10n;
    final alerts = state.historyAlerts;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
            child: Row(
              children: [
                Text(
                  l10n.t('history_title'),
                  style: AppTypography.display(28),
                ),
                const Spacer(),
                if (alerts.isNotEmpty)
                  StatusChip(
                    label: '${alerts.length}',
                    color: AppColors.texte3,
                  ),
              ],
            ),
          ),
          Expanded(
            child: alerts.isEmpty
                ? _EmptyHistory(l10n: l10n)
                : ListView.separated(
                    padding: const EdgeInsets.only(bottom: 24),
                    itemCount: alerts.length,
                    separatorBuilder: (context, index) => const Divider(
                      color: AppColors.ligne,
                      height: 1,
                      indent: 20,
                      endIndent: 20,
                    ),
                    itemBuilder: (context, index) {
                      final alert = alerts[index];
                      return _HistoryRow(
                        alert: alert,
                        l10n: l10n,
                        onTap: () => Navigator.of(context).push(
                          fadeScaleRoute(
                            AlertDetailScreen(alertId: alert.id),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({
    required this.alert,
    required this.l10n,
    required this.onTap,
  });

  final Alert alert;
  final L10n l10n;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final priorityColor = alert.type.priority.color;
    final statusColor = alertStatusColor(alert.status);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 3,
              height: 42,
              decoration: BoxDecoration(
                color: priorityColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surface2,
                border: Border.all(color: AppColors.ligne),
              ),
              child: Icon(alert.type.icon, size: 19, color: priorityColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    alert.type.label(l10n),
                    style: AppTypography.body(
                      14.5,
                      weight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${formatDateTime(alert.createdAt)}'
                    '${alert.address == null || alert.address!.isEmpty ? '' : ' · ${alert.address}'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body(
                      12,
                      color: AppColors.texte3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                StatusChip(
                  label: l10n.t(alert.status.labelKey),
                  color: statusColor,
                ),
                const SizedBox(height: 4),
                Text(
                  alert.id,
                  style: AppTypography.mono(10.5, color: AppColors.texte3),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory({required this.l10n});

  final L10n l10n;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surface2,
                border: Border.all(color: AppColors.ligne),
              ),
              child: const Icon(
                Icons.history_toggle_off_rounded,
                size: 32,
                color: AppColors.texte3,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.t('history_empty'),
              textAlign: TextAlign.center,
              style: AppTypography.display(22),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.t('history_empty_body'),
              textAlign: TextAlign.center,
              style: AppTypography.body(
                14,
                color: AppColors.texte2,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
