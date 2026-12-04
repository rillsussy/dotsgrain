import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../domain/models/dot_frame.dart';
import '../../../domain/models/dot_frame_catalog.dart';

/// Resolved pixel-space circle geometry used by both live canvas and offscreen export.
typedef ResolvedDotCircle = ({Offset center, double radius});

/// Builds a 4x5 color matrix combining brightness, contrast, saturation, and warmth (sepia).
abstract final class ColorFilterMatrix {
  static List<double> build({
    required double brightness, // 70..130, 100 = neutral
    required double contrast, // 70..150, 100 = neutral
    required double saturation, // 0..160, 100 = neutral
    required double warmth, // 0..60, 0 = neutral
  }) {
    var m = _identity();
    m = _multiply(_brightnessMatrix(brightness / 100.0), m);
    m = _multiply(_contrastMatrix(contrast / 100.0), m);
    m = _multiply(_saturationMatrix(saturation / 100.0), m);
    if (warmth > 0) {
      m = _multiply(_sepiaMatrix(warmth / 100.0), m);
    }
    return m;
  }

  static List<double> _identity() => <double>[
        1, 0, 0, 0, 0,
        0, 1, 0, 0, 0,
        0, 0, 1, 0, 0,
        0, 0, 0, 1, 0,
      ];

  static List<double> _brightnessMatrix(double factor) => <double>[
        factor, 0, 0, 0, 0,
        0, factor, 0, 0, 0,
        0, 0, factor, 0, 0,
        0, 0, 0, 1, 0,
      ];

  static List<double> _contrastMatrix(double factor) {
    final t = (1.0 - factor) * 128.0;
    return <double>[
      factor, 0, 0, 0, t,
      0, factor, 0, 0, t,
      0, 0, factor, 0, t,
      0, 0, 0, 1, 0,
    ];
  }

  static List<double> _saturationMatrix(double s) {
    const lr = 0.2126;
    const lg = 0.7152;
    const lb = 0.0722;
    final sr = (1.0 - s) * lr;
    final sg = (1.0 - s) * lg;
    final sb = (1.0 - s) * lb;
    return <double>[
      sr + s, sg, sb, 0, 0,
      sr, sg + s, sb, 0, 0,
      sr, sg, sb + s, 0, 0,
      0, 0, 0, 1, 0,
    ];
  }

  static List<double> _sepiaMatrix(double amount) {
    final inv = 1.0 - amount;
    return <double>[
      inv + amount * 0.393, amount * 0.769, amount * 0.189, 0, 0,
      amount * 0.349, inv + amount * 0.686, amount * 0.168, 0, 0,
      amount * 0.272, amount * 0.534, inv + amount * 0.131, 0, 0,
      0, 0, 0, 1, 0,
    ];
  }

  static List<double> _multiply(List<double> a, List<double> b) {
    final out = List<double>.filled(20, 0);
    for (var row = 0; row < 4; row++) {
      for (var col = 0; col < 5; col++) {
        if (col < 4) {
          out[row * 5 + col] =
              a[row * 5 + 0] * b[0 * 5 + col] +
              a[row * 5 + 1] * b[1 * 5 + col] +
              a[row * 5 + 2] * b[2 * 5 + col] +
              a[row * 5 + 3] * b[3 * 5 + col];
        } else {
          out[row * 5 + 4] =
              a[row * 5 + 0] * b[0 * 5 + 4] +
              a[row * 5 + 1] * b[1 * 5 + 4] +
              a[row * 5 + 2] * b[2 * 5 + 4] +
              a[row * 5 + 3] * b[3 * 5 + 4] +
              a[row * 5 + 4];
        }
      }
    }
    return out;
  }
}

/// Draws the selected DotGrain frame overlay or cutout mask onto any Canvas.
class DotMatrixPainter extends CustomPainter {
  const DotMatrixPainter({
    required this.frame,
    this.style = DotOverlayStyle.whiteDots,
    this.opacity = 1.0,
    this.dotSize = 1.0,
    this.patternScale = 1.0,
    this.patternOffset = Offset.zero,
    this.fillFrameBox = false,
    this.includePaperTexture = true,
    this.dotColorOverride,
  });

  final DotFrameType frame;
  final DotOverlayStyle style;
  final double opacity;
  final double dotSize;
  final double patternScale;
  final Offset patternOffset;
  final bool fillFrameBox;
  final bool includePaperTexture;
  final Color? dotColorOverride;

  /// Resolves pixel-space dot circles from [DotFrameCatalog] for any [size].
  static List<ResolvedDotCircle> resolveCircles(
    Size size,
    DotFrameType frame, {
    required double dotSize,
    required double patternScale,
    required Offset patternOffset,
    bool fillFrameBox = false,
  }) {
    if (frame == DotFrameType.clean || size.width <= 0 || size.height <= 0) {
      return const <ResolvedDotCircle>[];
    }

    if (frame.isBitmapMatrix) {
      final pattern = switch (frame) {
        DotFrameType.mountains => DotFrameCatalog.mountains,
        DotFrameType.wildHorse => DotFrameCatalog.wildHorse,
        DotFrameType.oceanWave => DotFrameCatalog.oceanWave,
        DotFrameType.pineForest => DotFrameCatalog.pineForest,
        DotFrameType.crescentMoon => DotFrameCatalog.crescentMoon,
        DotFrameType.soaringBird => DotFrameCatalog.soaringBird,
        DotFrameType.bonsaiTree => DotFrameCatalog.bonsaiTree,
        DotFrameType.lighthouse => DotFrameCatalog.lighthouse,
        _ => DotFrameCatalog.mountains,
      };
      final artSide = fillFrameBox
          ? math.min(size.width * 0.86, size.height * 0.86)
          : math.min(size.width, size.height) * 0.74 * patternScale;
      final cell = artSide / math.max(pattern.cols, pattern.rows);
      final gridWidth = pattern.cols * cell;
      final gridHeight = pattern.rows * cell;
      final center = Offset(
        size.width * (0.5 + patternOffset.dx),
        size.height * (0.5 + patternOffset.dy),
      );
      final originX = center.dx - gridWidth / 2;
      final originY = center.dy - gridHeight / 2;
      final radius = cell * 0.38 * dotSize;

      final resolved = <ResolvedDotCircle>[];
      for (var row = 0; row < pattern.rows; row++) {
        for (var col = 0; col < pattern.cols; col++) {
          if (pattern.hasDot(row, col)) {
            resolved.add((
              center: Offset(
                originX + (col + 0.5) * cell,
                originY + (row + 0.5) * cell,
              ),
              radius: radius,
            ));
          }
        }
      }
      return resolved;
    }

    final catalogCircles = switch (frame) {
      DotFrameType.fiveMoons => DotFrameCatalog.fiveMoons,
      DotFrameType.scattered => DotFrameCatalog.scatteredDots,
      DotFrameType.dotCluster => DotFrameCatalog.dotCluster,
      DotFrameType.moonOrbit => DotFrameCatalog.moonAndOrbit,
      DotFrameType.littleCluster => DotFrameCatalog.littleCluster,
      DotFrameType.dotField => DotFrameCatalog.dotField,
      _ => const <DotCircle>[],
    };

    final double artW;
    final double artH;
    final Offset origin;
    if (fillFrameBox) {
      artW = size.width;
      artH = size.height;
      origin = Offset.zero;
    } else {
      final baseDim = math.min(size.width, size.height);
      artW = baseDim * 0.84 * patternScale;
      artH = artW * 0.72;
      final center = Offset(
        size.width * (0.5 + patternOffset.dx),
        size.height * (0.5 + patternOffset.dy),
      );
      origin = Offset(center.dx - artW / 2, center.dy - artH / 2);
    }

    final minDim = math.min(artW, artH);
    return <ResolvedDotCircle>[
      for (final c in catalogCircles)
        (
          center: Offset(origin.dx + c.x * artW, origin.dy + c.y * artH),
          radius: c.r * minDim * dotSize,
        ),
    ];
  }

  /// Reusable static paint helper so both live UI and offscreen export use identical rendering.
  static void paintOverlay(
    Canvas canvas,
    Size size, {
    required DotFrameType frame,
    required DotOverlayStyle style,
    double opacity = 1.0,
    double dotSize = 1.0,
    double patternScale = 1.0,
    Offset patternOffset = Offset.zero,
    bool fillFrameBox = false,
    bool includePaperTexture = true,
    Color? dotColorOverride,
  }) {
    final clampedOpacity = opacity.clamp(0.0, 1.0);
    if (frame == DotFrameType.clean ||
        clampedOpacity <= 0.0 ||
        size.width <= 0 ||
        size.height <= 0) {
      return;
    }

    final circles = resolveCircles(
      size,
      frame,
      dotSize: dotSize,
      patternScale: patternScale,
      patternOffset: patternOffset,
      fillFrameBox: fillFrameBox,
    );
    if (circles.isEmpty) return;

    final bounds = Offset.zero & size;

    switch (style) {
      case DotOverlayStyle.whiteDots:
      case DotOverlayStyle.darkDots:
        final color = dotColorOverride ??
            (style == DotOverlayStyle.whiteDots
                ? const Color(0xFFFFFFFF)
                : const Color(0xFF231E1A));
        final dotPaint = Paint()
          ..color = color
          ..style = PaintingStyle.fill;

        if (clampedOpacity < 0.999) {
          canvas.saveLayer(
            bounds,
            Paint()..color = Color.fromRGBO(255, 255, 255, clampedOpacity),
          );
          for (final c in circles) {
            canvas.drawCircle(c.center, c.radius, dotPaint);
          }
          canvas.restore();
        } else {
          for (final c in circles) {
            canvas.drawCircle(c.center, c.radius, dotPaint);
          }
        }

      case DotOverlayStyle.paperMask:
      case DotOverlayStyle.darkMask:
        canvas.saveLayer(
          bounds,
          Paint()..color = Color.fromRGBO(255, 255, 255, clampedOpacity),
        );

        if (style == DotOverlayStyle.darkMask) {
          canvas.drawRect(
            bounds,
            Paint()..color = const Color(0xFF141414),
          );
        } else {
          _paintPaperBackdrop(
            canvas,
            size,
            bounds,
            includePaperTexture: includePaperTexture,
          );
        }

        final cutoutPaint = Paint()
          ..blendMode = BlendMode.dstOut
          ..color = Colors.black;
        for (final c in circles) {
          canvas.drawCircle(c.center, c.radius, cutoutPaint);
        }

        if (style == DotOverlayStyle.paperMask) {
          // Composite subtle die-cut rim depth behind the punched paper layer so
          // only the inner rim crescents inside the cutout holes receive shadow.
          canvas.saveLayer(bounds, Paint()..blendMode = BlendMode.dstOver);
          canvas.drawRect(
            bounds,
            Paint()..color = const Color(0x281A1715),
          );
          for (final c in circles) {
            canvas.drawCircle(
              c.center + Offset(c.radius * 0.07, c.radius * 0.09),
              c.radius,
              cutoutPaint,
            );
          }
          canvas.restore();
        }

        canvas.restore();
    }
  }

  static void _paintPaperBackdrop(
    Canvas canvas,
    Size size,
    Rect bounds, {
    required bool includePaperTexture,
  }) {
    final basePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFF2F0EB),
          Color(0xFFECEAE4),
          Color(0xFFE4E0D8),
        ],
        stops: [0.0, 0.5, 1.0],
      ).createShader(bounds);
    canvas.drawRect(bounds, basePaint);

    if (!includePaperTexture) return;

    final minDim = math.min(size.width, size.height);
    final rng = math.Random(9137);
    final areaRatio = (size.width * size.height) / (minDim * minDim);
    final pointCount = (2400 * areaRatio).clamp(1400, 6000).round();
    final fleckSize = math.max(0.7, minDim * 0.0022);

    final darkFlecks = <Offset>[];
    final lightFlecks = <Offset>[];
    for (var i = 0; i < pointCount; i++) {
      final pt = Offset(
        rng.nextDouble() * size.width,
        rng.nextDouble() * size.height,
      );
      if (i.isEven) {
        darkFlecks.add(pt);
      } else {
        lightFlecks.add(pt);
      }
    }

    canvas.drawPoints(
      ui.PointMode.points,
      darkFlecks,
      Paint()
        ..color = const Color(0x162E2821)
        ..strokeWidth = fleckSize
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPoints(
      ui.PointMode.points,
      lightFlecks,
      Paint()
        ..color = const Color(0x24FFFFFF)
        ..strokeWidth = fleckSize
        ..strokeCap = StrokeCap.round,
    );

    final darkFiberPaint = Paint()
      ..color = const Color(0x0D3B332A)
      ..strokeWidth = math.max(0.5, minDim * 0.0014)
      ..strokeCap = StrokeCap.round;
    final lightFiberPaint = Paint()
      ..color = const Color(0x14FFFFFF)
      ..strokeWidth = math.max(0.5, minDim * 0.0014)
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 20; i++) {
      final y = rng.nextDouble() * size.height;
      final x1 = rng.nextDouble() * size.width * 0.72;
      final len = size.width * (0.14 + rng.nextDouble() * 0.34);
      final dy = (rng.nextDouble() - 0.5) * minDim * 0.008;
      canvas.drawLine(
        Offset(x1, y),
        Offset(math.min(size.width, x1 + len), y + dy),
        i.isEven ? darkFiberPaint : lightFiberPaint,
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    paintOverlay(
      canvas,
      size,
      frame: frame,
      style: style,
      opacity: opacity,
      dotSize: dotSize,
      patternScale: patternScale,
      patternOffset: patternOffset,
      fillFrameBox: fillFrameBox,
      includePaperTexture: includePaperTexture,
      dotColorOverride: dotColorOverride,
    );
  }

  @override
  bool shouldRepaint(covariant DotMatrixPainter oldDelegate) {
    return oldDelegate.frame != frame ||
        oldDelegate.style != style ||
        oldDelegate.opacity != opacity ||
        oldDelegate.dotSize != dotSize ||
        oldDelegate.patternScale != patternScale ||
        oldDelegate.patternOffset != patternOffset ||
        oldDelegate.fillFrameBox != fillFrameBox ||
        oldDelegate.includePaperTexture != includePaperTexture ||
        oldDelegate.dotColorOverride != dotColorOverride;
  }
}

/// Procedural film grain layer rendered deterministically so it never flickers on repaint.
class FilmGrainPainter extends CustomPainter {
  const FilmGrainPainter({required this.intensity});

  /// 0.0 to 1.0
  final double intensity;

  static void paintGrain(Canvas canvas, Size size, double intensity) {
    final clamped = intensity.clamp(0.0, 1.0);
    if (clamped <= 0.0) return;

    final rng = math.Random(48201);
    final count = (size.width * size.height / 110).clamp(600, 9000).toInt();
    final dotRadius = math.max(0.75, size.width / 460.0);

    final lightPoints = <Offset>[];
    final darkPoints = <Offset>[];

    for (var i = 0; i < count; i++) {
      final pt = Offset(
        rng.nextDouble() * size.width,
        rng.nextDouble() * size.height,
      );
      if (i.isEven) {
        lightPoints.add(pt);
      } else {
        darkPoints.add(pt);
      }
    }

    final lightPaint = Paint()
      ..color = Color.fromRGBO(255, 255, 255, 0.22 * clamped)
      ..strokeWidth = dotRadius * 1.6
      ..strokeCap = StrokeCap.round;

    final darkPaint = Paint()
      ..color = Color.fromRGBO(0, 0, 0, 0.24 * clamped)
      ..strokeWidth = dotRadius * 1.6
      ..strokeCap = StrokeCap.round;

    canvas.drawPoints(ui.PointMode.points, lightPoints, lightPaint);
    canvas.drawPoints(ui.PointMode.points, darkPoints, darkPaint);
  }

  @override
  void paint(Canvas canvas, Size size) {
    paintGrain(canvas, size, intensity);
  }

  @override
  bool shouldRepaint(covariant FilmGrainPainter oldDelegate) {
    return oldDelegate.intensity != intensity;
  }
}

/// Subtle radial shadow vignette matching the DotGrain studio canvas.
class ShadowVignettePainter extends CustomPainter {
  const ShadowVignettePainter({this.enabled = true});

  final bool enabled;

  static void paintVignette(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final gradient = RadialGradient(
      radius: 0.72,
      stops: const [0.58, 1.0],
      colors: [
        Colors.transparent,
        const Color(0xFF1B1C1C).withValues(alpha: 0.28),
      ],
    );
    final paint = Paint()..shader = gradient.createShader(rect);
    canvas.drawRect(rect, paint);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (!enabled) return;
    paintVignette(canvas, size);
  }

  @override
  bool shouldRepaint(covariant ShadowVignettePainter oldDelegate) {
    return oldDelegate.enabled != enabled;
  }
}
