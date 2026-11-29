import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class BrandWordmark extends StatelessWidget {
  const BrandWordmark({super.key, this.subtitle, this.compact = false});

  final String? subtitle;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final markSize = compact ? 34.0 : 42.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: markSize,
          height: markSize,
          decoration: BoxDecoration(
            color: AppColors.accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(compact ? 10 : 12),
            border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
          ),
          child: Icon(
            Icons.wifi_tethering_rounded,
            size: compact ? 19 : 23,
            color: AppColors.accent,
          ),
        ),
        const SizedBox(width: 11),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'SIGNAL',
              style: AppTypography.display(
                compact ? 16 : 19,
                letterSpacing: 2.6,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 2),
              Text(
                subtitle!,
                style: AppTypography.body(11, color: AppColors.texte3),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
