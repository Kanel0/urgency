import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import '../models/danger_type.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class DangerTypeSelector extends StatelessWidget {
  const DangerTypeSelector({
    super.key,
    required this.selected,
    required this.onChanged,
    required this.l10n,
  });

  final DangerType selected;
  final ValueChanged<DangerType> onChanged;
  final L10n l10n;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          for (final type in DangerType.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _TypeChip(
                type: type,
                label: type.label(l10n),
                selected: type == selected,
                onTap: () => onChanged(type),
              ),
            ),
        ],
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({
    required this.type,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final DangerType type;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final active = selected;
    return Semantics(
      button: true,
      selected: active,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: active ? AppColors.accent : AppColors.surface2,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: active ? AppColors.accent : AppColors.ligne,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                type.icon,
                size: 17,
                color: active ? AppColors.encre : type.priority.color,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: AppTypography.body(
                  13,
                  weight: FontWeight.w600,
                  color: active ? AppColors.encre : AppColors.texte2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
