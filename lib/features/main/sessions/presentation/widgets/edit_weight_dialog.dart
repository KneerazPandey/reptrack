import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reptrack/core/theme/app_spacing.dart';
import 'package:reptrack/core/theme/theme_extensions.dart';
import 'package:reptrack/core/utils/unit_formatter.dart';

Future<double?> showEditWeightDialog(
  BuildContext context, {
  required double currentWeight,
}) {
  return showDialog<double>(
    context: context,
    builder: (_) => _EditWeightDialog(currentWeight: currentWeight),
  );
}

class _EditWeightDialog extends ConsumerStatefulWidget {
  final double currentWeight;
  const _EditWeightDialog({required this.currentWeight});

  @override
  ConsumerState<_EditWeightDialog> createState() => _EditWeightDialogState();
}

class _EditWeightDialogState extends ConsumerState<_EditWeightDialog> {
  late final TextEditingController _controller;
  final FocusNode _focus = FocusNode();
  bool _canSave = true;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: ref.displayWeightNumber(widget.currentWeight),
    );
    _controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _controller.text.length,
    );
    _controller.addListener(() {
      final val = double.tryParse(_controller.text.trim());
      setState(() {
        _canSave = val != null && val >= 0 && val <= 999;
      });
    });
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _submit() {
    final val = double.tryParse(_controller.text.trim());
    if (val == null || val < 0 || val > 999) return;
    final kgValue = ref.isImperial ? val / 2.20462 : val;
    Navigator.pop(context, kgValue);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: context.colors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              'Enter weight',
              style: TextStyle(
                color: context.colors.onSurface,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Type any value like ${ref.displayWeightNumber(17.15)} ${ref.weightUnit}',
              style: TextStyle(
                color: context.colors.onSurfaceVariant,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Input with unit suffix
            TextField(
              controller: _controller,
              focusNode: _focus,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.colors.onSurface,
                fontSize: 36,
                fontWeight: FontWeight.w800,
                letterSpacing: -1,
              ),
              cursorColor: context.colors.primary,
              inputFormatters: [
                // Allow only digits and a single dot
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
              ],
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                filled: true,
                fillColor: context.colors.surfaceContainerHighest,
                contentPadding: const EdgeInsets.symmetric(vertical: 20),
                suffixText: ref.weightUnit,
                suffixStyle: TextStyle(
                  color: context.colors.onSurfaceVariant,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: _focus.hasFocus
                        ? context.colors.primary
                        : Colors.transparent,
                    width: 1.5,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: context.colors.primary,
                    width: 1.5,
                  ),
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.xl),

            // Actions
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: context.colors.onSurface,
                        side: BorderSide(
                          color: context.colors.outline,
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: FilledButton(
                      onPressed: _canSave ? _submit : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: context.colors.primary,
                        foregroundColor: context.colors.onPrimary,
                        disabledBackgroundColor:
                            context.colors.surfaceContainerHighest,
                        disabledForegroundColor:
                            context.colors.onSurfaceVariant,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Save',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
