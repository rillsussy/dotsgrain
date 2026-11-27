import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Exact DotGrain dark studio color tokens from the design system.
abstract final class DotGrainColors {
  static const Color accent = Color(0xFFD71921);
  static const Color primary = Color(0xFFFF5C62);
  static const Color onPrimary = Color(0xFF141414);
  static const Color primaryContainer = Color(0xFFD71921);
  static const Color onPrimaryContainer = Color(0xFFFFFFFF);

  static const Color secondary = Color(0xFFA3A3A3);
  static const Color onSecondary = Color(0xFF141414);
  static const Color secondaryContainer = Color(0xFF2B2B2B);
  static const Color onSecondaryContainer = Color(0xFFE5E5E5);

  static const Color background = Color(0xFF141414);
  static const Color surface = Color(0xFF141414);
  static const Color surfaceDim = Color(0xFF0F0F0F);
  static const Color surfaceBright = Color(0xFF2E2E2E);
  static const Color surfaceContainerLowest = Color(0xFF0D0D0D);
  static const Color surfaceContainerLow = Color(0xFF1B1B1B);
  static const Color surfaceContainer = Color(0xFF222222);
  static const Color surfaceContainerHigh = Color(0xFF2A2A2A);
  static const Color surfaceContainerHighest = Color(0xFF333333);

  static const Color onSurface = Color(0xFFF2F2F2);
  static const Color onSurfaceVariant = Color(0xFF9E9E9E);
  static const Color outline = Color(0xFF757575);
  static const Color outlineVariant = Color(0xFF2E2E2E);

  static const Color inverseSurface = Color(0xFFF2F2F2);
  static const Color inverseOnSurface = Color(0xFF141414);
}

abstract final class DotGrainSpacing {
  static const double gutterXs = 4;
  static const double gutterSm = 8;
  static const double gutterMd = 12;
  static const double gutterLg = 16;
  static const double gutterXl = 24;
  static const double section = 32;
  static const double pageMargin = 16;
}

abstract final class DotGrainRadii {
  static const double sm = 4;
  static const double regular = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double full = 9999;
}

abstract final class DotGrainTypography {
  static TextStyle _doto({
    required double fontSize,
    required double height,
    required FontWeight fontWeight,
    double letterSpacing = 0,
    Color? color,
    bool tabular = false,
  }) {
    final base = TextStyle(
      fontSize: fontSize,
      height: height / fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      color: color ?? DotGrainColors.onSurface,
      fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
    );
    try {
      return GoogleFonts.doto(textStyle: base);
    } catch (_) {
      return base.copyWith(fontFamily: 'monospace');
    }
  }

  static TextStyle headlineMd({Color? color}) => _doto(
        fontSize: 20,
        height: 24,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle titleMd({Color? color}) => _doto(
        fontSize: 16,
        height: 22,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle bodyMd({Color? color}) => _doto(
        fontSize: 14,
        height: 20,
        fontWeight: FontWeight.w500,
        color: color,
      );

  static TextStyle labelLg({Color? color}) => _doto(
        fontSize: 14,
        height: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: color,
      );

  static TextStyle labelSm({Color? color}) => _doto(
        fontSize: 12,
        height: 16,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.2,
        color: color,
      );

  static TextStyle monoMd({Color? color}) => _doto(
        fontSize: 13,
        height: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: color,
        tabular: true,
      );

  static TextStyle monoSm({Color? color}) => _doto(
        fontSize: 11,
        height: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.3,
        color: color,
        tabular: true,
      );
}

ThemeData buildDotGrainTheme() {
  const colorScheme = ColorScheme.dark(
    primary: DotGrainColors.primary,
    onPrimary: DotGrainColors.onPrimary,
    primaryContainer: DotGrainColors.primaryContainer,
    onPrimaryContainer: DotGrainColors.onPrimaryContainer,
    secondary: DotGrainColors.secondary,
    onSecondary: DotGrainColors.onSecondary,
    secondaryContainer: DotGrainColors.secondaryContainer,
    onSecondaryContainer: DotGrainColors.onSecondaryContainer,
    surface: DotGrainColors.surface,
    onSurface: DotGrainColors.onSurface,
    onSurfaceVariant: DotGrainColors.onSurfaceVariant,
    outline: DotGrainColors.outline,
    outlineVariant: DotGrainColors.outlineVariant,
    inverseSurface: DotGrainColors.inverseSurface,
    onInverseSurface: DotGrainColors.inverseOnSurface,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: DotGrainColors.surface,
    canvasColor: DotGrainColors.surface,
    splashColor: DotGrainColors.primary.withValues(alpha: 0.12),
    highlightColor: Colors.transparent,
    sliderTheme: SliderThemeData(
      activeTrackColor: DotGrainColors.primary,
      inactiveTrackColor: DotGrainColors.surfaceContainerHighest,
      thumbColor: DotGrainColors.primary,
      overlayColor: DotGrainColors.primary.withValues(alpha: 0.18),
      trackHeight: 6,
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
    ),
  );
}
