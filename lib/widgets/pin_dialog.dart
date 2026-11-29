import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../l10n/strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';

Future<bool> showPinDialog(
  BuildContext context, {
  required L10n l10n,
  required bool Function(String pin) validate,
  String? title,
  String? body,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => _PinDialog(
      l10n: l10n,
      validate: validate,
      title: title,
      body: body,
    ),
  );
  return result ?? false;
}

class _PinDialog extends StatefulWidget {
  const _PinDialog({
    required this.l10n,
    required this.validate,
    this.title,
    this.body,
  });

  final L10n l10n;
  final bool Function(String pin) validate;
  final String? title;
  final String? body;

  @override
  State<_PinDialog> createState() => _PinDialogState();
}

class _PinDialogState extends State<_PinDialog> {
  final TextEditingController _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final pin = _controller.text.trim();
    if (widget.validate(pin)) {
      Navigator.of(context).pop(true);
      return;
    }
    HapticFeedback.heavyImpact();
    setState(() => _error = widget.l10n.t('wrong_pin'));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.ligne),
      ),
      title: Text(
        widget.title ?? widget.l10n.t('cancel_alert'),
        style: AppTypography.display(20),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.body ?? widget.l10n.t('cancel_alert_body'),
            style: AppTypography.body(
              13.5,
              color: AppColors.texte2,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _controller,
            autofocus: true,
            obscureText: true,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(4),
            ],
            style: AppTypography.mono(
              20,
              color: AppColors.texte,
              letterSpacing: 8,
            ),
            decoration: AppTheme.input(
              label: widget.l10n.t('pin_label'),
              errorText: _error,
              prefixIcon: const Icon(Icons.lock_outline_rounded),
            ),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          style: TextButton.styleFrom(foregroundColor: AppColors.texte2),
          child: Text(widget.l10n.t('cancel')),
        ),
        FilledButton(
          onPressed: _submit,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.accent,
            foregroundColor: AppColors.encre,
            minimumSize: const Size(0, 46),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(widget.l10n.t('confirm')),
        ),
      ],
    );
  }
}
