import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_typography.dart';
import '../../widgets/app_button.dart';
import '../../widgets/round_back_button.dart';
import '../home_shell.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.phone});

  final String phone;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _address = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final state = context.read<AppState>();
    final l10n = state.l10n;
    if (_name.text.trim().isEmpty) {
      HapticFeedback.heavyImpact();
      setState(() => _error = l10n.t('invalid_name'));
      return;
    }
    setState(() => _busy = true);
    await state.completeOnboarding(
      name: _name.text.trim(),
      phone: widget.phone,
      address: _address.text.trim(),
    );
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeShell()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.watch<AppState>().l10n;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const RoundBackButton(),
              const SizedBox(height: 28),
              Text(
                l10n.t('profile_title'),
                style: AppTypography.display(
                  32,
                  height: 1.05,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.t('profile_body'),
                style: AppTypography.body(
                  14.5,
                  color: AppColors.texte2,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 26),
              TextField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                style: AppTypography.body(15, color: AppColors.texte),
                decoration: AppTheme.input(
                  label: l10n.t('name_label'),
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                  errorText: _error,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _address,
                textCapitalization: TextCapitalization.sentences,
                style: AppTypography.body(15, color: AppColors.texte),
                decoration: AppTheme.input(
                  label: l10n.t('address_label'),
                  prefixIcon: const Icon(Icons.place_outlined),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    size: 15,
                    color: AppColors.succes,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${l10n.t('verified')} · ${widget.phone}',
                    style: AppTypography.body(12, color: AppColors.texte3),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              AppButton(
                label: l10n.t('finish'),
                icon: Icons.check_rounded,
                variant: AppButtonVariant.accent,
                expand: true,
                loading: _busy,
                onPressed: _busy ? null : _finish,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
