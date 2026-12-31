import 'package:flutter/material.dart';

/// Unified motion tokens used across the app for calm, photophobia-friendly
/// transitions without bounce, overshoot, or looping chrome.
abstract final class AppMotion {
  static const Curve curve = Cubic(0.22, 1.0, 0.36, 1.0);
  static const Curve exitCurve = Cubic(0.4, 0.0, 1.0, 1.0);

  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 220);
  static const Duration medium = Duration(milliseconds: 340);
  static const Duration slow = Duration(milliseconds: 450);

  /// Brief pause after an inline action confirms before collapsing/dismissing.
  static const Duration confirmHold = Duration(milliseconds: 850);

  static const double pressScale = 0.98;
  static const double riseOffset = 0.035;

  /// Shared calm page route transition (fade + subtle horizontal slide).
  static Route<T> route<T>(Widget page, {bool fullscreenDialog = false}) {
    return PageRouteBuilder<T>(
      fullscreenDialog: fullscreenDialog,
      transitionDuration: medium,
      reverseTransitionDuration: normal,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        if (fullscreenDialog || MediaQuery.disableAnimationsOf(context)) {
          return child;
        }
        final incoming = CurvedAnimation(
          parent: animation,
          curve: curve,
          reverseCurve: exitCurve,
        );
        final fade = CurvedAnimation(
          parent: animation,
          curve: const Interval(0.0, 0.8, curve: curve),
          reverseCurve: exitCurve,
        );
        final slide = Tween<Offset>(
          begin: const Offset(0.05, 0),
          end: Offset.zero,
        ).animate(incoming);
        final scale = Tween<double>(begin: 0.988, end: 1.0).animate(incoming);

        return FadeTransition(
          opacity: fade,
          child: SlideTransition(
            position: slide,
            child: ScaleTransition(
              scale: scale,
              alignment: Alignment.centerRight,
              child: child,
            ),
          ),
        );
      },
    );
  }
}
