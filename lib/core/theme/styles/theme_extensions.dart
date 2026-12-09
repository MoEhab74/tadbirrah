import 'package:flutter/material.dart';
import 'package:tadbirrah/core/theme/styles/app_colors.dart';

/// Adaptive Egyptian Clay & Terracotta color helpers for Light & Dark modes.
extension TadbirrahThemeX on BuildContext {
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  /// Main page/sheet background
  Color get scaffoldBg =>
      isDarkMode ? AppColors.backgroundDark : AppColors.surface;

  /// Elevated card surface (white in light, warm espresso in dark)
  Color get cardBg =>
      isDarkMode ? AppColors.surfaceDark : AppColors.surfaceContainerLowest;

  /// Soft tinted pill/container surface
  Color get softSurface =>
      isDarkMode ? const Color(0xFF2F231E) : AppColors.surfaceContainerLow;

  /// Medium clay surface (segmented toggle track, icon boxes)
  Color get containerSurface =>
      isDarkMode ? const Color(0xFF47362F) : AppColors.surfaceContainer;

  /// Highlighted clay icon container
  Color get highSurface =>
      isDarkMode ? const Color(0xFF4D3A33) : AppColors.surfaceContainerHigh;

  /// Primary text color
  Color get textPrimary =>
      isDarkMode ? AppColors.textPrimaryDark : AppColors.onSurface;

  /// Secondary / muted text color
  Color get textSecondary =>
      isDarkMode ? AppColors.textSecondaryDark : AppColors.onSurfaceVariant;

  /// Primary brand accent (brighter warm terracotta in dark mode for contrast)
  Color get accentPrimary =>
      isDarkMode ? AppColors.inversePrimary : AppColors.primary;

  /// Secondary brand accent
  Color get accentSecondary =>
      isDarkMode ? AppColors.secondaryFixedDim : AppColors.secondary;

  /// Subtle hairline border color
  Color get cardBorder => isDarkMode
      ? AppColors.outlineVariant.withValues(alpha: 0.18)
      : AppColors.outlineVariant.withValues(alpha: 0.45);

  /// Subtle divider color
  Color get subtleDivider => isDarkMode
      ? AppColors.outlineVariant.withValues(alpha: 0.16)
      : AppColors.outlineVariant.withValues(alpha: 0.35);

  /// Olive badge background
  Color get oliveBadgeBg => isDarkMode
      ? AppColors.tertiary.withValues(alpha: 0.35)
      : AppColors.tertiaryFixed.withValues(alpha: 0.72);

  /// Olive badge text
  Color get oliveBadgeText => isDarkMode
      ? AppColors.tertiaryFixed
      : AppColors.onTertiaryFixedVariant;
}
