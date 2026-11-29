import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_typography.dart';
import '../../widgets/app_button.dart';
import '../../widgets/round_back_button.dart';
import 'profile_screen.dart';

class PhoneScreen extends StatefulWidget {
  const PhoneScreen({super.key});

  @override
  State<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends State<PhoneScreen> {
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _code = TextEditingController();
  bool _codeSent = false;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  void _sendCode() {
    final l10n = context.read<AppState>().l10n;
    final digits = _phone.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 8) {
      HapticFeedback.heavyImpact();
      setState(() => _error = l10n.t('invalid_phone'));
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() {
      _codeSent = true;
      _error = null;
    });
  }

  void _verify() {
    final l10n = context.read<AppState>().l10n;
    if (_code.text.trim() != '1234') {
      HapticFeedback.heavyImpact();
      setState(() => _error = l10n.t('invalid_code'));
      return;
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProfileScreen(phone: _phone.text.trim()),
      ),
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
                l10n.t('phone_title'),
                style: AppTypography.display(
                  32,
                  height: 1.05,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.t('phone_body'),
                style: AppTypography.body(
                  14.5,
                  color: AppColors.texte2,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 26),
              TextField(
                controller: _phone,
                enabled: !_codeSent,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9+\s]')),
                ],
                style: AppTypography.mono(
                  16,
                  color: AppColors.texte,
                  letterSpacing: 1,
                ),
                decoration: AppTheme.input(
                  label: l10n.t('phone_label'),
                  hint: l10n.t('phone_hint'),
                  prefixIcon: const Icon(Icons.phone_outlined),
                ),
                onSubmitted: (_) => _sendCode(),
              ),
              if (_codeSent) ...[
                const SizedBox(height: 16),
                TextField(
                  controller: _code,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                  style: AppTypography.mono(
                    22,
                    color: AppColors.texte,
                    letterSpacing: 10,
                  ),
                  decoration: AppTheme.input(
                    label: l10n.t('code_label'),
                    helper: l10n.t('demo_code'),
                    errorText: _error,
                    prefixIcon: const Icon(Icons.password_rounded),
                  ),
                  onSubmitted: (_) => _verify(),
                ),
              ] else if (_error != null) ...[
                const SizedBox(height: 10),
                Text(
                  _error!,
                  style: AppTypography.body(12.5, color: AppColors.critique),
                ),
              ],
              const SizedBox(height: 26),
              AppButton(
                label: _codeSent ? l10n.t('verify') : l10n.t('receive_code'),
                icon: _codeSent ? Icons.check_rounded : Icons.sms_outlined,
                variant: AppButtonVariant.accent,
                expand: true,
                onPressed: _codeSent ? _verify : _sendCode,
              ),
              if (_codeSent) ...[
                const SizedBox(height: 6),
                Center(
                  child: TextButton(
                    onPressed: () => setState(() {
                      _codeSent = false;
                      _code.clear();
                      _error = null;
                    }),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.texte2,
                    ),
                    child: Text(
                      l10n.t('resend_code'),
                      style: AppTypography.body(13, color: AppColors.texte2),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
