import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static ThemeData get dark {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.accent,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppColors.accent,
      onPrimary: AppColors.encre,
      secondary: AppColors.succes,
      onSecondary: AppColors.encre,
      surface: AppColors.surface,
      onSurface: AppColors.texte,
      surfaceContainerHighest: AppColors.surface2,
      onSurfaceVariant: AppColors.texte2,
      error: AppColors.critiqueFill,
      onError: Colors.white,
      outline: AppColors.ligneForte,
      outlineVariant: AppColors.ligne,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.fond,
      canvasColor: AppColors.fond,
      textTheme: AppTypography.textTheme(),
      splashFactory: InkRipple.splashFactory,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }

  static InputDecoration input({
    required String label,
    String? hint,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? helper,
    String? errorText,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      helperText: helper,
      errorText: errorText,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppColors.surface2,
      labelStyle: AppTypography.body(14, color: AppColors.texte2),
      hintStyle: AppTypography.body(14, color: AppColors.texte3),
      helperStyle: AppTypography.body(12, color: AppColors.texte3),
      prefixIconColor: AppColors.texte3,
      suffixIconColor: AppColors.texte2,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.ligne),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.ligne),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.accent, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.critiqueFill),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.critiqueFill, width: 1.6),
      ),
    );
  }
}
