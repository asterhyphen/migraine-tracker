import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_motion.dart';

class AppTheme {
  const AppTheme._();

  static const _pageTransitions = PageTransitionsTheme(
    builders: {
      TargetPlatform.android: _MigrainePageTransitionsBuilder(),
      TargetPlatform.iOS: _MigrainePageTransitionsBuilder(),
      TargetPlatform.macOS: _MigrainePageTransitionsBuilder(),
      TargetPlatform.windows: _MigrainePageTransitionsBuilder(),
      TargetPlatform.linux: _MigrainePageTransitionsBuilder(),
      TargetPlatform.fuchsia: _MigrainePageTransitionsBuilder(),
    },
  );

  static const darkBackground = Color(0xFF090D14);
  static const lightBackground = Color(0xFFF6F8FB);

  static const darkScheme = ColorScheme.dark(
    primary: Color(0xFF5AE4A8),
    secondary: Color(0xFFE5A94C),
    tertiary: Color(0xFF7B9BFF),
    surface: Color(0xFF111927),
    error: Color(0xFFE56A75),
    onPrimary: Color(0xFF04140F),
    onSecondary: Color(0xFF1E1300),
    onSurface: Color(0xFFE8EEF8),
    onError: Color(0xFF2E0207),
  );

  static const lightScheme = ColorScheme.light(
    primary: Color(0xFF0B826D),
    secondary: Color(0xFFC2740A),
    tertiary: Color(0xFF3B6FE8),
    surface: Color(0xFFFFFFFF),
    error: Color(0xFFC8323B),
    onPrimary: Color(0xFFFFFFFF),
    onSecondary: Color(0xFFFFFFFF),
    onSurface: Color(0xFF161F2E),
    onError: Color(0xFFFFFFFF),
  );

  static const birthdayPrimary = Color(0xFFFF8A3D);
  static const birthdaySecondary = Color(0xFFE8B54C);
  static const birthdayTertiary = Color(0xFFD96FB6);

  static ThemeData dark() {
    return _build(
      brightness: Brightness.dark,
      scheme: darkScheme,
      scaffoldBackground: darkBackground,
      baseTextTheme: ThemeData.dark().textTheme,
      inputFill: const Color(0xFF162132),
      hintAlpha: 0.48,
      labelAlpha: 0.72,
      borderAlpha: 0.10,
      focusedBorderAlpha: 0.72,
      cardBorderAlpha: 0.08,
      chipBackground: const Color(0xFF162132),
      chipSelectedAlpha: 0.20,
      chipDisabled: darkScheme.surface.withValues(alpha: 0.50),
      outlinedBorderAlpha: 0.14,
    );
  }

  static ThemeData light() {
    return _build(
      brightness: Brightness.light,
      scheme: lightScheme,
      scaffoldBackground: lightBackground,
      baseTextTheme: ThemeData.light().textTheme,
      inputFill: const Color(0xFFEDF2F7),
      hintAlpha: 0.45,
      labelAlpha: 0.70,
      borderAlpha: 0.10,
      focusedBorderAlpha: 0.80,
      cardBorderAlpha: 0.09,
      chipBackground: lightScheme.surface,
      chipSelectedAlpha: 0.16,
      chipDisabled: lightScheme.onSurface.withValues(alpha: 0.05),
      outlinedBorderAlpha: 0.16,
    );
  }

  static ThemeData birthday(BuildContext context) {
    final base = Theme.of(context);
    final birthdayScheme = base.colorScheme.copyWith(
      primary: birthdayPrimary,
      secondary: birthdaySecondary,
      tertiary: birthdayTertiary,
    );
    return base.copyWith(
      colorScheme: birthdayScheme,
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: birthdayScheme.surface,
        foregroundColor: birthdayScheme.onSurface,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: birthdayScheme.primary,
          foregroundColor: birthdayScheme.onPrimary,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      bottomNavigationBarTheme: base.bottomNavigationBarTheme.copyWith(
        selectedItemColor: birthdayScheme.primary,
      ),
    );
  }

  static ThemeData _build({
    required Brightness brightness,
    required ColorScheme scheme,
    required Color scaffoldBackground,
    required TextTheme baseTextTheme,
    required Color inputFill,
    required double hintAlpha,
    required double labelAlpha,
    required double borderAlpha,
    required double focusedBorderAlpha,
    required double cardBorderAlpha,
    required Color chipBackground,
    required double chipSelectedAlpha,
    required Color chipDisabled,
    required double outlinedBorderAlpha,
  }) {
    final baseText = GoogleFonts.plusJakartaSansTextTheme(
      baseTextTheme,
    ).apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);

    final TextTheme textTheme;
    if (brightness == Brightness.dark) {
      textTheme = GoogleFonts.spaceGroteskTextTheme(baseText).copyWith(
        displayLarge: GoogleFonts.spaceGrotesk(
          fontSize: 32,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.6,
          color: scheme.onSurface,
        ),
        displayMedium: GoogleFonts.spaceGrotesk(
          fontSize: 26,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
          color: scheme.onSurface,
        ),
        titleLarge: GoogleFonts.spaceGrotesk(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          color: scheme.onSurface,
        ),
        titleMedium: GoogleFonts.spaceGrotesk(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.0,
          color: scheme.onSurface,
        ),
        titleSmall: GoogleFonts.spaceGrotesk(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.0,
          color: scheme.onSurface,
        ),
      );
    } else {
      textTheme = GoogleFonts.manropeTextTheme(baseText).copyWith(
        displayLarge: GoogleFonts.manrope(
          fontSize: 32,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.6,
          color: scheme.onSurface,
        ),
        displayMedium: GoogleFonts.manrope(
          fontSize: 26,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
          color: scheme.onSurface,
        ),
        titleLarge: GoogleFonts.manrope(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          color: scheme.onSurface,
        ),
        titleMedium: GoogleFonts.manrope(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.0,
          color: scheme.onSurface,
        ),
        titleSmall: GoogleFonts.manrope(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.0,
          color: scheme.onSurface,
        ),
      );
    }

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBackground,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBackground,
        surfaceTintColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: scheme.onSurface.withValues(alpha: cardBorderAlpha),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.onSurface.withValues(alpha: 0.08),
        thickness: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        hintStyle: TextStyle(
          color: scheme.onSurface.withValues(alpha: hintAlpha),
          fontWeight: FontWeight.w500,
        ),
        labelStyle: TextStyle(
          color: scheme.onSurface.withValues(alpha: labelAlpha),
          fontWeight: FontWeight.w600,
        ),
        border: _inputBorder(scheme, borderAlpha),
        enabledBorder: _inputBorder(scheme, borderAlpha),
        focusedBorder: _inputBorder(scheme, focusedBorderAlpha, focused: true),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: chipBackground,
        selectedColor: scheme.primary,
        disabledColor: chipDisabled,
        checkmarkColor: scheme.onPrimary,
        side: BorderSide(color: scheme.onSurface.withValues(alpha: 0.15)),
        labelStyle: TextStyle(color: scheme.onSurface),
        secondaryLabelStyle: TextStyle(
          color: scheme.onPrimary,
          fontWeight: FontWeight.w700,
        ),
        brightness: brightness,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.onSurface,
          side: BorderSide(
            color: scheme.onSurface.withValues(alpha: outlinedBorderAlpha),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        contentTextStyle: TextStyle(color: scheme.onSurface),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: scheme.surface,
        elevation: 0,
        selectedItemColor: scheme.primary,
        unselectedItemColor: scheme.onSurface.withValues(alpha: 0.56),
        selectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        type: BottomNavigationBarType.fixed,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.onSurface.withValues(alpha: 0.08)),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      pageTransitionsTheme: _pageTransitions,
    );
  }

  static OutlineInputBorder _inputBorder(
    ColorScheme scheme,
    double alpha, {
    bool focused = false,
  }) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(
        color: (focused ? scheme.primary : scheme.onSurface).withValues(
          alpha: alpha,
        ),
      ),
    );
  }
}

extension AppThemeColors on ColorScheme {
  bool get _isDark => brightness == Brightness.dark;

  Color get cardSurface => surface;
  Color get softSurface => surface;
  Color get raisedSurface =>
      _isDark ? const Color(0xFF162132) : const Color(0xFFEDF2F7);
  Color get hairline => onSurface.withValues(alpha: _isDark ? 0.08 : 0.09);
  Color get subtleBorder => hairline;
  Color get secondaryText => onSurface.withValues(alpha: _isDark ? 0.72 : 0.68);
  Color get mutedText => onSurface.withValues(alpha: _isDark ? 0.58 : 0.56);
  Color get faintTrack => onSurface.withValues(alpha: _isDark ? 0.10 : 0.08);
  Color get chartAxis => onSurface.withValues(alpha: _isDark ? 0.14 : 0.12);
  Color get chartFill => primary.withValues(alpha: _isDark ? 0.14 : 0.10);
  Color get chartLine => primary;
  Color get chartPoint => primary;

  /// Toned semantic palette aligned with photophobia-safe dark/light ramps.
  Color get positive =>
      _isDark ? const Color(0xFF4CC38A) : const Color(0xFF0B826D);
  Color get caution =>
      _isDark ? const Color(0xFFE5A94C) : const Color(0xFFC2740A);
  Color get severe =>
      _isDark ? const Color(0xFFE56A75) : const Color(0xFFC8323B);

  Color severityColor(int intensity) {
    if (intensity >= 7) return severe;
    if (intensity >= 4) return caution;
    return positive;
  }

  List<Color> get barGradient => [primary, primary];
}

class _MigrainePageTransitionsBuilder extends PageTransitionsBuilder {
  const _MigrainePageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (route.fullscreenDialog || MediaQuery.disableAnimationsOf(context)) {
      return child;
    }

    final incomingAnimation = CurvedAnimation(
      parent: animation,
      curve: AppMotion.curve,
      reverseCurve: AppMotion.exitCurve,
    );
    final outgoingAnimation = CurvedAnimation(
      parent: secondaryAnimation,
      curve: AppMotion.curve,
      reverseCurve: AppMotion.curve,
    );

    final incomingOffset = Tween<Offset>(
      begin: const Offset(0.06, 0),
      end: Offset.zero,
    ).animate(incomingAnimation);
    final outgoingOffset = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(-0.025, 0),
    ).animate(outgoingAnimation);
    final fade = Tween<double>(begin: 0.0, end: 1.0).animate(incomingAnimation);
    final scale = Tween<double>(
      begin: 0.99,
      end: 1.0,
    ).animate(incomingAnimation);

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
}
