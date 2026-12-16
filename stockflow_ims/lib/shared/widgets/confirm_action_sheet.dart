import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

enum ConfirmTone { primary, warning, danger }

class ConfirmActionResult {
  const ConfirmActionResult({required this.confirmed, this.remarks = ''});

  final bool confirmed;
  final String remarks;
}

/// Web-replicated `app-confirm-action` modal adapted as a mobile bottom sheet.
Future<ConfirmActionResult> showConfirmActionSheet(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
  String cancelLabel = 'Cancel',
  ConfirmTone tone = ConfirmTone.primary,
  bool requireRemarks = false,
  bool showRemarks = false,
  String remarksLabel = 'Remarks',
  String? remarksHint,
}) async {
  final controller = TextEditingController();
  final formKey = GlobalKey<FormState>();

  final Color accent;
  final IconData icon;
  switch (tone) {
    case ConfirmTone.danger:
      accent = AppTheme.dangerRed;
      icon = Icons.warning_amber_rounded;
      break;
    case ConfirmTone.warning:
      accent = AppTheme.warningAmber;
      icon = Icons.info_outline_rounded;
      break;
    case ConfirmTone.primary:
      accent = AppTheme.brandPrimary;
      icon = Icons.check_circle_outline_rounded;
      break;
  }

  final confirmed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) {
      final theme = Theme.of(ctx);
      final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
      return Padding(
        padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + bottomInset),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurfaceVariant
                        .withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: accent, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (showRemarks || requireRemarks) ...[
                const SizedBox(height: 14),
                TextFormField(
                  controller: controller,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText:
                        requireRemarks ? '$remarksLabel *' : remarksLabel,
                    hintText: remarksHint ?? 'Add optional note...',
                  ),
                  validator: requireRemarks
                      ? (v) => (v == null || v.trim().isEmpty)
                          ? '$remarksLabel is required'
                          : null
                      : null,
                ),
              ],
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      child: Text(cancelLabel),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        if (formKey.currentState?.validate() ?? true) {
                          Navigator.pop(ctx, true);
                        }
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: accent,
                        minimumSize: const Size.fromHeight(48),
                      ),
                      child: Text(confirmLabel),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );

  final remarks = controller.text.trim();
  Future<void>.delayed(const Duration(milliseconds: 400), controller.dispose);
  return ConfirmActionResult(
    confirmed: confirmed == true,
    remarks: remarks,
  );
}
