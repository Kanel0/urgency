import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

enum AppButtonVariant { accent, surface, ghost, danger }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.variant = AppButtonVariant.surface,
    this.expand = false,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonVariant variant;
  final bool expand;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final style = _styleFor(variant);
    final radius = BorderRadius.circular(14);

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: Opacity(
        opacity: enabled ? 1 : 0.5,
        child: Material(
          color: style.background,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: style.border == null
                ? BorderSide.none
                : BorderSide(color: style.border!),
          ),
          child: InkWell(
            onTap: enabled ? onPressed : null,
            borderRadius: radius,
            splashColor: style.foreground.withValues(alpha: 0.12),
            highlightColor: style.foreground.withValues(alpha: 0.06),
            child: Container(
              constraints: const BoxConstraints(minHeight: 54),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (loading)
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: style.foreground,
                      ),
                    )
                  else if (icon != null)
                    Icon(icon, size: 20, color: style.foreground),
                  if ((loading || icon != null) && label.isNotEmpty)
                    const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: AppTypography.body(
                        15,
                        weight: FontWeight.w600,
                        color: style.foreground,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  _VariantStyle _styleFor(AppButtonVariant variant) {
    return switch (variant) {
      AppButtonVariant.accent => const _VariantStyle(
        AppColors.accent,
        AppColors.encre,
        null,
      ),
      AppButtonVariant.surface => const _VariantStyle(
        AppColors.surface2,
        AppColors.texte,
        AppColors.ligne,
      ),
      AppButtonVariant.ghost => const _VariantStyle(
        Colors.transparent,
        AppColors.texte2,
        AppColors.ligne,
      ),
      AppButtonVariant.danger => _VariantStyle(
        AppColors.critiqueFill.withValues(alpha: 0.12),
        AppColors.critique,
        AppColors.critiqueFill.withValues(alpha: 0.45),
      ),
    };
  }
}

class _VariantStyle {
  const _VariantStyle(this.background, this.foreground, this.border);

  final Color background;
  final Color foreground;
  final Color? border;
}
