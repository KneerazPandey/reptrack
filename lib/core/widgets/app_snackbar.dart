import 'package:material_ui/material_ui.dart';
import 'package:reptrack/core/theme/theme_extensions.dart';

enum SnackBarType { success, error, info, warning }

/// Where the snackbar appears.
enum SnackBarPosition { top, bottom }

extension AppSnackBar on BuildContext {
  void showSnackBar(
    String message, {
    SnackBarType type = SnackBarType.info,
    SnackBarPosition position = SnackBarPosition.top, // 👈 Default to top
    Duration duration = const Duration(seconds: 3),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final (Color accent, IconData icon, String label) = _resolveType(type);
    final isDark = Theme.of(this).brightness == Brightness.dark;

    final backgroundColor = isDark
        ? Color.alphaBlend(accent.withValues(alpha: 0.15), colors.surface)
        : Color.alphaBlend(accent.withValues(alpha: 0.10), colors.surface);

    // 👇 Compute the top margin to push the snackbar near the top
    final screenHeight = MediaQuery.of(this).size.height;
    final topMargin = MediaQuery.of(this).padding.top + 12;

    final margin = position == SnackBarPosition.top
        ? EdgeInsets.only(
            top: topMargin,
            left: 16,
            right: 16,
            bottom: screenHeight - 110, // Push up
          )
        : const EdgeInsets.all(16);

    ScaffoldMessenger.of(this).hideCurrentSnackBar();
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        duration: duration,
        behavior: SnackBarBehavior.floating,
        backgroundColor: backgroundColor,
        elevation: 0,
        margin: margin, // 👈 Position control
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: accent.withValues(alpha: 0.4), width: 1),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        content: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: accent, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: accent,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    message,
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(width: 8),
              TextButton(
                onPressed: () {
                  ScaffoldMessenger.of(this).hideCurrentSnackBar();
                  onAction();
                },
                style: TextButton.styleFrom(
                  foregroundColor: accent,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  actionLabel,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void showSuccess(
    String message, {
    SnackBarPosition position = SnackBarPosition.top,
  }) => showSnackBar(
    message,
    type: SnackBarType.success,
    position: position,
    duration: const Duration(seconds: 2),
  );

  void showError(
    String message, {
    SnackBarPosition position = SnackBarPosition.top,
  }) => showSnackBar(
    message,
    type: SnackBarType.error,
    position: position,
    duration: const Duration(seconds: 4),
  );

  void showInfo(
    String message, {
    SnackBarPosition position = SnackBarPosition.top,
  }) => showSnackBar(
    message,
    type: SnackBarType.info,
    position: position,
    duration: const Duration(seconds: 3),
  );

  void showWarning(
    String message, {
    SnackBarPosition position = SnackBarPosition.top,
  }) => showSnackBar(
    message,
    type: SnackBarType.warning,
    position: position,
    duration: const Duration(seconds: 3),
  );

  (Color, IconData, String) _resolveType(SnackBarType type) {
    switch (type) {
      case SnackBarType.success:
        return (const Color(0xFF22C55E), Icons.check_circle_rounded, 'SUCCESS');
      case SnackBarType.error:
        return (const Color(0xFFEF4444), Icons.error_rounded, 'ERROR');
      case SnackBarType.info:
        return (colors.primary, Icons.info_rounded, 'INFO');
      case SnackBarType.warning:
        return (const Color(0xFFF59E0B), Icons.warning_rounded, 'WARNING');
    }
  }
}
