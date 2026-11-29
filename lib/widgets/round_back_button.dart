import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class RoundBackButton extends StatelessWidget {
  const RoundBackButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
      icon: const Icon(Icons.arrow_back_rounded),
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.surface2,
        foregroundColor: AppColors.texte,
        minimumSize: const Size(44, 44),
        shape: const CircleBorder(
          side: BorderSide(color: AppColors.ligne),
        ),
      ),
    );
  }
}
