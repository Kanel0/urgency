import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import '../theme/app_colors.dart';

enum DangerType { agression, cambriolage, violenceConjugale, accident, autre }

enum DangerPriority { critique, eleve, normal }

extension DangerPriorityX on DangerPriority {
  Color get color => switch (this) {
    DangerPriority.critique => AppColors.critique,
    DangerPriority.eleve => AppColors.eleve,
    DangerPriority.normal => AppColors.normal,
  };

  String get labelKey => switch (this) {
    DangerPriority.critique => 'priority_critique',
    DangerPriority.eleve => 'priority_eleve',
    DangerPriority.normal => 'priority_normal',
  };
}

extension DangerTypeX on DangerType {
  String get labelKey => switch (this) {
    DangerType.agression => 'danger_agression',
    DangerType.cambriolage => 'danger_cambriolage',
    DangerType.violenceConjugale => 'danger_violence',
    DangerType.accident => 'danger_accident',
    DangerType.autre => 'danger_autre',
  };

  String get smsCode => switch (this) {
    DangerType.agression => 'AGR',
    DangerType.cambriolage => 'CAM',
    DangerType.violenceConjugale => 'VIO',
    DangerType.accident => 'ACC',
    DangerType.autre => 'AUT',
  };

  DangerPriority get priority => switch (this) {
    DangerType.agression => DangerPriority.critique,
    DangerType.violenceConjugale => DangerPriority.critique,
    DangerType.cambriolage => DangerPriority.eleve,
    DangerType.accident => DangerPriority.normal,
    DangerType.autre => DangerPriority.normal,
  };

  IconData get icon => switch (this) {
    DangerType.agression => Icons.personal_injury_outlined,
    DangerType.cambriolage => Icons.lock_open_rounded,
    DangerType.violenceConjugale => Icons.heart_broken_outlined,
    DangerType.accident => Icons.car_crash_outlined,
    DangerType.autre => Icons.more_horiz_rounded,
  };

  String label(L10n l10n) => l10n.t(labelKey);
}
