import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

enum AppButtonVariant { primary, outline, soft, ghost, danger }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.expand = false,
    this.height = 48,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool isLoading;
  final bool expand;
  final double height;

  @override
  Widget build(BuildContext context) {
    final child = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: AlwaysStoppedAnimation<Color>(_foreground(context)),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: 8),
                Icon(trailingIcon, size: 18),
              ],
            ],
          );

    final style = _style(context);
    final button = switch (variant) {
      AppButtonVariant.primary => ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: style,
        child: child,
      ),
      AppButtonVariant.outline => OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: style,
        child: child,
      ),
      AppButtonVariant.soft => ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: style,
        child: child,
      ),
      AppButtonVariant.ghost => TextButton(
        onPressed: isLoading ? null : onPressed,
        style: style,
        child: child,
      ),
      AppButtonVariant.danger => ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: style,
        child: child,
      ),
    };

    if (expand) {
      return SizedBox(width: double.infinity, height: height, child: button);
    }
    return SizedBox(height: height, child: button);
  }

  Color _foreground(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return switch (variant) {
      AppButtonVariant.primary => Colors.white,
      AppButtonVariant.outline => isDark ? Colors.white : AppColors.navy,
      AppButtonVariant.soft => AppColors.primaryDark,
      AppButtonVariant.ghost => AppColors.primaryDark,
      AppButtonVariant.danger => Colors.white,
    };
  }

  ButtonStyle _style(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    return switch (variant) {
      AppButtonVariant.primary => ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.white,
        minimumSize: Size(0, height),
        elevation: 0,
        shape: baseShape,
      ),
      AppButtonVariant.outline => OutlinedButton.styleFrom(
        foregroundColor: isDark ? Colors.white : AppColors.navy,
        minimumSize: Size(0, height),
        side: BorderSide(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
        shape: baseShape,
        backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
      ),
      AppButtonVariant.soft => ElevatedButton.styleFrom(
        backgroundColor: isDark
            ? AppColors.primaryDark.withValues(alpha: 0.15)
            : AppColors.primaryLight,
        foregroundColor: isDark
            ? const Color(0xFF6CE9A6)
            : AppColors.primaryDark,
        minimumSize: Size(0, height),
        elevation: 0,
        shape: baseShape,
      ),
      AppButtonVariant.ghost => TextButton.styleFrom(
        foregroundColor: AppColors.primaryDark,
        minimumSize: Size(0, height),
        shape: baseShape,
      ),
      AppButtonVariant.danger => ElevatedButton.styleFrom(
        backgroundColor: AppColors.error,
        foregroundColor: Colors.white,
        minimumSize: Size(0, height),
        elevation: 0,
        shape: baseShape,
      ),
    };
  }
}
