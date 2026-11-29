import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../widgets/app_button.dart';
import '../../widgets/brand_wordmark.dart';
import '../../widgets/language_toggle.dart';
import '../home_shell.dart';
import 'phone_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final l10n = state.l10n;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          BrandWordmark(subtitle: l10n.t('tagline')),
                          LanguageToggle(
                            language: state.language,
                            onChanged: (value) => state.setLanguage(value),
                          ),
                        ],
                      ),
                      const Spacer(),
                      const _Emblem(),
                      const SizedBox(height: 34),
                      Text(
                        l10n.t('welcome_title'),
                        style: AppTypography.display(
                          40,
                          height: 1.02,
                          letterSpacing: -1,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        l10n.t('welcome_body'),
                        style: AppTypography.body(
                          15,
                          color: AppColors.texte2,
                          height: 1.55,
                        ),
                      ),
                      const Spacer(),
                      AppButton(
                        label: l10n.t('start'),
                        icon: Icons.arrow_forward_rounded,
                        variant: AppButtonVariant.accent,
                        expand: true,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const PhoneScreen(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      AppButton(
                        label: l10n.t('explore_demo'),
                        variant: AppButtonVariant.ghost,
                        expand: true,
                        onPressed: () async {
                          await state.seedDemoProfile();
                          if (!context.mounted) return;
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (_) => const HomeShell(),
                            ),
                            (route) => false,
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      Center(
                        child: Text(
                          l10n.t('simulated_note'),
                          style: AppTypography.body(
                            11,
                            color: AppColors.texte3,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Emblem extends StatelessWidget {
  const _Emblem();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 190,
        height: 190,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.accent.withValues(alpha: 0.1),
                ),
              ),
            ),
            Container(
              width: 142,
              height: 142,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.accent.withValues(alpha: 0.18),
                ),
              ),
            ),
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accent.withValues(alpha: 0.14),
                border: Border.all(
                  color: AppColors.accent.withValues(alpha: 0.4),
                ),
              ),
              child: const Icon(
                Icons.wifi_tethering_rounded,
                size: 44,
                color: AppColors.accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
