import 'package:material_ui/material_ui.dart';

import '../models/alert.dart';
import '../theme/app_colors.dart';

Color alertStatusColor(AlertStatus status) => switch (status) {
  AlertStatus.sending => AppColors.accent,
  AlertStatus.queued => AppColors.accent,
  AlertStatus.sent => AppColors.normal,
  AlertStatus.acknowledged => AppColors.succes,
  AlertStatus.inProgress => AppColors.succes,
  AlertStatus.cancelled => AppColors.texte3,
};
