import 'package:flutter/material.dart';
import 'package:migraine_tracker/core/theme/app_motion.dart';
import 'package:migraine_tracker/core/theme/app_theme.dart';

enum AppSnackBarTone { success, error, info }

class AppSnackBar {
  static void showSuccess(
    BuildContext context, {
    String? title,
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) {
    _show(
      context,
      tone: AppSnackBarTone.success,
      title: title ?? 'Saved',
      message: message,
      duration: duration,
    );
  }

  static void showError(
    BuildContext context, {
    String? title,
    required String message,
    Duration duration = const Duration(seconds: 4),
  }) {
    _show(
      context,
      tone: AppSnackBarTone.error,
      title: title ?? 'Something went wrong',
      message: message,
      duration: duration,
    );
  }

  static void showInfo(
    BuildContext context, {
    String? title,
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) {
    _show(
      context,
      tone: AppSnackBarTone.info,
      title: title ?? 'Notice',
      message: message,
      duration: duration,
    );
  }

  static void _show(
    BuildContext context, {
    required AppSnackBarTone tone,
    required String title,
    required String message,
    required Duration duration,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.transparent,
          elevation: 0,
          padding: EdgeInsets.zero,
          duration: duration,
          content: _SnackBarCard(tone: tone, title: title, message: message),
        ),
      );
  }
}

class _SnackBarCard extends StatefulWidget {
  const _SnackBarCard({
    required this.tone,
    required this.title,
    required this.message,
  });

  final AppSnackBarTone tone;
  final String title;
  final String message;

  @override
  State<_SnackBarCard> createState() => _SnackBarCardState();
}

class _SnackBarCardState extends State<_SnackBarCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _lift;
  late final Animation<double> _scale;
  late final Animation<double> _iconScale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.normal,
    )..forward();
    final curved = CurvedAnimation(parent: _controller, curve: AppMotion.curve);
    _fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.80, curve: AppMotion.curve),
    );
    _lift = Tween<double>(begin: 12, end: 0).animate(curved);
    _scale = Tween<double>(begin: 0.97, end: 1.0).animate(curved);
    _iconScale = Tween<double>(begin: 0.92, end: 1.0).animate(curved);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final accent = switch (widget.tone) {
      AppSnackBarTone.success => scheme.positive,
      AppSnackBarTone.error => scheme.severe,
      AppSnackBarTone.info => scheme.tertiary,
    };
    final icon = switch (widget.tone) {
      AppSnackBarTone.success => Icons.check_circle_rounded,
      AppSnackBarTone.error => Icons.error_outline_rounded,
      AppSnackBarTone.info => Icons.info_outline_rounded,
    };
    final cardColor = isDark ? scheme.raisedSurface : scheme.surface;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final content = Opacity(
          opacity: _fade.value.clamp(0, 1),
          child: child,
        );
        if (reduced) return content;
        return Transform.translate(
          offset: Offset(0, _lift.value),
          child: Transform.scale(
            scale: _scale.value,
            alignment: Alignment.bottomCenter,
            child: content,
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: accent.withValues(alpha: isDark ? 0.30 : 0.24),
          ),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Transform.scale(
                scale: reduced ? 1.0 : _iconScale.value,
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 18, color: accent),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.message,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.secondaryText,
                        fontSize: 12,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
