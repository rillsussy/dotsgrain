import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:dotgrain/data/services/camera_service.dart';
import 'package:dotgrain/data/services/image_processor.dart';
import 'package:dotgrain/data/services/media_service.dart';
import 'package:dotgrain/domain/models/dot_frame.dart';
import 'package:dotgrain/domain/models/dot_frame_catalog.dart';
import 'package:dotgrain/domain/models/export_config.dart';
import 'package:dotgrain/domain/models/photo_edit_state.dart';
import 'package:dotgrain/main.dart';
import 'package:dotgrain/ui/core/theme/dotgrain_theme.dart';
import 'package:dotgrain/ui/core/widgets/dot_matrix_painter.dart';
import 'package:dotgrain/ui/core/widgets/frame_selector_grid.dart';
import 'package:dotgrain/ui/core/widgets/photo_canvas_preview.dart';
import 'package:dotgrain/ui/features/camera/view_models/camera_view_model.dart';
import 'package:dotgrain/ui/features/camera/views/camera_capture_screen.dart';
import 'package:dotgrain/ui/features/editor/view_models/editor_view_model.dart';
import 'package:dotgrain/ui/features/editor/views/photo_editor_screen.dart';
import 'package:dotgrain/ui/features/export/views/export_share_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

// Minimal valid 1x1 PNG bytes for fast deterministic widget tests.
final Uint8List _kTinyPng = Uint8List.fromList(const <int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
  0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
  0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
  0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
  0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
  0x42, 0x60, 0x82,
]);

class _FakeImageProcessor extends ImageProcessor {
  const _FakeImageProcessor();

  @override
  Future<(int, int)> decodeDimensions(Uint8List bytes) async => (3024, 4032);

  @override
  Future<Uint8List> generateStudioSamplePhoto({
    int width = 1200,
    int height = 1600,
  }) async =>
      _kTinyPng;

  @override
  Future<Uint8List> renderAndEncode({
    required PhotoEditState state,
    required ExportConfig config,
  }) async =>
      _kTinyPng;
}

class _FakeCameraService extends CameraService {
  const _FakeCameraService();
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('Domain models & ViewModel', () {
    test('DotFrameType catalog metadata and enum ordering match spec', () {
      expect(DotFrameType.values, const [
        DotFrameType.mountains,
        DotFrameType.wildHorse,
        DotFrameType.oceanWave,
        DotFrameType.pineForest,
        DotFrameType.crescentMoon,
        DotFrameType.soaringBird,
        DotFrameType.bonsaiTree,
        DotFrameType.lighthouse,
        DotFrameType.fiveMoons,
        DotFrameType.scattered,
        DotFrameType.dotCluster,
        DotFrameType.moonOrbit,
        DotFrameType.littleCluster,
        DotFrameType.dotField,
        DotFrameType.clean,
      ]);

      const matrixFrames = [
        DotFrameType.mountains,
        DotFrameType.wildHorse,
        DotFrameType.oceanWave,
        DotFrameType.pineForest,
        DotFrameType.crescentMoon,
        DotFrameType.soaringBird,
        DotFrameType.bonsaiTree,
        DotFrameType.lighthouse,
      ];
      const organicFrames = [
        DotFrameType.fiveMoons,
        DotFrameType.scattered,
        DotFrameType.dotCluster,
        DotFrameType.moonOrbit,
        DotFrameType.littleCluster,
        DotFrameType.dotField,
      ];

      for (final frame in matrixFrames) {
        expect(frame.hasAaBadge, isFalse, reason: '${frame.name}.hasAaBadge');
        expect(frame.isBitmapMatrix, isTrue, reason: '${frame.name}.isBitmapMatrix');
      }

      for (final frame in organicFrames) {
        expect(frame.hasAaBadge, isTrue, reason: '${frame.name}.hasAaBadge');
        expect(frame.isBitmapMatrix, isFalse, reason: '${frame.name}.isBitmapMatrix');
      }

      expect(DotFrameType.clean.hasAaBadge, isFalse);
      expect(DotFrameType.clean.isBitmapMatrix, isFalse);
    });

    test('Every DotMatrixPattern in DotFrameCatalog has valid dimensions', () {
      const patterns = <String, DotMatrixPattern>{
        'mountains': DotFrameCatalog.mountains,
        'wildHorse': DotFrameCatalog.wildHorse,
        'oceanWave': DotFrameCatalog.oceanWave,
        'pineForest': DotFrameCatalog.pineForest,
        'crescentMoon': DotFrameCatalog.crescentMoon,
        'soaringBird': DotFrameCatalog.soaringBird,
        'bonsaiTree': DotFrameCatalog.bonsaiTree,
        'lighthouse': DotFrameCatalog.lighthouse,
      };

      for (final entry in patterns.entries) {
        final pattern = entry.value;
        expect(
          pattern.bitmap.length,
          pattern.rows,
          reason: '${entry.key} bitmap row count mismatch',
        );
        for (var r = 0; r < pattern.rows; r++) {
          expect(
            pattern.bitmap[r].length,
            pattern.cols,
            reason: '${entry.key} row $r column count mismatch',
          );
        }
      }
    });

    test('PhotoEditState formats signed, unsigned, and dot adjustments', () {
      final state = PhotoEditState(
        imageBytes: _kTinyPng,
        fileName: 'IMG_0482',
        sourceWidth: 3024,
        sourceHeight: 4032,
      );

      expect(state.frame, DotFrameType.mountains);
      expect(state.dotStyle, DotOverlayStyle.whiteDots);
      expect(state.dotOpacity, 1.0);
      expect(state.dotSize, 1.0);
      expect(state.dotScale, 1.0);
      expect(state.dotOffset, Offset.zero);
      expect(state.sourceAspectRatio, closeTo(0.75, 0.0001));

      expect(state.formattedValueFor(AdjustmentType.brightness), '+2%');
      expect(state.formattedValueFor(AdjustmentType.contrast), '+12%');
      expect(state.formattedValueFor(AdjustmentType.saturation), '-8%');
      expect(state.formattedValueFor(AdjustmentType.warmth), '10%');
      expect(state.formattedValueFor(AdjustmentType.grain), '35%');
      expect(
        state.recipeDescription,
        'Mountains, dots · White Dots · ISO 800 Grain',
      );
      expect(
        state.copyWith(frame: DotFrameType.clean).recipeDescription,
        'Clean Film · ISO 800 Grain',
      );

      final adjusted = state
          .withDotAdjustment(DotAdjustmentType.patternSize, 1.35)
          .withDotAdjustment(DotAdjustmentType.dotSize, 0.75)
          .withDotAdjustment(DotAdjustmentType.opacity, 0.8);
      expect(
        adjusted.formattedDotValueFor(DotAdjustmentType.patternSize),
        '135%',
      );
      expect(adjusted.formattedDotValueFor(DotAdjustmentType.dotSize), '75%');
      expect(adjusted.formattedDotValueFor(DotAdjustmentType.opacity), '80%');
      expect(adjusted.hasCustomDotTransform, isTrue);

      final reset = adjusted.resetDotLayout();
      expect(reset.dotScale, 1.0);
      expect(reset.dotSize, 1.0);
      expect(reset.dotOpacity, 1.0);
      expect(reset.dotOffset, Offset.zero);
    });

    test('EditorViewModel supports undo and reset for frames, styles, and dot transforms', () {
      final vm = EditorViewModel(
        initialState: PhotoEditState(
          imageBytes: _kTinyPng,
          fileName: 'IMG_0482',
          sourceWidth: 3024,
          sourceHeight: 4032,
        ),
      );

      expect(vm.canUndo, isFalse);
      vm.selectFrame(DotFrameType.wildHorse);
      expect(vm.state.frame, DotFrameType.wildHorse);
      expect(vm.canUndo, isTrue);

      vm.selectStyle(DotOverlayStyle.paperMask);
      expect(vm.state.dotStyle, DotOverlayStyle.paperMask);

      vm.beginDotTransform();
      vm.updateDotTransform(
        scaleMultiplier: 1.25,
        normalizedDelta: const Offset(0.1, -0.05),
      );
      vm.commitDotTransform();
      expect(vm.state.dotScale, closeTo(1.25, 0.001));
      expect(vm.state.dotOffset, const Offset(0.1, -0.05));

      vm.undo();
      expect(vm.state.dotScale, 1.0);
      expect(vm.state.dotOffset, Offset.zero);

      vm.undo();
      expect(vm.state.dotStyle, DotOverlayStyle.whiteDots);

      vm.undo();
      expect(vm.state.frame, DotFrameType.mountains);

      vm.resetAll();
      expect(vm.state.brightness, 100);
      expect(vm.state.grain, 0);
    });

    test('EditorViewModel supports crop presets, rotation, reset, and undo', () {
      final vm = EditorViewModel(
        initialState: PhotoEditState(
          imageBytes: _kTinyPng,
          fileName: 'IMG_0482',
          sourceWidth: 300,
          sourceHeight: 400,
        ),
      );

      expect(vm.state.hasCustomCrop, isFalse);
      vm.selectCropPreset(CropAspectPreset.square);
      expect(vm.cropPreset, CropAspectPreset.square);
      expect(vm.state.croppedWidth, 300);
      expect(vm.state.croppedHeight, 300);
      expect(vm.state.effectiveAspectRatio, closeTo(1.0, 0.01));
      expect(vm.state.hasCustomCrop, isTrue);

      vm.rotateRight();
      expect(vm.state.quarterTurns, 1);
      expect(vm.state.orientedWidth, 400);
      expect(vm.state.orientedHeight, 300);
      expect(vm.state.cropRect, const Rect.fromLTWH(0, 0, 1, 1));

      vm.undo();
      expect(vm.state.quarterTurns, 0);
      expect(vm.state.croppedWidth, 300);
      expect(vm.state.croppedHeight, 300);

      vm.resetCrop();
      expect(vm.state.hasCustomCrop, isFalse);
      expect(vm.cropPreset, CropAspectPreset.free);
    });

    test('ImageProcessor applies quarterTurns rotation and cropRect accurately', () async {
      const processor = ImageProcessor();
      final sample = await processor.generateStudioSamplePhoto(
        width: 120,
        height: 200,
      );
      final croppedState = PhotoEditState(
        imageBytes: sample,
        fileName: 'CROP_TEST',
        sourceWidth: 120,
        sourceHeight: 200,
        quarterTurns: 1,
        cropRect: const Rect.fromLTWH(0.25, 0.25, 0.5, 0.5),
      );

      final encoded = await processor.renderAndEncode(
        state: croppedState,
        config: const ExportConfig(format: ExportFormat.png),
      );
      final (outW, outH) = await processor.decodeDimensions(encoded);
      expect(outW, 100);
      expect(outH, 60);
    });

    test('DotMatrixPainter.resolveCircles matches catalog counts', () {
      const size = Size(300, 400);
      expect(
        DotMatrixPainter.resolveCircles(
          size,
          DotFrameType.clean,
          dotSize: 1.0,
          patternScale: 1.0,
          patternOffset: Offset.zero,
        ),
        isEmpty,
      );
      expect(
        DotMatrixPainter.resolveCircles(
          size,
          DotFrameType.fiveMoons,
          dotSize: 1.0,
          patternScale: 1.0,
          patternOffset: Offset.zero,
        ).length,
        DotFrameCatalog.fiveMoons.length,
      );
      expect(
        DotMatrixPainter.resolveCircles(
          size,
          DotFrameType.dotCluster,
          dotSize: 1.0,
          patternScale: 1.0,
          patternOffset: Offset.zero,
        ).length,
        DotFrameCatalog.dotCluster.length,
      );
      expect(
        DotMatrixPainter.resolveCircles(
          size,
          DotFrameType.moonOrbit,
          dotSize: 1.0,
          patternScale: 1.0,
          patternOffset: Offset.zero,
        ).length,
        DotFrameCatalog.moonAndOrbit.length,
      );
      expect(
        DotMatrixPainter.resolveCircles(
          size,
          DotFrameType.mountains,
          dotSize: 1.0,
          patternScale: 1.0,
          patternOffset: Offset.zero,
        ),
        isNotEmpty,
      );
      expect(
        DotMatrixPainter.resolveCircles(
          size,
          DotFrameType.wildHorse,
          dotSize: 1.0,
          patternScale: 1.0,
          patternOffset: Offset.zero,
        ),
        isNotEmpty,
      );
      for (final frame in const [
        DotFrameType.oceanWave,
        DotFrameType.pineForest,
        DotFrameType.crescentMoon,
        DotFrameType.soaringBird,
        DotFrameType.bonsaiTree,
        DotFrameType.lighthouse,
      ]) {
        expect(
          DotMatrixPainter.resolveCircles(
            size,
            frame,
            dotSize: 1.0,
            patternScale: 1.0,
            patternOffset: Offset.zero,
          ),
          isNotEmpty,
          reason: '${frame.name} should resolve non-empty dots',
        );
      }
    });

    test('Offscreen paperMask cutout renders clean apertures and inner rim depth', () async {
      const w = 160;
      const h = 200;
      final size = Size(w.toDouble(), h.toDouble());
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder, Offset.zero & size);

      // Pure saturated orange-amber base photo so any darkening or paper mask is obvious.
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = const Color(0xFFFF8000),
      );
      DotMatrixPainter.paintOverlay(
        canvas,
        size,
        frame: DotFrameType.moonOrbit,
        style: DotOverlayStyle.paperMask,
        includePaperTexture: false,
      );

      final picture = recorder.endRecording();
      final img = await picture.toImage(w, h);
      final bytes = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
      img.dispose();
      picture.dispose();

      final data = bytes!.buffer.asUint8List();
      int rgbaAt(int x, int y) {
        final idx = (y * w + x) * 4;
        return (data[idx + 3] << 24) |
            (data[idx] << 16) |
            (data[idx + 1] << 8) |
            data[idx + 2];
      }

      // Corner (2, 2) must be warm cream paper (~0xF2F0EB), NOT orange or darkened.
      final corner = rgbaAt(2, 2);
      expect((corner >> 16) & 0xFF, greaterThan(220));
      expect((corner >> 8) & 0xFF, greaterThan(220));
      expect(corner & 0xFF, greaterThan(210));

      // Center of the large moon circle in moonOrbit should show pure unmodified orange (#FF8000).
      final circles = DotMatrixPainter.resolveCircles(
        size,
        DotFrameType.moonOrbit,
        dotSize: 1.0,
        patternScale: 1.0,
        patternOffset: Offset.zero,
      );
      final mainMoon = circles.reduce((a, b) => a.radius > b.radius ? a : b);
      final holeCenter = rgbaAt(
        mainMoon.center.dx.round(),
        mainMoon.center.dy.round(),
      );
      expect((holeCenter >> 16) & 0xFF, 255);
      expect((holeCenter >> 8) & 0xFF, 128);
      expect(holeCenter & 0xFF, 0);
    });

    test('ImageProcessor generates studio sample and encodes rendered PNG with WYSIWYG parity', () async {
      const processor = ImageProcessor();
      final sample = await processor.generateStudioSamplePhoto(
        width: 150,
        height: 200,
      );
      expect(sample, isNotEmpty);
      final (w, h) = await processor.decodeDimensions(sample);
      expect(w, 150);
      expect(h, 200);

      for (final style in DotOverlayStyle.values) {
        final state = PhotoEditState(
          imageBytes: sample,
          fileName: 'TEST_${style.name}',
          sourceWidth: w,
          sourceHeight: h,
          frame: DotFrameType.dotCluster,
          dotStyle: style,
          dotOpacity: 0.85,
          dotSize: 1.15,
          dotScale: 1.1,
          dotOffset: const Offset(0.05, -0.04),
        );
        final encoded = await processor.renderAndEncode(
          state: state,
          config: const ExportConfig(format: ExportFormat.png),
        );
        final (ew, eh) = await processor.decodeDimensions(encoded);
        expect(ew, 150);
        expect(eh, 200);
      }

      // Verify exact pixel-for-pixel WYSIWYG parity between direct Canvas
      // rendering (matching PhotoCanvasPreview) and ImageProcessor.renderAndEncode.
      final parityState = PhotoEditState(
        imageBytes: sample,
        fileName: 'PARITY',
        sourceWidth: w,
        sourceHeight: h,
        frame: DotFrameType.wildHorse,
        dotStyle: DotOverlayStyle.paperMask,
        grain: 40,
        dotOpacity: 0.9,
        dotSize: 1.1,
        dotScale: 1.05,
        dotOffset: const Offset(0.03, 0.02),
      );
      final exportedPng = await processor.renderAndEncode(
        state: parityState,
        config: const ExportConfig(format: ExportFormat.png),
      );
      final codec = await ui.instantiateImageCodec(exportedPng);
      final exportedFrame = await codec.getNextFrame();
      final exportedBytes = await exportedFrame.image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      exportedFrame.image.dispose();
      codec.dispose();

      // Re-render independently using the exact shared painters at 150x200.
      final srcCodec = await ui.instantiateImageCodec(sample);
      final srcFrame = await srcCodec.getNextFrame();
      final recorder = ui.PictureRecorder();
      const targetSize = Size(150, 200);
      final canvas = Canvas(recorder, Offset.zero & targetSize);
      canvas.drawImageRect(
        srcFrame.image,
        Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
        Offset.zero & targetSize,
        Paint()
          ..filterQuality = FilterQuality.high
          ..colorFilter = ColorFilter.matrix(
            ColorFilterMatrix.build(
              brightness: parityState.brightness,
              contrast: parityState.contrast,
              saturation: parityState.saturation,
              warmth: parityState.warmth,
            ),
          ),
      );
      FilmGrainPainter.paintGrain(
        canvas,
        targetSize,
        parityState.grain / 100.0,
      );
      DotMatrixPainter.paintOverlay(
        canvas,
        targetSize,
        frame: parityState.frame,
        style: parityState.dotStyle,
        opacity: parityState.dotOpacity,
        dotSize: parityState.dotSize,
        patternScale: parityState.dotScale,
        patternOffset: parityState.dotOffset,
      );
      final pic = recorder.endRecording();
      final liveImg = await pic.toImage(w, h);
      final liveBytes = await liveImg.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      srcFrame.image.dispose();
      srcCodec.dispose();
      liveImg.dispose();
      pic.dispose();

      expect(
        exportedBytes!.buffer.asUint8List(),
        equals(liveBytes!.buffer.asUint8List()),
      );
    });

    test('CameraViewModel applies selected aspect ratio on capturePhoto', () async {
      final vm = CameraViewModel(
        cameraService: const _FakeCameraService(),
        imageProcessor: const _FakeImageProcessor(),
        mediaService: MediaService(),
      );
      addTearDown(vm.dispose);
      await vm.initialize();

      expect(vm.aspectRatio, CameraAspectRatio.ratio34);

      for (final preset in const [
        CameraAspectRatio.square11,
        CameraAspectRatio.ratio43,
        CameraAspectRatio.ratio916,
        CameraAspectRatio.ratio169,
      ]) {
        vm.selectAspectRatio(preset);
        final captured = await vm.capturePhoto();
        expect(captured, isNotNull);
        expect(
          captured!.effectiveAspectRatio,
          closeTo(preset.ratio, 0.02),
        );
        expect(captured.croppedWidth, greaterThan(0));
        expect(captured.croppedHeight, greaterThan(0));
      }
    });

    test('ExportConfig updates resolution readout and size estimate', () {
      const config = ExportConfig();
      expect(
        config.resolutionReadout(3024, 4032, '35MM'),
        '3024 × 4032 PX · 35MM',
      );
      expect(
        config
            .copyWith(scale: ExportScale.print2x)
            .resolutionReadout(3024, 4032, '35MM'),
        '6048 × 8064 PX · 35MM',
      );
      expect(config.estimatedMegabytes(3024, 4032), closeTo(3.864, 0.05));
    });
  });

  group('DotGrain Widget Flow', () {
    testWidgets('Camera screen opens Frames picker sheet, cycles flash, shows Upload icon, and captures into Photo Editor', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(390, 884));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const DotGrainApp(
          cameraService: _FakeCameraService(),
          imageProcessor: _FakeImageProcessor(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Dots On'), findsOneWidget);
      expect(find.text('35MM · ISO 400'), findsOneWidget);
      expect(find.byIcon(Icons.file_upload_outlined), findsOneWidget);

      // Verify all 5 photo size chips are visible and selectable.
      for (final label in const ['3:4', '1:1', '4:3', '9:16', '16:9']) {
        expect(find.text(label), findsWidgets);
      }
      await tester.tap(find.text('1:1').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('4:3').last);
      await tester.pumpAndSettle();

      // Flash cycles Off -> Auto -> Flash -> Torch -> Off.
      expect(find.bySemanticsLabel('Flash mode: Off'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Flash mode: Off'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Flash mode: Auto'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Flash mode: Auto'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Flash mode: Flash'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Flash mode: Flash'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Flash mode: Torch'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Flash mode: Torch'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Flash mode: Off'), findsOneWidget);

      // Tap Frames button to open the pre-capture frame picker sheet.
      await tester.tap(find.bySemanticsLabel('Choose frame'));
      await tester.pumpAndSettle();

      expect(find.text('Choose Frame'), findsOneWidget);
      expect(find.text('White Dots'), findsOneWidget);
      expect(find.text('Paper Mask'), findsOneWidget);
      expect(find.text('Wild Horse'), findsOneWidget);

      await tester.tap(find.text('Paper Mask'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Wild Horse'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      expect(find.text('Wild horse, dots'), findsOneWidget);

      await tester.tap(find.text('Dots On'));
      await tester.pumpAndSettle();
      expect(find.text('Dots Off'), findsOneWidget);

      await tester.tap(find.text('Dots Off'));
      await tester.pumpAndSettle();
      expect(find.text('Dots On'), findsOneWidget);

      // Tap shutter button to navigate to Photo Editor.
      await tester.tap(find.bySemanticsLabel('Capture photo'));
      await tester.pumpAndSettle();

      expect(find.text('Export Photo'), findsNWidgets(2));
      expect(find.text('Brightness'), findsNWidgets(2));
      expect(find.text('Drag · Pinch'), findsOneWidget);
      expect(find.text('Crop'), findsOneWidget);

      final previewSize = tester.getSize(find.byType(PhotoCanvasPreview));
      expect(previewSize.aspectRatio, closeTo(4 / 3, 0.03));

      // Test interactive Crop menu in Editor.
      await tester.tap(find.text('Crop'));
      await tester.pumpAndSettle();
      expect(find.text('1:1'), findsOneWidget);
      expect(find.text('Rotate 90°'), findsOneWidget);
      await tester.tap(find.text('1:1'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      final croppedPreviewSize = tester.getSize(find.byType(PhotoCanvasPreview));
      expect(croppedPreviewSize.aspectRatio, closeTo(1.0, 0.02));

      // Drag on the stage to transform dotOffset and verify Reset Pos chip appears.
      await tester.drag(
        find.byType(PhotoCanvasPreview),
        const Offset(30, 20),
      );
      await tester.pumpAndSettle();
      expect(find.text('Reset Pos'), findsOneWidget);
      await tester.tap(find.text('Reset Pos'));
      await tester.pumpAndSettle();
      expect(find.text('Reset Pos'), findsNothing);

      // Switch to Frames mode and test frame/style/dot slider controls.
      await tester.tap(find.text('Frames'));
      await tester.pumpAndSettle();
      expect(find.text('Mountains'), findsOneWidget);
      expect(find.text('Wild Horse'), findsOneWidget);
      expect(find.text('Paper Mask'), findsOneWidget);
      expect(find.text('Pattern Size'), findsNWidgets(2));
      expect(find.text('Dot Size'), findsOneWidget);
      expect(find.text('Opacity'), findsOneWidget);

      await tester.tap(find.text('Mountains'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Dot Size'));
      await tester.pumpAndSettle();
      expect(find.text('Dot Size'), findsNWidgets(2));

      await tester.ensureVisible(find.text('reset dots'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('reset dots'));
      await tester.pumpAndSettle();
    });

    testWidgets('Export & Share screen updates format and resolution', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(390, 884));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          home: ExportShareScreen(
            editState: PhotoEditState(
              imageBytes: _kTinyPng,
              fileName: 'IMG_0482',
              sourceWidth: 3024,
              sourceHeight: 4032,
            ),
            imageProcessor: const _FakeImageProcessor(),
            mediaService: MediaService(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Export & Share'), findsOneWidget);
      expect(find.text('3024 × 4032 PX · 35MM'), findsOneWidget);

      await tester.tap(find.text('2x Print'));
      await tester.pumpAndSettle();
      expect(find.text('6048 × 8064 PX · 35MM'), findsOneWidget);

      await tester.tap(find.text('JPG'));
      await tester.pumpAndSettle();
      expect(find.text('Save to Photos'), findsOneWidget);
    });

    testWidgets('Export & Share screen renders landscape photo proportionally without error', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(390, 884));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          home: ExportShareScreen(
            editState: PhotoEditState(
              imageBytes: _kTinyPng,
              fileName: 'IMG_LANDSCAPE',
              sourceWidth: 4032,
              sourceHeight: 2268,
              frame: DotFrameType.moonOrbit,
              dotStyle: DotOverlayStyle.paperMask,
            ),
            imageProcessor: const _FakeImageProcessor(),
            mediaService: MediaService(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('4032 × 2268 PX · 35MM'), findsOneWidget);
      expect(
        find.text('Moon & orbit · Paper Mask · ISO 800 Grain'),
        findsOneWidget,
      );
    });

    testWidgets(
      'Offscreen dotCluster alpha overlay renders without overlap seams',
      (tester) async {
        const w = 300;
        const h = 400;
        const size = Size(300, 400);
        final circles = DotMatrixPainter.resolveCircles(
          size,
          DotFrameType.dotCluster,
          dotSize: 1.0,
          patternScale: 1.0,
          patternOffset: Offset.zero,
        );

        // Find a pair of overlapping circles and sample both an overlap point
        // and a non-overlapping point inside one of the circles.
        late Offset overlapPt;
        late Offset singlePt;
        var foundPair = false;
        for (var i = 0; i < circles.length && !foundPair; i++) {
          for (var j = i + 1; j < circles.length && !foundPair; j++) {
            final a = circles[i];
            final b = circles[j];
            final d = (a.center - b.center).distance;
            if (d > 2 && d < a.radius + b.radius - 4) {
              overlapPt = Offset(
                (a.center.dx + b.center.dx) / 2,
                (a.center.dy + b.center.dy) / 2,
              );
              final dir = (a.center - b.center) / d;
              final candidate = a.center + dir * (a.radius * 0.5);
              final hitsOther = circles.any(
                (c) =>
                    c != a &&
                    (candidate - c.center).distance <= c.radius + 1.0,
              );
              if (!hitsOther) {
                singlePt = candidate;
                foundPair = true;
              }
            }
          }
        }
        expect(foundPair, isTrue);

        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder, Offset.zero & size);
        canvas.drawRect(
          Offset.zero & size,
          Paint()..color = const Color(0xFF000000),
        );
        DotMatrixPainter.paintOverlay(
          canvas,
          size,
          frame: DotFrameType.dotCluster,
          style: DotOverlayStyle.whiteDots,
          opacity: 0.7,
        );
        final pic = recorder.endRecording();
        final bytes = await tester.runAsync(() async {
          final img = await pic.toImage(w, h);
          final data = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
          img.dispose();
          return data!.buffer.asUint8List();
        });
        pic.dispose();

        int pixelAt(Offset pt) {
          final x = pt.dx.round().clamp(0, w - 1);
          final y = pt.dy.round().clamp(0, h - 1);
          final idx = (y * w + x) * 4;
          return bytes![idx]; // R channel on black canvas
        }

        final overlapR = pixelAt(overlapPt);
        final singleR = pixelAt(singlePt);
        expect(overlapR, inInclusiveRange(170, 186)); // ~0.7 * 255 = 178.5
        expect(overlapR, equals(singleR));
      },
    );

    testWidgets(
      'DotFrameCard clean renders pure white ColoredBox with no image, icon, or Aa badge',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: buildDotGrainTheme(),
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 140,
                  child: DotFrameCard(
                    frame: DotFrameType.clean,
                    isSelected: false,
                    previewImageBytes: _kTinyPng,
                    onTap: () {},
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Clean'), findsOneWidget);
        expect(find.text('Aa'), findsNothing);
        expect(find.byType(Image), findsNothing);
        expect(find.byType(Icon), findsNothing);

        final coloredBoxes = tester.widgetList<ColoredBox>(
          find.descendant(
            of: find.byType(DotFrameCard),
            matching: find.byType(ColoredBox),
          ),
        );
        expect(coloredBoxes, isNotEmpty);
        expect(
          coloredBoxes.any((box) => box.color == Colors.white),
          isTrue,
        );
      },
    );

    testWidgets(
      'All primary screens render at 390x884 and narrow 320x640 with zero layout overflows',
      (tester) async {
        final errors = <FlutterErrorDetails>[];
        final prevOnError = FlutterError.onError;
        FlutterError.onError = (details) {
          errors.add(details);
        };

        try {
          final state = PhotoEditState(
            imageBytes: _kTinyPng,
            fileName: 'IMG_0482',
            sourceWidth: 3024,
            sourceHeight: 4032,
          );

          for (final surfaceSize in const [
            Size(390, 884),
            Size(320, 640),
          ]) {
            await tester.binding.setSurfaceSize(surfaceSize);

            await tester.pumpWidget(
              MaterialApp(
                theme: buildDotGrainTheme(),
                home: CameraCaptureScreen(
                  cameraService: const _FakeCameraService(),
                  imageProcessor: const _FakeImageProcessor(),
                  mediaService: MediaService(),
                ),
              ),
            );
            await tester.pumpAndSettle();

            // Cycle through every camera photo size ratio with zero overflow.
            for (final label in const ['1:1', '4:3', '9:16', '16:9', '3:4']) {
              await tester.tap(find.text(label).last);
              await tester.pumpAndSettle();
            }

            await tester.tap(find.bySemanticsLabel('Choose frame'));
            await tester.pumpAndSettle();
            await tester.scrollUntilVisible(
              find.text('Clean'),
              300,
              scrollable: find.descendant(
                of: find.byType(GridView),
                matching: find.byType(Scrollable),
              ),
            );
            await tester.pumpAndSettle();
            expect(find.text('Clean'), findsOneWidget);
            await tester.tap(find.text('Done'));
            await tester.pumpAndSettle();

            await tester.pumpWidget(
              MaterialApp(
                theme: buildDotGrainTheme(),
                home: PhotoEditorScreen(
                  initialState: state,
                  imageProcessor: const _FakeImageProcessor(),
                  mediaService: MediaService(),
                ),
              ),
            );
            await tester.pumpAndSettle();

            await tester.tap(find.text('Crop'));
            await tester.pumpAndSettle();

            await tester.tap(find.text('Frames'));
            await tester.pumpAndSettle();

            await tester.pumpWidget(
              MaterialApp(
                theme: buildDotGrainTheme(),
                home: ExportShareScreen(
                  editState: state,
                  imageProcessor: const _FakeImageProcessor(),
                  mediaService: MediaService(),
                ),
              ),
            );
            await tester.pumpAndSettle();
          }

          await tester.pumpWidget(const SizedBox.shrink());
          await tester.binding.setSurfaceSize(null);
        } finally {
          FlutterError.onError = prevOnError;
        }

        expect(
          errors.map((e) => e.exceptionAsString()).toList(),
          isEmpty,
        );
      },
    );
  });
}
