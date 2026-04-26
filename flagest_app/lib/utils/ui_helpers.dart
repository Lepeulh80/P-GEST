import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

/// ==========================================
/// 🛠️ UI HELPERS - FlaGest
/// ==========================================
/// Helpers pour animations, transitions et effets visuels
/// ==========================================

class UIHelpers {
  /// Animation de fade in
  static Widget fadeIn({
    required Widget child,
    Duration duration = const Duration(milliseconds: 300),
    Curve curve = Curves.easeOut,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: duration,
      curve: curve,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: child,
        );
      },
      child: child,
    );
  }

  /// Animation de slide from bottom
  static Widget slideFromBottom({
    required Widget child,
    Duration duration = const Duration(milliseconds: 400),
    double offset = 50.0,
  }) {
    return TweenAnimationBuilder<Offset>(
      tween: Tween(begin: Offset(0, offset), end: Offset.zero),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: value,
          child: child,
        );
      },
      child: child,
    );
  }

  /// Animation de scale
  static Widget scaleIn({
    required Widget child,
    Duration duration = const Duration(milliseconds: 300),
    double begin = 0.9,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: begin, end: 1.0),
      duration: duration,
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: child,
        );
      },
      child: child,
    );
  }

  /// Effet de ripple personnalisé
  static Widget rippleEffect({
    required Widget child,
    VoidCallback? onTap,
    BorderRadius? borderRadius,
    Color? color,
  }) {
    return Material(
      color: Colors.transparent,
      borderRadius: borderRadius ?? BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius ?? BorderRadius.circular(AppRadius.lg),
        splashColor: (color ?? AppColors.primary).withOpacity(0.2),
        highlightColor: (color ?? AppColors.primary).withOpacity(0.1),
        child: child,
      ),
    );
  }

  /// Skeleton loader pour chargement
  static Widget skeleton({
    double? width,
    double? height,
    BorderRadius? borderRadius,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: borderRadius ?? BorderRadius.circular(AppRadius.md),
      ),
      child: Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary.withOpacity(0.5)),
        ),
      ),
    );
  }

  /// Divider animé
  static Widget animatedDivider({
    Color? color,
    double thickness = 1,
    double indent = 0,
    double endIndent = 0,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: AppDurations.normal,
      builder: (context, value, child) {
        return Divider(
          color: (color ?? AppColors.divider).withOpacity(value),
          thickness: thickness,
          indent: indent * value,
          endIndent: endIndent * value,
        );
      },
    );
  }

  /// Badge avec animation
  static Widget animatedBadge({
    required String text,
    required Color color,
    IconData? icon,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: AppDurations.slow,
      curve: Curves.elasticOut,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(AppRadius.full),
              border: Border.all(color: color.withOpacity(0.5), width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 14, color: color),
                  const SizedBox(width: 4),
                ],
                Text(
                  text,
                  style: AppTypography.labelSmall.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Card avec effet hover (pour web/desktop)
  static Widget hoverCard({
    required Widget child,
    VoidCallback? onTap,
    double elevation = 4,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: AppDurations.fast,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.1),
              blurRadius: elevation * 2,
              offset: const Offset(0, elevation),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  /// Gradient background décoratif
  static Widget gradientBackground({
    required Widget child,
    LinearGradient? gradient,
    List<Color>? colors,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: gradient ??
            LinearGradient(
              colors: colors ?? [AppColors.primary, AppColors.secondary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
      ),
      child: child,
    );
  }

  /// Glassmorphism effect
  static Widget glassmorphism({
    required Widget child,
    Color? color,
    double blur = 10,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          decoration: BoxDecoration(
            color: (color ?? Colors.white).withOpacity(0.2),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: Colors.white.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }

  /// Show toast/snackbar
  static void showSnackbar({
    required BuildContext context,
    required String message,
    bool isError = false,
    bool isSuccess = false,
    Duration duration = const Duration(seconds: 3),
  }) {
    final color = isError
        ? AppColors.error
        : isSuccess
            ? AppColors.success
            : AppColors.info;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError
                  ? Icons.error_outline
                  : isSuccess
                      ? Icons.check_circle_outline
                      : Icons.info_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: AppTypography.bodyMedium.copyWith(
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        duration: duration,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        margin: const EdgeInsets.all(AppSpacing.md),
      ),
    );
  }

  /// Confetti animation (simple)
  static Widget confetti({int count = 20}) {
    return Stack(
      children: List.generate(count, (index) {
        return Positioned(
          left: (index * 50).toDouble() % 300,
          top: -20 - (index * 30).toDouble(),
          child: TweenAnimationBuilder<Offset>(
            tween: Tween(
              begin: const Offset(0, 0),
              end: Offset((index % 3 - 1).toDouble() * 50, 500),
            ),
            duration: Duration(milliseconds: 1500 + index * 100),
            curve: Curves.easeOut,
            builder: (context, value, child) {
              return Transform.translate(
                offset: value,
                child: child,
              );
            },
            child: Icon(
              Icons.star,
              color: AppColors.categoryColors[index % AppColors.categoryColors.length],
              size: 20,
            ),
          ),
        );
      }),
    );
  }
}
