import 'package:material_ui/material_ui.dart';
import 'package:open_filex/open_filex.dart';
import 'package:provider/provider.dart';

import '../l10n/strings.dart';
import '../models/evidence.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../utils/format.dart';
import '../widgets/app_snack_bar.dart';
import '../widgets/round_back_button.dart';
import '../widgets/status_chip.dart';

class EvidenceScreen extends StatelessWidget {
  const EvidenceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final l10n = state.l10n;
    final items = state.evidenceSorted;

    return Scaffold(
      backgroundColor: AppColors.fond,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 6),
              child: Row(
                children: [
                  const RoundBackButton(),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.t('evidence_title'),
                      style: AppTypography.display(24),
                    ),
                  ),
                  StatusChip(
                    label: '${items.length}',
                    color: AppColors.texte3,
                  ),
                ],
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? _EmptyEvidence(l10n: l10n)
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                      itemCount: items.length,
                      itemBuilder: (context, index) => _EvidenceCard(
                        evidence: items[index],
                        l10n: l10n,
                        onOpen: () => _open(context, items[index], l10n),
                        onDelete: () => _delete(context, state, items[index], l10n),
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
              child: Text(
                l10n.t('evidence_storage_note'),
                textAlign: TextAlign.center,
                style: AppTypography.body(10.5, color: AppColors.texte3),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _open(
    BuildContext context,
    Evidence evidence,
    L10n l10n,
  ) async {
    final path = evidence.path;
    if (!evidence.isPlayable || path == null) return;
    try {
      final result = await OpenFilex.open(path);
      if (result.type != ResultType.done && context.mounted) {
        showAppSnackBar(context, l10n.t('evidence_open_failed'), error: true);
      }
    } catch (_) {
      if (context.mounted) {
        showAppSnackBar(context, l10n.t('evidence_open_failed'), error: true);
      }
    }
  }

  Future<void> _delete(
    BuildContext context,
    AppState state,
    Evidence evidence,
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
        title: Text(
          l10n.t('evidence_delete'),
          style: AppTypography.display(20),
        ),
        content: Text(
          l10n.t('evidence_delete_confirm'),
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
            child: Text(l10n.t('remove')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await state.removeEvidence(evidence.id);
  }
}

class _EvidenceCard extends StatelessWidget {
  const _EvidenceCard({
    required this.evidence,
    required this.l10n,
    required this.onOpen,
    required this.onDelete,
  });

  final Evidence evidence;
  final L10n l10n;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final video = evidence.mode == EvidenceMode.video;
    final accent = video ? AppColors.accent : AppColors.normal;
    final statusColor = switch (evidence.status) {
      EvidenceStatus.completed => AppColors.succes,
      EvidenceStatus.failed => AppColors.critique,
      EvidenceStatus.interrupted => AppColors.accent,
      EvidenceStatus.recording => AppColors.normal,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.ligne),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accent.withValues(alpha: 0.12),
              border: Border.all(color: accent.withValues(alpha: 0.3)),
            ),
            child: Icon(
              video ? Icons.videocam_outlined : Icons.mic_none_rounded,
              size: 21,
              color: accent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.t(evidence.mode.labelKey),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body(
                          13.5,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    StatusChip(
                      label: l10n.t(evidence.status.labelKey),
                      color: statusColor,
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  '${formatDateTime(evidence.startedAt)} · '
                  '${_duration(evidence.durationSeconds)} · '
                  '${_size(evidence.sizeBytes)}',
                  style: AppTypography.mono(
                    11,
                    color: AppColors.texte3,
                  ),
                ),
              ],
            ),
          ),
          if (evidence.isPlayable)
            IconButton(
              onPressed: onOpen,
              tooltip: l10n.t('evidence_open'),
              icon: const Icon(
                Icons.play_circle_outline_rounded,
                size: 22,
                color: AppColors.texte2,
              ),
            ),
          IconButton(
            onPressed: onDelete,
            tooltip: l10n.t('remove'),
            icon: const Icon(
              Icons.delete_outline_rounded,
              size: 20,
              color: AppColors.texte3,
            ),
          ),
        ],
      ),
    );
  }

  static String _duration(int seconds) {
    final minutes = seconds ~/ 60;
    final rest = seconds % 60;
    if (minutes >= 60) {
      final hours = minutes ~/ 60;
      return '$hours:${(minutes % 60).toString().padLeft(2, '0')}:'
          '${rest.toString().padLeft(2, '0')}';
    }
    return '$minutes:${rest.toString().padLeft(2, '0')}';
  }

  static String _size(int bytes) {
    if (bytes <= 0) return '—';
    if (bytes < 1024) return '$bytes o';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(0)} Ko';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} Mo';
  }
}

class _EmptyEvidence extends StatelessWidget {
  const _EmptyEvidence({required this.l10n});

  final L10n l10n;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surface2,
                border: Border.all(color: AppColors.ligne),
              ),
              child: const Icon(
                Icons.videocam_off_outlined,
                size: 32,
                color: AppColors.texte3,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.t('evidence_empty'),
              textAlign: TextAlign.center,
              style: AppTypography.display(22),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.t('evidence_empty_body'),
              textAlign: TextAlign.center,
              style: AppTypography.body(
                14,
                color: AppColors.texte2,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
