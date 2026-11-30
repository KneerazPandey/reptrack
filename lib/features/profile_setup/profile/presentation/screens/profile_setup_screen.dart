import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reptrack/core/router/app_routes.dart';
import 'package:reptrack/core/theme/app_colors.dart';
import 'package:reptrack/core/theme/app_spacing.dart';
import 'package:reptrack/core/theme/theme_extensions.dart';
import 'package:reptrack/core/widgets/reptrack_elevated_button.dart';
import 'package:image_picker/image_picker.dart';
import 'package:reptrack/core/widgets/widgets.dart';
import 'package:reptrack/features/main/profile_and_settings/presentation/provider/profile_provider.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final TextEditingController _nameController = TextEditingController();
  File? _imageFile = null;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickProfileImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _imageFile = File(image.path);
      });
    }
  }

  Future<void> _handleContinue() async {
    if (_nameController.text.trim().isEmpty) {
      context.showError("Name is required");
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await ref
          .read(profileProvider.notifier)
          .saveProfile(
            name: _nameController.text.trim(),
            imagePath: _imageFile?.path,
          );

      if (mounted) {
        context.showSuccess('Profile saved!');
        context.push(AppRoutes.unitsAndBodyweight);
      }
    } catch (error) {
      if (mounted) {
        context.showError('Error saving profile: $error');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      children: [
                        // ---------- Top Bar (Progress & Skip) ----------
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.xl,
                            AppSpacing.md,
                            AppSpacing.xl,
                            AppSpacing.sm,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Step Indicator (1 of 4)
                              Row(
                                children: List.generate(4, (index) {
                                  final isActive = index == 0;
                                  return Container(
                                    width: isActive ? 24 : 8,
                                    height: 8,
                                    margin: const EdgeInsets.only(right: 6),
                                    decoration: BoxDecoration(
                                      color: isActive
                                          ? context.colors.primary
                                          : context.colors.onSurfaceVariant,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  );
                                }),
                              ),
                              // Skip Button
                              TextButton(
                                onPressed: () {
                                  // context.go(AppRoutes.home);
                                },
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  'Skip',
                                  style: TextStyle(
                                    color: context.colors.onSurfaceVariant,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    decoration: TextDecoration.underline,
                                    decorationColor:
                                        AppColors.darkTextSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // ---------- Scrollable Content ----------
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xl,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: AppSpacing.xl),

                              // Step Title
                              Text(
                                'STEP 1 OF 4',
                                style: TextStyle(
                                  color: context.colors.onSurface,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                'What should we call you?',
                                style: TextStyle(
                                  color: context.colors.onSurface,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  height: 1.2,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                'Your name and photo are stored only on this device.',
                                style: TextStyle(
                                  color: context.colors.onSurfaceVariant,
                                  fontSize: 14,
                                  height: 1.4,
                                ),
                              ),

                              const SizedBox(height: AppSpacing.xl * 1.5),

                              // Profile Photo Picker
                              Row(
                                children: [
                                  GestureDetector(
                                    onTap: _pickProfileImage,
                                    child: Container(
                                      width: 64,
                                      height: 64,
                                      decoration: BoxDecoration(
                                        color: context
                                            .colors
                                            .surfaceContainerHighest,
                                        shape: BoxShape.circle,
                                        // Show image if picked
                                        image: _imageFile != null
                                            ? DecorationImage(
                                                image: FileImage(_imageFile!),
                                                fit: BoxFit.cover,
                                              )
                                            : null,
                                      ),

                                      // Show Icon if no image
                                      child: _imageFile == null
                                          ? Icon(
                                              Icons.person_outline_rounded,
                                              color: context.colors.onSurface,
                                              size: 32,
                                            )
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Profile photo',
                                          style: TextStyle(
                                            color: context.colors.onSurface,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        SizedBox(height: 2),
                                        Text(
                                          'Optional. Tap to choose from gallery.',
                                          style: TextStyle(
                                            color:
                                                context.colors.onSurfaceVariant,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: AppSpacing.xl),

                              // Name Input Field
                              Text(
                                'NAME',
                                style: TextStyle(
                                  color: context.colors.onSurface,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.0,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              TextField(
                                controller: _nameController,
                                style: TextStyle(
                                  color: context.colors.onSurface,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                                cursorColor: AppColors.primaryDark,
                                decoration: InputDecoration(
                                  hintText: 'Enter your name',
                                  hintStyle: TextStyle(
                                    color: context.colors.onSurface,
                                  ),
                                  filled: true,
                                  fillColor:
                                      context.colors.surfaceContainerHighest,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.md,
                                    vertical: 18,
                                  ),
                                  // The neon green border when focused
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: context
                                          .colors
                                          .surfaceContainerHighest,
                                      width: 1.5,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: context.colors.primary,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        Spacer(),

                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSpacing.xl,
                          ),
                          child: RepTrackElevatedButton(
                            onPressed: _handleContinue,
                            name: 'Continue',
                          ),
                        ),

                        SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
