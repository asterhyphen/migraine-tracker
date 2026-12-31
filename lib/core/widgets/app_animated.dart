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
    final effectiveReverse = reduced ? Duration.zero : AppMotion.exit;

    return AnimatedSize(
      duration: effectiveDuration,
      curve: AppMotion.curve,
      alignment: alignment,
      clipBehavior: Clip.none,
      child: AnimatedSwitcher(
        duration: effectiveDuration,
        reverseDuration: effectiveReverse,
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

/// Interruptible expand/collapse container that keeps its child mounted during
/// exit so opacity and height fade out cleanly in sync.
class AppCollapsible extends StatefulWidget {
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
  State<AppCollapsible> createState() => _AppCollapsibleState();
}

class _AppCollapsibleState extends State<AppCollapsible>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _curved;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
      reverseDuration: AppMotion.exit,
      value: widget.visible ? 1.0 : 0.0,
    )..addStatusListener((_) {
        if (mounted) setState(() {});
      });
    _curved = CurvedAnimation(
      parent: _controller,
      curve: AppMotion.curve,
      reverseCurve: AppMotion.exitCurve,
    );
  }

  @override
  void didUpdateWidget(covariant AppCollapsible oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }
    if (oldWidget.visible != widget.visible) {
      final reduced = MediaQuery.disableAnimationsOf(context);
      if (reduced) {
        _controller.value = widget.visible ? 1.0 : 0.0;
      } else if (widget.visible) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.visible || _controller.isAnimating;
    return ClipRect(
      child: SizeTransition(
        sizeFactor: _curved,
        alignment: Alignment.topCenter,
        child: FadeTransition(
          opacity: _curved,
          child: ExcludeFocus(
            excluding: !widget.visible,
            child: IgnorePointer(
              ignoring: !widget.visible,
              child: TickerMode(
                enabled: active,
                child: widget.child,
              ),
            ),
          ),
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
    final reduced = MediaQuery.disableAnimationsOf(context);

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
            tween: Tween(begin: reduced ? 1.0 : 0.92, end: 1.0),
            duration: reduced ? Duration.zero : AppMotion.normal,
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

/// Subtle one-shot fade + rise entrance for pushed/onboarding content.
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
