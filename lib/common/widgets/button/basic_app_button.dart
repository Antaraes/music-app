import 'package:flutter/material.dart';
import 'package:flutter_app/core/configs/theme/app_colors.dart';

// Button variant types (like shadcn/ui)
enum ButtonVariant {
  primary,     // Solid green background (default)
  secondary,   // Gray background
  outline,     // Transparent with border
  ghost,       // Transparent, no border
  destructive, // Red for dangerous actions
}

// Button size presets (like shadcn/ui)
enum ButtonSize {
  sm,      // Small: height 40
  md,      // Medium: height 50 (default)
  lg,      // Large: height 60
  xl,      // Extra Large: height 80
  icon,    // Square icon button
}

class BasicAppButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String title;
  final double? height; // Custom height (overrides size)
  final ButtonVariant variant;
  final ButtonSize size; // Size preset
  final IconData? icon; // Optional leading icon
  final bool isLoading; // Loading state
  final double? width; // Custom width

  const BasicAppButton({
    super.key,
    required this.onPressed,
    required this.title,
    this.height,
    this.variant = ButtonVariant.primary,
    this.size = ButtonSize.xl, // Default to xl for backward compatibility
    this.icon,
    this.isLoading = false,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = context.isDarkMode;
    final bool isDisabled = onPressed == null || isLoading;

    // Get button dimensions based on size (can be overridden by height/width params)
    double buttonHeight;
    double horizontalPadding;
    double fontSize;
    double iconSize;
    double borderRadius;

    switch (size) {
      case ButtonSize.sm:
        buttonHeight = 40;
        horizontalPadding = 16;
        fontSize = 14;
        iconSize = 16;
        borderRadius = 20;
        break;
      case ButtonSize.md:
        buttonHeight = 50;
        horizontalPadding = 20;
        fontSize = 15;
        iconSize = 18;
        borderRadius = 25;
        break;
      case ButtonSize.lg:
        buttonHeight = 60;
        horizontalPadding = 24;
        fontSize = 16;
        iconSize = 20;
        borderRadius = 30;
        break;
      case ButtonSize.xl:
        buttonHeight = 80;
        horizontalPadding = 28;
        fontSize = 18;
        iconSize = 22;
        borderRadius = 30;
        break;
      case ButtonSize.icon:
        buttonHeight = 44;
        horizontalPadding = 0;
        fontSize = 16;
        iconSize = 20;
        borderRadius = 22;
        break;
    }

    // Get colors based on variant and theme
    Color backgroundColor;
    Color foregroundColor;
    Color? borderColor;

    switch (variant) {
      case ButtonVariant.primary:
        backgroundColor = isDisabled
            ? (isDark ? Colors.grey.shade800 : Colors.grey.shade300)
            : AppColors.lightPrimary;
        foregroundColor = Colors.white;
        borderColor = null;
        break;

      case ButtonVariant.secondary:
        backgroundColor = isDisabled
            ? (isDark ? Colors.grey.shade900 : Colors.grey.shade200)
            : (isDark ? AppColors.darkSurface : AppColors.lightSurface);
        foregroundColor = isDark ? Colors.white : Colors.black;
        borderColor = null;
        break;

      case ButtonVariant.outline:
        backgroundColor = Colors.transparent;
        foregroundColor = isDark ? Colors.white : Colors.black;
        borderColor = isDark ? Colors.white.withValues(alpha: 0.3) : Colors.black.withValues(alpha: 0.3);
        break;

      case ButtonVariant.ghost:
        backgroundColor = Colors.transparent;
        foregroundColor = isDark ? Colors.white : Colors.black;
        borderColor = null;
        break;

      case ButtonVariant.destructive:
        backgroundColor = isDisabled
            ? (isDark ? Colors.grey.shade800 : Colors.grey.shade300)
            : Colors.red.shade600;
        foregroundColor = Colors.white;
        borderColor = null;
        break;
    }

    // For icon buttons, make width equal to height for square shape
    final double? effectiveWidth = size == ButtonSize.icon
        ? (height ?? buttonHeight)
        : width;

    return SizedBox(
      height: height ?? buttonHeight, // Use custom height or size preset
      width: effectiveWidth,
      child: ElevatedButton(
        onPressed: isDisabled ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          disabledBackgroundColor: backgroundColor,
          disabledForegroundColor: foregroundColor.withValues(alpha: 0.5),
          elevation: 0,
          shadowColor: Colors.transparent,
          side: borderColor != null
              ? BorderSide(color: borderColor, width: 1.5)
              : null,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          padding: size == ButtonSize.icon
              ? EdgeInsets.zero
              : EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 0),
        ),
        child: isLoading
            ? SizedBox(
                height: iconSize,
                width: iconSize,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(foregroundColor),
                ),
              )
            : size == ButtonSize.icon
                ? Icon(icon ?? Icons.add, size: iconSize)
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, size: iconSize),
                        SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: fontSize,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }
}
