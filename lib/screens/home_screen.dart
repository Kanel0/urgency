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
import '../widgets/brand_wordmark.dart';
import '../widgets/danger_type_selector.dart';
import '../widgets/signal_alert_button.dart';
import '../widgets/status_chip.dart';
import 'alert_detail_screen.dart';
import 'countdown_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DangerType _selected = DangerType.agression;

  void _startCountdown() {
    Navigator.of(context).push(
      fadeScaleRoute(CountdownScreen(type: _selected)),
    );
  }

  void _sendDiscreet() {
    final state = context.read<AppState>();
    final alert = state.createAlert(_selected);
    Navigator.of(context).push(
      fadeScaleRoute(AlertDetailScreen(alertId: alert.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final l10n = state.l10n;
    final reduce =
        state.reduceMotion || MediaQuery.of(context).disableAnimations;
    final current = state.currentAlert;

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Row(
              children: [
                const BrandWordmark(compact: true),
                const Spacer(),
                StatusChip(
                  label: l10n.t('demo_badge'),
                  color: AppColors.texte3,
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(top: 10, bottom: 16),
              child: Column(
                children: [
                  if (current != null && current.status.isActive)
                    _ActiveBanner(alert: current, l10n: l10n, reduce: reduce),
                  const SizedBox(height: 16),
                  Text(
                    l10n.t('home_kicker'),
                    style: AppTypography.body(
                      13,
                      color: AppColors.texte2,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SignalAlertButton(
                    label: l10n.t('alert_action'),
                    semanticsLabel: l10n.t('tap_hint'),
                    discreet: state.discreetMode,
                    animate: !reduce,
                    onTap: _startCountdown,
                    onHold: _sendDiscreet,
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      state.discreetMode
                          ? l10n.t('hold_hint')
                          : l10n.t('tap_hint'),
                      textAlign: TextAlign.center,
                      style: AppTypography.body(13, color: AppColors.texte3),
                    ),
                  ),
                  const SizedBox(height: 26),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.t('danger_type'),
                        style: AppTypography.body(
                          13,
                          weight: FontWeight.w600,
                          color: AppColors.texte2,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  DangerTypeSelector(
                    selected: _selected,
                    onChanged: (value) => setState(() => _selected = value),
                    l10n: l10n,
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
            child: _StatusStrip(state: state, l10n: l10n),
          ),
        ],
      ),
    );
  }
}

class _ActiveBanner extends StatelessWidget {
  const _ActiveBanner({
    required this.alert,
    required this.l10n,
    required this.reduce,
  });

  final Alert alert;
  final L10n l10n;
  final bool reduce;

  @override
  Widget build(BuildContext context) {
    final color = alertStatusColor(alert.status);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Material(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.of(context).push(
            fadeScaleRoute(AlertDetailScreen(alertId: alert.id)),
          ),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.ligne),
            ),
            child: Row(
              children: [
                PulsingDot(color: color, animate: !reduce),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${l10n.t('nav_alert')} · '
                        '${alert.type.label(l10n)}',
                        style: AppTypography.body(
                          13.5,
                          weight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${l10n.t(alert.status.labelKey)} · '
                        '${formatClock(alert.createdAt)}',
                        style: AppTypography.body(12, color: color),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.texte3,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusStrip extends StatelessWidget {
  const _StatusStrip({required this.state, required this.l10n});

  final AppState state;
  final L10n l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.ligne),
      ),
      child: Row(
        children: [
          Expanded(
            child: _StatCell(
              icon: Icons.gps_fixed_rounded,
              label: l10n.t('gps'),
              value: l10n.t('status_ready'),
              color: AppColors.succes,
            ),
          ),
          _divider(),
          Expanded(
            child: _StatCell(
              icon: Icons.signal_cellular_alt_rounded,
              label: l10n.t('network'),
              value: state.networkAvailable
                  ? l10n.t('network_ok')
                  : l10n.t('network_off'),
              color: state.networkAvailable
                  ? AppColors.succes
                  : AppColors.critique,
            ),
          ),
          _divider(),
          Expanded(
            child: _StatCell(
              icon: Icons.people_alt_outlined,
              label: l10n.t('contacts_short'),
              value: '${state.contacts.length}',
              color: AppColors.accent,
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() =>
      Container(width: 1, height: 34, color: AppColors.ligne);
}

class _StatCell extends StatelessWidget {
  const _StatCell({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13, color: color),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(
                    10.5,
                    weight: FontWeight.w600,
                    color: AppColors.texte3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.mono(12, color: AppColors.texte),
          ),
        ],
      ),
    );
  }
}
