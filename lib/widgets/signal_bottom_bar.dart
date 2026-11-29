import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class SignalBottomBar extends StatelessWidget {
  const SignalBottomBar({
    super.key,
    required this.index,
    required this.onChanged,
    required this.l10n,
  });

  final int index;
  final ValueChanged<int> onChanged;
  final L10n l10n;

  @override
  Widget build(BuildContext context) {
    final items = [
      (icon: Icons.wifi_tethering_rounded, label: l10n.t('nav_alert')),
      (icon: Icons.history_rounded, label: l10n.t('history_title')),
      (icon: Icons.tune_rounded, label: l10n.t('settings_title')),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.ligne)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: _BarItem(
                    icon: items[i].icon,
                    label: items[i].label,
                    selected: i == index,
                    onTap: () => onChanged(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarItem extends StatelessWidget {
  const _BarItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.surface3 : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 20,
                color: selected ? AppColors.accent : AppColors.texte3,
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body(
                  10.5,
                  weight: FontWeight.w600,
                  color: selected ? AppColors.texte : AppColors.texte3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
