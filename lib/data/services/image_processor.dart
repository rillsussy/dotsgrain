import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

import '../../domain/models/dot_frame.dart';
import '../../domain/models/export_config.dart';
import '../../domain/models/photo_edit_state.dart';
import '../../ui/core/widgets/dot_matrix_painter.dart';

/// Offscreen image renderer and encoder for PNG, JPG, and TIFF exports.
class ImageProcessor {
  const ImageProcessor();

  /// Reads natural pixel dimensions of encoded image bytes.
  Future<(int width, int height)> decodeDimensions(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    final width = frame.image.width;
    final height = frame.image.height;
    frame.image.dispose();
    codec.dispose();
    return (width, height);
  }

  /// Renders the edited photo (color matrix + film grain + conditional vignette + dot matrix)
  /// at the requested export scale and encodes it as PNG, JPG, or TIFF.
  Future<Uint8List> renderAndEncode({
    required PhotoEditState state,
    required ExportConfig config,
  }) async {
    final codec = await ui.instantiateImageCodec(state.imageBytes);
    final frameInfo = await codec.getNextFrame();
    final srcImage = frameInfo.image;

    final turns = state.quarterTurns % 4;
    ui.Image? rotatedImage;
    ui.Image orientedImage = srcImage;
    if (turns != 0) {
      final rotW = turns.isOdd ? srcImage.height : srcImage.width;
      final rotH = turns.isOdd ? srcImage.width : srcImage.height;
      final rotRecorder = ui.PictureRecorder();
      final rotCanvas = Canvas(
        rotRecorder,
        Rect.fromLTWH(0, 0, rotW.toDouble(), rotH.toDouble()),
      );
      rotCanvas.translate(rotW / 2.0, rotH / 2.0);
      rotCanvas.rotate(turns * math.pi / 2.0);
      rotCanvas.drawImage(
        srcImage,
        Offset(-srcImage.width / 2.0, -srcImage.height / 2.0),
        Paint()..filterQuality = FilterQuality.high,
      );
      final rotPicture = rotRecorder.endRecording();
      rotatedImage = await rotPicture.toImage(rotW, rotH);
      rotPicture.dispose();
      orientedImage = rotatedImage;
    }

    final cropLeft =
        (state.cropRect.left * orientedImage.width).clamp(0.0, orientedImage.width.toDouble());
    final cropTop =
        (state.cropRect.top * orientedImage.height).clamp(0.0, orientedImage.height.toDouble());
    final cropWidth = (state.cropRect.width * orientedImage.width)
        .clamp(1.0, orientedImage.width - cropLeft);
    final cropHeight = (state.cropRect.height * orientedImage.height)
        .clamp(1.0, orientedImage.height - cropTop);
    final srcCropRect = Rect.fromLTWH(cropLeft, cropTop, cropWidth, cropHeight);

    // Cap extreme dimensions to keep mobile memory safe while honoring 1x/Original/2x.
    final rawTargetW = (srcCropRect.width * config.scale.factor).round();
    final rawTargetH = (srcCropRect.height * config.scale.factor).round();
    const maxEdge = 4096;
    final downscale = math.max(rawTargetW, rawTargetH) > maxEdge
        ? maxEdge / math.max(rawTargetW, rawTargetH)
        : 1.0;

    final targetW = math.max(1, (rawTargetW * downscale).round());
    final targetH = math.max(1, (rawTargetH * downscale).round());
    final targetSize = Size(targetW.toDouble(), targetH.toDouble());

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Offset.zero & targetSize);

    final colorMatrix = ColorFilterMatrix.build(
      brightness: state.brightness,
      contrast: state.contrast,
      saturation: state.saturation,
      warmth: state.warmth,
    );

    final imagePaint = Paint()
      ..filterQuality = FilterQuality.high
      ..colorFilter = ColorFilter.matrix(colorMatrix);

    canvas.drawImageRect(
      orientedImage,
      srcCropRect,
      Offset.zero & targetSize,
      imagePaint,
    );

    // Exact same layer order as PhotoCanvasPreview for pixel-for-pixel parity.
    FilmGrainPainter.paintGrain(canvas, targetSize, state.grain / 100.0);
    if (state.dotStyle != DotOverlayStyle.paperMask) {
      ShadowVignettePainter.paintVignette(canvas, targetSize);
    }
    DotMatrixPainter.paintOverlay(
      canvas,
      targetSize,
      frame: state.frame,
      style: state.dotStyle,
      opacity: state.dotOpacity,
      dotSize: state.dotSize,
      patternScale: state.dotScale,
      patternOffset: state.dotOffset,
    );

    final picture = recorder.endRecording();
    final rendered = await picture.toImage(targetW, targetH);
    final rgbaData = await rendered.toByteData(
      format: ui.ImageByteFormat.rawRgba,
    );

    rotatedImage?.dispose();
    srcImage.dispose();
    codec.dispose();
    rendered.dispose();
    picture.dispose();

    if (rgbaData == null) {
      throw StateError('Failed to extract rendered image bytes.');
    }

    final decoded = img.Image.fromBytes(
      width: targetW,
      height: targetH,
      bytes: rgbaData.buffer,
      numChannels: 4,
      order: img.ChannelOrder.rgba,
    );

    if (config.embedMetadata) {
      decoded.exif.imageIfd.software =
          'DotGrain · ${state.focalLengthLabel} · ${state.recipeDescription}';
    }

    return switch (config.format) {
      ExportFormat.png => Uint8List.fromList(img.encodePng(decoded)),
      ExportFormat.jpg => Uint8List.fromList(
          img.encodeJpg(decoded, quality: config.quality),
        ),
      ExportFormat.tiff => Uint8List.fromList(img.encodeTiff(decoded)),
    };
  }

  /// Generates a warm woven amber knit studio sample photo so both
  /// White Dots and Paper Mask previews showcase rich texture and contrast.
  Future<Uint8List> generateStudioSamplePhoto({
    int width = 1200,
    int height = 1600,
  }) async {
    final size = Size(width.toDouble(), height.toDouble());
    final bounds = Offset.zero & size;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, bounds);

    // Rich amber, terracotta, and roasted espresso base drapery gradient.
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF422112),
          Color(0xFF8C4520),
          Color(0xFFC97336),
          Color(0xFF9E4E22),
          Color(0xFF33180D),
        ],
        stops: [0.0, 0.28, 0.52, 0.78, 1.0],
      ).createShader(bounds);
    canvas.drawRect(bounds, bgPaint);

    // Warm sunlit pool across upper-middle weave.
    final warmLightPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.1, -0.18),
        radius: 0.72,
        colors: [
          const Color(0xFFF6BE74).withValues(alpha: 0.62),
          const Color(0xFFD87A35).withValues(alpha: 0.28),
          Colors.transparent,
        ],
        stops: const [0.0, 0.48, 1.0],
      ).createShader(bounds);
    canvas.drawRect(bounds, warmLightPaint);

    // Soft fabric fold shadows for natural 3D depth.
    for (var i = 0; i < 4; i++) {
      final foldX = width * (0.18 + i * 0.22);
      final foldPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Colors.transparent,
            const Color(0xFF210E06).withValues(alpha: 0.24),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromLTWH(foldX - width * 0.08, 0, width * 0.16, size.height),
        );
      canvas.drawRect(
        Rect.fromLTWH(foldX - width * 0.08, 0, width * 0.16, size.height),
        foldPaint,
      );
    }

    // Procedural woven knit ribs (batched shadow + highlight yarn paths).
    final wales = 28;
    final colW = size.width / wales;
    final rowH = colW * 0.74;
    final rows = (size.height / rowH).ceil() + 2;

    final shadowPath = Path();
    final midYarnPath = Path();
    final highlightPath = Path();

    for (var col = -1; col <= wales + 1; col++) {
      final baseX = col * colW;
      for (var row = -1; row <= rows; row++) {
        final drapeShift =
            math.sin(row * 0.16 + col * 0.24) * colW * 0.18;
        final cx = baseX + drapeShift;
        final cy = row * rowH + math.cos(col * 0.31) * rowH * 0.12;

        final lx0 = cx - colW * 0.34;
        final ly0 = cy - rowH * 0.28;
        final lx1 = cx - colW * 0.05;
        final ly1 = cy + rowH * 0.34;

        final rx0 = cx + colW * 0.34;
        final ry0 = cy - rowH * 0.28;
        final rx1 = cx + colW * 0.05;
        final ry1 = cy + rowH * 0.34;

        shadowPath
          ..moveTo(lx0 + colW * 0.04, ly0 + rowH * 0.06)
          ..quadraticBezierTo(
            cx - colW * 0.22,
            cy + rowH * 0.08,
            lx1 + colW * 0.04,
            ly1 + rowH * 0.06,
          )
          ..moveTo(rx0 + colW * 0.04, ry0 + rowH * 0.06)
          ..quadraticBezierTo(
            cx + colW * 0.22,
            cy + rowH * 0.08,
            rx1 + colW * 0.04,
            ry1 + rowH * 0.06,
          );

        midYarnPath
          ..moveTo(lx0, ly0)
          ..quadraticBezierTo(cx - colW * 0.26, cy + rowH * 0.04, lx1, ly1)
          ..moveTo(rx0, ry0)
          ..quadraticBezierTo(cx + colW * 0.26, cy + rowH * 0.04, rx1, ry1);

        if ((row + col).isEven) {
          highlightPath
            ..moveTo(lx0 - colW * 0.03, ly0 - rowH * 0.03)
            ..quadraticBezierTo(
              cx - colW * 0.28,
              cy,
              lx1 - colW * 0.03,
              ly1 - rowH * 0.03,
            );
        }
      }
    }

    canvas.drawPath(
      shadowPath,
      Paint()
        ..color = const Color(0xFF261108).withValues(alpha: 0.42)
        ..style = PaintingStyle.stroke
        ..strokeWidth = colW * 0.22
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      midYarnPath,
      Paint()
        ..color = const Color(0xFFD6823E).withValues(alpha: 0.46)
        ..style = PaintingStyle.stroke
        ..strokeWidth = colW * 0.16
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      highlightPath,
      Paint()
        ..color = const Color(0xFFFFD194).withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = colW * 0.10
        ..strokeCap = StrokeCap.round,
    );

    // Subtle wool fiber fuzz specks across the weave.
    final rng = math.Random(2026);
    final fuzzPts = <Offset>[];
    for (var i = 0; i < 2400; i++) {
      fuzzPts.add(
        Offset(
          rng.nextDouble() * size.width,
          rng.nextDouble() * size.height,
        ),
      );
    }
    canvas.drawPoints(
      ui.PointMode.points,
      fuzzPts,
      Paint()
        ..color = const Color(0xFFFFDFB0).withValues(alpha: 0.12)
        ..strokeWidth = math.max(1.0, size.width / 600.0)
        ..strokeCap = StrokeCap.round,
    );

    final picture = recorder.endRecording();
    final image = await picture.toImage(width, height);
    final pngData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    picture.dispose();

    return pngData!.buffer.asUint8List();
  }
}
