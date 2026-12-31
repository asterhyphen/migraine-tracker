import 'package:flutter/material.dart';

/// Unified motion tokens used across the app for calm, photophobia-friendly
/// transitions without bounce, overshoot, or looping chrome.
abstract final class AppMotion {
  static const Curve curve = Cubic(0.23, 1.0, 0.32, 1.0);
  static const Curve exitCurve = Cubic(0.23, 1.0, 0.32, 1.0);

  static const Duration fast = Duration(milliseconds: 150);
  static const Duration exit = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 220);
  static const Duration medium = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 300);

  /// Brief pause after an inline action confirms before collapsing/dismissing.
  static const Duration confirmHold = Duration(milliseconds: 850);

  static const double pressScale = 0.98;

  /// Shared route transition builder used by both [route] and [AppTheme].
  static Widget buildRouteTransition(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child, {
    bool fullscreenDialog = false,
  }) {
    if (fullscreenDialog || MediaQuery.disableAnimationsOf(context)) {
      return child;
    }
    final incoming = CurvedAnimation(
      parent: animation,
      curve: curve,
      reverseCurve: exitCurve,
    );
    final outgoing = CurvedAnimation(
      parent: secondaryAnimation,
      curve: curve,
      reverseCurve: exitCurve,
    );
    final fade = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.0, 0.8, curve: curve),
      reverseCurve: exitCurve,
    );
    final incomingOffset = Tween<Offset>(
      begin: const Offset(0.05, 0),
      end: Offset.zero,
    ).animate(incoming);
    final outgoingOffset = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(-0.025, 0),
    ).animate(outgoing);
    final scale = Tween<double>(begin: 0.988, end: 1.0).animate(incoming);

    return SlideTransition(
      position: outgoingOffset,
      child: SlideTransition(
        position: incomingOffset,
        child: FadeTransition(
          opacity: fade,
          child: ScaleTransition(
            scale: scale,
            alignment: Alignment.centerRight,
            child: child,
          ),
        ),
      ),
    );
  }

  /// Shared calm page route transition (fade + subtle horizontal slide).
  static Route<T> route<T>(Widget page, {bool fullscreenDialog = false}) {
    return PageRouteBuilder<T>(
      fullscreenDialog: fullscreenDialog,
      transitionDuration: medium,
      reverseTransitionDuration: exit,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          buildRouteTransition(
            context,
            animation,
            secondaryAnimation,
            child,
            fullscreenDialog: fullscreenDialog,
          ),
    );
  }
}
