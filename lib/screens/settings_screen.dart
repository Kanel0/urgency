import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/strings.dart';
import '../models/evidence.dart';
import '../models/trusted_contact.dart';
import '../services/evidence_service.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import '../widgets/app_button.dart';
import '../widgets/app_snack_bar.dart';
import '../widgets/language_toggle.dart';
import '../widgets/round_back_button.dart';
import 'evidence_screen.dart';
import 'onboarding/welcome_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final l10n = state.l10n;
    final profile = state.profile;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          Row(
            children: [
              Text(l10n.t('settings_title'), style: AppTypography.display(28)),
              const Spacer(),
              LanguageToggle(
                language: state.language,
                onChanged: state.setLanguage,
              ),
            ],
          ),
          const SizedBox(height: 20),
          _SectionLabel(l10n.t('profile_section')),
          _Card(
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.surface3,
                      ),
                      child: Text(
                        profile.name.trim().isEmpty
                            ? '?'
                            : profile.name
                                  .trim()
                                  .substring(0, 1)
                                  .toUpperCase(),
                        style: AppTypography.display(19),
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.name,
                            style: AppTypography.body(
                              15,
                              weight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            profile.phone,
                            style: AppTypography.mono(
                              12,
                              color: AppColors.texte2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const _EditProfileScreen(),
                        ),
                      ),
                      icon: const Icon(
                        Icons.edit_outlined,
                        size: 19,
                        color: AppColors.texte2,
                      ),
                      tooltip: l10n.t('edit'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _InfoRow(
                  icon: Icons.badge_outlined,
                  value: profile.emitterId,
                  mono: true,
                ),
                if (profile.address.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _InfoRow(
                    icon: Icons.location_on_outlined,
                    value: profile.address,
                  ),
                ],
              ],
            ),
          ),
          _SectionLabel(l10n.t('contacts_section')),
          _Card(
            child: Column(
              children: [
                if (state.contacts.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      l10n.t('contacts_empty'),
                      style: AppTypography.body(
                        13,
                        color: AppColors.texte3,
                      ),
                    ),
                  )
                else
                  for (var i = 0; i < state.contacts.length; i++)
                    _ContactRow(
                      contact: state.contacts[i],
                      onRemove: () => state.removeContact(i),
                      removeLabel: l10n.t('remove'),
                    ),
                const SizedBox(height: 8),
                AppButton(
                  label: l10n.t('add_contact'),
                  icon: Icons.person_add_alt_1_outlined,
                  variant: AppButtonVariant.surface,
                  expand: true,
                  onPressed: state.contacts.length >= 5
                      ? null
                      : () => _addContact(context, state, l10n),
                ),
                if (state.contacts.length >= 5) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.t('max_contacts'),
                    style: AppTypography.body(11.5, color: AppColors.texte3),
                  ),
                ],
              ],
            ),
          ),
          _SectionLabel(l10n.t('preferences')),
          _Card(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _SwitchRow(
                  title: l10n.t('discreet_mode'),
                  body: l10n.t('discreet_mode_body'),
                  value: state.discreetMode,
                  onChanged: state.setDiscreetMode,
                ),
                const Divider(color: AppColors.ligne, height: 1),
                _SwitchRow(
                  title: l10n.t('reduce_motion'),
                  body: l10n.t('reduce_motion_body'),
                  value: state.reduceMotion,
                  onChanged: state.setReduceMotion,
                ),
                const Divider(color: AppColors.ligne, height: 1),
                _SwitchRow(
                  title: l10n.t('network_demo'),
                  body: l10n.t('network_demo_body'),
                  value: state.networkAvailable,
                  onChanged: (value) async {
                    await state.setNetwork(value);
                    if (value && context.mounted) {
                      showAppSnackBar(context, l10n.t('network_restored'));
                    }
                  },
                ),
              ],
            ),
          ),
          _SectionLabel(l10n.t('evidence_section')),
          _Card(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _SwitchRow(
                  title: l10n.t('evidence_enabled'),
                  body: l10n.t('evidence_enabled_body'),
                  value: state.evidenceEnabled,
                  onChanged: state.setEvidenceEnabled,
                ),
                if (state.evidenceEnabled) ...[
                  const Divider(color: AppColors.ligne, height: 1),
                  _SwitchRow(
                    title: l10n.t('evidence_auto_start'),
                    body: l10n.t('evidence_auto_start_body'),
                    value: state.evidenceAutoStart,
                    onChanged: state.setEvidenceAutoStart,
                  ),
                  const Divider(color: AppColors.ligne, height: 1),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.t('evidence_mode'),
                          style: AppTypography.body(
                            14,
                            weight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _EvidenceModeSelector(
                          mode: state.evidenceMode,
                          l10n: l10n,
                          onChanged: state.setEvidenceMode,
                        ),
                      ],
                    ),
                  ),
                  const Divider(color: AppColors.ligne, height: 1),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        AppButton(
                          label: l10n.t('evidence_permissions'),
                          icon: Icons.mic_none_rounded,
                          variant: AppButtonVariant.surface,
                          expand: true,
                          onPressed: () =>
                              _preparePermissions(context, l10n),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.t('evidence_permissions_body'),
                          textAlign: TextAlign.center,
                          style: AppTypography.body(
                            11.5,
                            color: AppColors.texte3,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(color: AppColors.ligne, height: 1),
                  _LinkRow(
                    icon: Icons.folder_open_rounded,
                    title: l10n.t('evidence_count'),
                    trailing: '${state.evidence.length}',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const EvidenceScreen(),
                      ),
                    ),
                  ),
                  const Divider(color: AppColors.ligne, height: 1),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.t('evidence_gesture'),
                          style: AppTypography.body(
                            11.5,
                            color: AppColors.texte2,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.info_outline_rounded,
                              size: 14,
                              color: AppColors.texte3,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                l10n.t('evidence_os_note'),
                                style: AppTypography.body(
                                  11,
                                  color: AppColors.texte3,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          _SectionLabel(l10n.t('about')),
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppButton(
                  label: l10n.t('change_pin'),
                  icon: Icons.lock_outline_rounded,
                  variant: AppButtonVariant.surface,
                  expand: true,
                  onPressed: () => _changePin(context, state, l10n),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.t('about_body'),
                  style: AppTypography.body(
                    13,
                    color: AppColors.texte2,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(
                      l10n.t('version'),
                      style: AppTypography.body(11.5, color: AppColors.texte3),
                    ),
                    const Spacer(),
                    Text(
                      '1.0.0 · démo',
                      style: AppTypography.mono(
                        11.5,
                        color: AppColors.texte3,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => _reset(context, state, l10n),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.critique,
            ),
            child: Text(l10n.t('reset')),
          ),
        ],
      ),
    );
  }

  Future<void> _addContact(
    BuildContext context,
    AppState state,
    L10n l10n,
  ) async {
    final contact = await _showContactDialog(context, l10n);
    if (contact == null) return;
    await state.addContact(contact);
  }

  Future<void> _preparePermissions(
    BuildContext context,
    L10n l10n,
  ) async {
    final state = context.read<AppState>();
    final service = EvidenceService();
    final granted = await service.preparePermissions(
      video: state.evidenceMode == EvidenceMode.video,
    );
    await service.dispose();
    if (!context.mounted) return;
    showAppSnackBar(
      context,
      l10n.t(
        granted ? 'evidence_permissions_ok' : 'evidence_permissions_failed',
      ),
      error: !granted,
    );
  }

  Future<void> _changePin(
    BuildContext context,
    AppState state,
    L10n l10n,
  ) async {
    final pin = await _showChangePinDialog(context, l10n);
    if (pin == null) return;
    await state.changePin(pin);
    if (context.mounted) showAppSnackBar(context, l10n.t('pin_saved'));
  }

  Future<void> _reset(
    BuildContext context,
    AppState state,
    L10n l10n,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.ligne),
        ),
        title: Text(l10n.t('reset'), style: AppTypography.display(20)),
        content: Text(
          l10n.t('reset_confirm'),
          style: AppTypography.body(13.5, color: AppColors.texte2),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            style: TextButton.styleFrom(foregroundColor: AppColors.texte2),
            child: Text(l10n.t('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.critiqueFill,
              foregroundColor: Colors.white,
            ),
            child: Text(l10n.t('reset')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await state.resetAll();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      (route) => false,
    );
  }
}

class _EditProfileScreen extends StatefulWidget {
  const _EditProfileScreen();

  @override
  State<_EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<_EditProfileScreen> {
  late final AppState _state = context.read<AppState>();
  late final TextEditingController _name = TextEditingController(
    text: _state.profile.name,
  );
  late final TextEditingController _phone = TextEditingController(
    text: _state.profile.phone,
  );
  late final TextEditingController _address = TextEditingController(
    text: _state.profile.address,
  );
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = _state.l10n;
    final digits = _phone.text.replaceAll(RegExp(r'\D'), '');
    if (_name.text.trim().isEmpty || digits.length < 9) {
      setState(() => _error = l10n.t('invalid_phone'));
      return;
    }
    setState(() {
      _error = null;
      _saving = true;
    });
    await _state.saveProfile(
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      address: _address.text.trim(),
    );
    if (!mounted) return;
    showAppSnackBar(context, l10n.t('profile_saved'));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = _state.l10n;
    return Scaffold(
      backgroundColor: AppColors.fond,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 20, 4),
              child: Row(
                children: [
                  const RoundBackButton(),
                  const SizedBox(width: 10),
                  Text(
                    l10n.t('profile_section'),
                    style: AppTypography.display(22),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                children: [
                  TextField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    style: AppTypography.body(15, color: AppColors.texte),
                    decoration: AppTheme.input(
                      label: l10n.t('name_label'),
                      prefixIcon: const Icon(Icons.person_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    style: AppTypography.mono(15, color: AppColors.texte),
                    decoration: AppTheme.input(
                      label: l10n.t('phone_label'),
                      prefixIcon: const Icon(Icons.phone_outlined),
                      errorText: _error,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _address,
                    style: AppTypography.body(15, color: AppColors.texte),
                    decoration: AppTheme.input(
                      label: l10n.t('address_label'),
                      prefixIcon: const Icon(
                        Icons.location_on_outlined,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: AppButton(
                label: l10n.t('save'),
                icon: Icons.check_rounded,
                expand: true,
                loading: _saving,
                onPressed: _saving ? null : _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.contact,
    required this.onRemove,
    required this.removeLabel,
  });

  final TrustedContact contact;
  final VoidCallback onRemove;
  final String removeLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surface3,
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              size: 17,
              color: AppColors.texte2,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  contact.name,
                  style: AppTypography.body(
                    14,
                    weight: FontWeight.w600,
                  ),
                ),
                Text(
                  contact.phone,
                  style: AppTypography.mono(
                    11.5,
                    color: AppColors.texte3,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onRemove,
            tooltip: removeLabel,
            icon: const Icon(
              Icons.delete_outline_rounded,
              size: 19,
              color: AppColors.texte3,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.value,
    this.mono = false,
  });

  final IconData icon;
  final String value;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.texte3),
        const SizedBox(width: 8),
        Expanded(
          child: mono
              ? Text(
                  value,
                  style: AppTypography.mono(
                    11.5,
                    color: AppColors.texte3,
                  ),
                )
              : Text(
                  value,
                  style: AppTypography.body(
                    12.5,
                    color: AppColors.texte3,
                  ),
                ),
        ),
      ],
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.title,
    required this.body,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String body;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.body(14, weight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: AppTypography.body(
                    12,
                    color: AppColors.texte3,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 20, 2, 10),
      child: Text(
        label.toUpperCase(),
        style: AppTypography.body(
          11,
          weight: FontWeight.w700,
          color: AppColors.texte3,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.ligne),
      ),
      child: child,
    );
  }
}

class _EvidenceModeSelector extends StatelessWidget {
  const _EvidenceModeSelector({
    required this.mode,
    required this.l10n,
    required this.onChanged,
  });

  final EvidenceMode mode;
  final L10n l10n;
  final ValueChanged<EvidenceMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final option in EvidenceMode.values) ...[
          if (option != EvidenceMode.values.first) const SizedBox(width: 8),
          Expanded(
            child: _ModeOption(
              mode: option,
              label: l10n.t(option.labelKey),
              selected: option == mode,
              onTap: () => onChanged(option),
            ),
          ),
        ],
      ],
    );
  }
}

class _ModeOption extends StatelessWidget {
  const _ModeOption({
    required this.mode,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final EvidenceMode mode;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final video = mode == EvidenceMode.video;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: selected ? AppColors.accent : AppColors.surface2,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.accent : AppColors.ligne,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                video ? Icons.videocam_outlined : Icons.mic_none_rounded,
                size: 17,
                color: selected ? AppColors.encre : AppColors.texte2,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(
                    13,
                    weight: FontWeight.w600,
                    color: selected ? AppColors.encre : AppColors.texte2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.icon,
    required this.title,
    required this.trailing,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.texte2),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: AppTypography.body(14, weight: FontWeight.w600),
              ),
            ),
            Text(
              trailing,
              style: AppTypography.mono(12, color: AppColors.texte3),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AppColors.texte3,
            ),
          ],
        ),
      ),
    );
  }
}

Future<TrustedContact?> _showContactDialog(
  BuildContext context,
  L10n l10n,
) {
  return showDialog<TrustedContact>(
    context: context,
    builder: (_) => _ContactDialog(l10n: l10n),
  );
}

class _ContactDialog extends StatefulWidget {
  const _ContactDialog({required this.l10n});

  final L10n l10n;

  @override
  State<_ContactDialog> createState() => _ContactDialogState();
}

class _ContactDialogState extends State<_ContactDialog> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _submit() {
    final digits = _phone.text.replaceAll(RegExp(r'\D'), '');
    if (_name.text.trim().isEmpty || digits.length < 9) {
      setState(() => _error = widget.l10n.t('invalid_phone'));
      return;
    }
    Navigator.of(context).pop(
      TrustedContact(
        name: _name.text.trim(),
        phone: _phone.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    return AlertDialog(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.ligne),
      ),
      title: Text(l10n.t('add_contact'), style: AppTypography.display(20)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            style: AppTypography.body(14.5, color: AppColors.texte),
            decoration: AppTheme.input(label: l10n.t('contact_name')),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            style: AppTypography.mono(14.5, color: AppColors.texte),
            decoration: AppTheme.input(
              label: l10n.t('contact_phone'),
              errorText: _error,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(foregroundColor: AppColors.texte2),
          child: Text(l10n.t('cancel')),
        ),
        FilledButton(
          onPressed: _submit,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.accent,
            foregroundColor: AppColors.encre,
          ),
          child: Text(l10n.t('add')),
        ),
      ],
    );
  }
}

Future<String?> _showChangePinDialog(
  BuildContext context,
  L10n l10n,
) {
  return showDialog<String>(
    context: context,
    builder: (_) => _ChangePinDialog(l10n: l10n),
  );
}

class _ChangePinDialog extends StatefulWidget {
  const _ChangePinDialog({required this.l10n});

  final L10n l10n;

  @override
  State<_ChangePinDialog> createState() => _ChangePinDialogState();
}

class _ChangePinDialogState extends State<_ChangePinDialog> {
  final TextEditingController _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final pin = _controller.text.trim();
    if (pin.length != 4) {
      setState(() => _error = widget.l10n.t('invalid_pin'));
      return;
    }
    Navigator.of(context).pop(pin);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    return AlertDialog(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.ligne),
      ),
      title: Text(l10n.t('change_pin_title'), style: AppTypography.display(20)),
      content: TextField(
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
          label: l10n.t('new_pin_label'),
          errorText: _error,
          prefixIcon: const Icon(Icons.lock_outline_rounded),
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(foregroundColor: AppColors.texte2),
          child: Text(l10n.t('cancel')),
        ),
        FilledButton(
          onPressed: _submit,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.accent,
            foregroundColor: AppColors.encre,
          ),
          child: Text(l10n.t('save')),
        ),
      ],
    );
  }
}
