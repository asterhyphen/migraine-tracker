import 'package:flutter/material.dart';
import 'package:migraine_tracker/core/theme/app_motion.dart';

/// Smoothly switches between state views (e.g. action buttons -> confirmed
/// state, loading -> loaded) with a unified fade, subtle slide, and height
/// morph. Respects reduced-motion settings.
class AppStateSwitcher extends StatelessWidget {
  const AppStateSwitcher({
    super.key,
    required this.child,
    this.duration = AppMotion.medium,
    this.alignment = Alignment.topCenter,
    this.switchSlideY = 0.06,
  });

  final Widget child;
  final Duration duration;
  final AlignmentGeometry alignment;
  final double switchSlideY;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final effectiveDuration = reduced ? Duration.zero : duration;

    return AnimatedSize(
      duration: effectiveDuration,
      curve: AppMotion.curve,
      alignment: alignment,
      clipBehavior: Clip.none,
      child: AnimatedSwitcher(
        duration: effectiveDuration,
        switchInCurve: AppMotion.curve,
        switchOutCurve: AppMotion.exitCurve,
        layoutBuilder: (currentChild, previousChildren) {
          return Stack(
            alignment: alignment,
            children: [
              ...previousChildren,
              ?currentChild,
            ],
          );
        },
        transitionBuilder: (child, animation) {
          if (reduced) return child;
          final slide = Tween<Offset>(
            begin: Offset(0, switchSlideY),
            end: Offset.zero,
          ).animate(animation);
          final scale = Tween<double>(begin: 0.985, end: 1.0).animate(animation);
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: slide,
              child: ScaleTransition(scale: scale, child: child),
            ),
          );
        },
        child: child,
      ),
    );
  }
}

/// Collapses or expands a widget smoothly using opacity and size animation.
class AppCollapsible extends StatelessWidget {
  const AppCollapsible({
    super.key,
    required this.visible,
    required this.child,
    this.duration = AppMotion.medium,
  });

  final bool visible;
  final Widget child;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final effectiveDuration = reduced ? Duration.zero : duration;

    return ClipRect(
      child: AnimatedSize(
        duration: effectiveDuration,
        curve: AppMotion.curve,
        alignment: Alignment.topCenter,
        child: AnimatedOpacity(
          duration: effectiveDuration,
          curve: AppMotion.curve,
          opacity: visible ? 1.0 : 0.0,
          child: visible
              ? IgnorePointer(ignoring: false, child: child)
              : const SizedBox(width: double.infinity, height: 0),
        ),
      ),
    );
  }
}

/// Tactile press scale down (0.98) for interactive cards and surfaces.
class AppPressScale extends StatefulWidget {
  const AppPressScale({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
  });

  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius borderRadius;

  @override
  State<AppPressScale> createState() => _AppPressScaleState();
}

class _AppPressScaleState extends State<AppPressScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.onTap == null) return widget.child;
    final reduced = MediaQuery.disableAnimationsOf(context);

    return AnimatedScale(
      scale: (!reduced && _pressed) ? AppMotion.pressScale : 1.0,
      duration: AppMotion.fast,
      curve: AppMotion.curve,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: widget.borderRadius,
          onTap: widget.onTap,
          onHighlightChanged: _setPressed,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Calm confirmation row shown inline after marking an outcome or status.
class AppConfirmationBanner extends StatelessWidget {
  const AppConfirmationBanner({
    super.key,
    required this.label,
    required this.color,
    this.subtitle,
    this.icon = Icons.check_circle_rounded,
  });

  final String label;
  final String? subtitle;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.24)),
      ),
      child: Row(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.72, end: 1.0),
            duration: AppMotion.normal,
            curve: AppMotion.curve,
            builder: (context, value, child) {
              return Transform.scale(scale: value, child: child);
            },
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurface.withValues(alpha: 0.65),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Subtle one-shot fade + 8px rise entrance for page content.
class AppEntrance extends StatefulWidget {
  const AppEntrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = AppMotion.medium,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;

  @override
  State<AppEntrance> createState() => _AppEntranceState();
}

class _AppEntranceState extends State<AppEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    final curved = CurvedAnimation(parent: _controller, curve: AppMotion.curve);
    _opacity = curved;
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.025),
      end: Offset.zero,
    ).animate(curved);
    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      Future<void>.delayed(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}
