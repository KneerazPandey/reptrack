import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reptrack/core/router/app_routes.dart';
import 'package:reptrack/core/theme/app_spacing.dart';
import 'package:reptrack/core/theme/theme_extensions.dart';
import 'package:reptrack/core/widgets/app_snackbar.dart';
import 'package:reptrack/features/main/plan/presentation/widgets/delete_split_dialog.dart';
import 'package:reptrack/features/main/plan/presentation/widgets/split_manager_card.dart';
import 'package:reptrack/features/main/profile_and_settings/domain/models/user_split.dart'
    as user_split;
import 'package:reptrack/features/main/profile_and_settings/presentation/provider/split_provider.dart';

class SplitManagerScreen extends ConsumerStatefulWidget {
  const SplitManagerScreen({super.key});

  @override
  ConsumerState<SplitManagerScreen> createState() => _SplitManagerScreenState();
}

class _SplitManagerScreenState extends ConsumerState<SplitManagerScreen> {
  static const _templates = [
    'Full Body',
    'Bro Split',
    'Arnold Split',
    'PHUL',
    'Upper / Lower',
    'Push / Pull / Legs',
    '5x5',
  ];

  @override
  Widget build(BuildContext context) {
    final allSplits = ref.watch(splitProvider);
    final activeSplit = ref.watch(activeSplitProvider);

    // Filter: "Your splits" = everything except active
    final customSplits = allSplits
        .where((s) => s.id != activeSplit?.id)
        .toList();

    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRoutes.splitEditor),
        backgroundColor: context.colors.primary,
        foregroundColor: context.colors.onPrimary,
        shape: const CircleBorder(),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.md,
            AppSpacing.xl,
            100,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ---------- Header ----------
              Text(
                'Splits',
                style: TextStyle(
                  color: context.colors.onSurface,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // ---------- Active Section ----------
              if (activeSplit != null) ...[
                _buildSectionLabel('ACTIVE'),
                const SizedBox(height: AppSpacing.sm),

                SplitManagerCard(
                  split: activeSplit,
                  isActive: true,
                  onTap: () =>
                      context.push('/split-editor/edit/${activeSplit.id}'),
                  onMenuTap: () => _showSplitMenu(activeSplit),
                ),
                const SizedBox(height: AppSpacing.xl),
              ],

              // ---------- Your Splits ----------
              _buildSectionLabel('YOUR SPLITS'),
              const SizedBox(height: AppSpacing.sm),
              if (customSplits.isEmpty)
                _buildEmptyCustomSplits()
              else
                ...customSplits.map(
                  (split) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: SplitManagerCard(
                      split: split,
                      isActive: false,
                      onTap: () =>
                          context.push('/split-editor/edit/${split.id}'),
                      onMenuTap: () => _showSplitMenu(split),
                    ),
                  ),
                ),

              const SizedBox(height: AppSpacing.xl),
              // ---------- Templates ----------
              _buildSectionLabel('TEMPLATES'),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _templates.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    return _buildTemplateChip(_templates[index]);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        color: context.colors.onSurfaceVariant,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildEmptyCustomSplits() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            Icons.fitness_center_rounded,
            color: context.colors.onSurfaceVariant,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'No custom splits yet. Tap + to create one.',
              style: TextStyle(
                color: context.colors.onSurfaceVariant,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTemplateChip(String name) {
    return GestureDetector(
      onTap: () => _handleTemplateTap(name),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: context.colors.outline, width: 1),
        ),
        child: Text(
          name,
          style: TextStyle(
            color: context.colors.onSurface,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  void _handleTemplateTap(String name) {
    // Route to PickSplit screen so user can review + confirm
    context.push(AppRoutes.pickSplit);
  }

  void _showSplitMenu(user_split.Split split) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _SplitMenuSheet(
        split: split,
        isActive: split.isActive,
        onSetActive: () async {
          Navigator.pop(context);
          await ref.read(splitProvider.notifier).setActive(split.id);
          if (context.mounted) context.showSuccess('Split activated ✅');
        },
        onEdit: () {
          Navigator.pop(context);
          context.push('/split-editor/edit/${split.id}');
        },
        onDuplicate: () async {
          Navigator.pop(context);
          await ref.read(splitProvider.notifier).duplicateSplit(split.id);
          if (context.mounted) context.showSuccess('Split duplicated');
        },
        onDelete: () async {
          Navigator.pop(context);
          await _confirmDelete(split);
        },
      ),
    );
  }

  Future<void> _confirmDelete(user_split.Split split) async {
    final confirmed = await showDeleteSplitDialog(
      context,
      splitName: split.name,
      isActive: split.isActive,
    );

    if (!confirmed) return;

    await ref.read(splitProvider.notifier).deleteSplit(split.id);

    if (!mounted) return;

    if (split.isActive) {
      context.showInfo('Active split deleted. Pick a new one.');
      context.go(AppRoutes.home);
    } else {
      context.showInfo('Split deleted');
    }
  }
}

// ==========================================
// Bottom sheet for split actions
// ==========================================
class _SplitMenuSheet extends StatelessWidget {
  final user_split.Split split;
  final bool isActive;
  final VoidCallback onSetActive;
  final VoidCallback onEdit;
  final VoidCallback onDuplicate;
  final VoidCallback onDelete;

  const _SplitMenuSheet({
    required this.split,
    required this.isActive,
    required this.onSetActive,
    required this.onEdit,
    required this.onDuplicate,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isActive)
              _buildItem(
                context,
                icon: Icons.check_circle_outline_rounded,
                label: 'Set as active',
                onTap: onSetActive,
              ),
            _buildItem(
              context,
              icon: Icons.edit_outlined,
              label: 'Edit',
              onTap: onEdit,
            ),
            _buildItem(
              context,
              icon: Icons.copy_rounded,
              label: 'Duplicate',
              onTap: onDuplicate,
            ),
            _buildItem(
              context,
              icon: Icons.delete_outline_rounded,
              label: 'Delete',
              onTap: onDelete,
              isDestructive: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final color = isDestructive ? Colors.red : context.colors.onSurface;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: AppSpacing.md),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
