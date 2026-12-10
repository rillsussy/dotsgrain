import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../../../../data/services/camera_service.dart';
import '../../../../data/services/image_processor.dart';
import '../../../../data/services/media_service.dart';
import '../../../../domain/models/dot_frame.dart';
import '../../../../domain/models/photo_edit_state.dart';
import '../../../core/theme/dotgrain_theme.dart';
import '../../../core/widgets/dot_matrix_painter.dart';
import '../../../core/widgets/dot_style_selector_bar.dart';
import '../../../core/widgets/frame_selector_grid.dart';
import '../../../core/widgets/studio_icon_button.dart';
import '../../../core/widgets/tick_ruler_slider.dart';
import '../../editor/views/photo_editor_screen.dart';
import '../view_models/camera_view_model.dart';

class CameraCaptureScreen extends StatefulWidget {
  const CameraCaptureScreen({
    super.key,
    required this.cameraService,
    required this.imageProcessor,
    required this.mediaService,
  });

  final CameraService cameraService;
  final ImageProcessor imageProcessor;
  final MediaService mediaService;

  @override
  State<CameraCaptureScreen> createState() => _CameraCaptureScreenState();
}

class _CameraCaptureScreenState extends State<CameraCaptureScreen> {
  late final CameraViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = CameraViewModel(
      cameraService: widget.cameraService,
      imageProcessor: widget.imageProcessor,
      mediaService: widget.mediaService,
    )..initialize();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _openEditor(PhotoEditState editState) {
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PhotoEditorScreen(
          initialState: editState,
          imageProcessor: widget.imageProcessor,
          mediaService: widget.mediaService,
        ),
      ),
    );
  }

  Future<void> _onCapture() async {
    final editState = await _viewModel.capturePhoto();
    if (editState != null) {
      _openEditor(editState);
    }
  }

  Future<void> _onUpload() async {
    final editState = await _viewModel.pickFromGallery();
    if (editState != null) {
      _openEditor(editState);
    }
  }

  Future<void> _openFramesSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: DotGrainColors.surfaceContainerLow,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(DotGrainRadii.xl),
        ),
      ),
      builder: (sheetContext) {
        final maxH = MediaQuery.sizeOf(sheetContext).height * 0.72;
        return SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxH),
            child: ListenableBuilder(
              listenable: _viewModel,
              builder: (context, _) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(
                    DotGrainSpacing.pageMargin,
                    DotGrainSpacing.gutterMd,
                    DotGrainSpacing.pageMargin,
                    DotGrainSpacing.gutterMd,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: DotGrainColors.outlineVariant,
                          borderRadius: BorderRadius.circular(
                            DotGrainRadii.full,
                          ),
                        ),
                      ),
                      const SizedBox(height: DotGrainSpacing.gutterMd),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Choose Frame',
                                maxLines: 1,
                                style: DotGrainTypography.headlineMd(
                                  color: DotGrainColors.onSurface,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: DotGrainSpacing.gutterSm),
                          Material(
                            color: DotGrainColors.inverseSurface,
                            borderRadius: BorderRadius.circular(
                              DotGrainRadii.full,
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(
                                DotGrainRadii.full,
                              ),
                              onTap: () => Navigator.of(sheetContext).pop(),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                child: Text(
                                  'Done',
                                  style: DotGrainTypography.labelSm(
                                    color: DotGrainColors.inverseOnSurface,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: DotGrainSpacing.gutterMd),
                      DotStyleSelectorBar(
                        selectedStyle: _viewModel.selectedStyle,
                        onSelect: _viewModel.selectStyle,
                        compact: true,
                      ),
                      const SizedBox(height: DotGrainSpacing.gutterMd),
                      Flexible(
                        child: GridView.builder(
                          shrinkWrap: true,
                          physics: const BouncingScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: DotGrainSpacing.gutterMd,
                            mainAxisSpacing: DotGrainSpacing.gutterMd,
                            childAspectRatio: 1.05,
                          ),
                          itemCount: DotFrameType.values.length,
                          itemBuilder: (context, index) {
                            final frame = DotFrameType.values[index];
                            return DotFrameCard(
                              frame: frame,
                              isSelected: frame == _viewModel.selectedFrame,
                              previewImageBytes: _viewModel.recentPhotoBytes,
                              onTap: () => _viewModel.selectFrame(frame),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DotGrainColors.surface,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 430),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: DotGrainSpacing.pageMargin,
                    vertical: DotGrainSpacing.gutterMd,
                  ),
                  child: Column(
                    children: [
                      _TopCameraBar(viewModel: _viewModel),
                      const SizedBox(height: DotGrainSpacing.gutterMd),
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const ClampingScrollPhysics(),
                          child: Column(
                            children: [
                              _ViewfinderStage(viewModel: _viewModel),
                              const SizedBox(height: DotGrainSpacing.gutterSm),
                              _AspectRatioBar(viewModel: _viewModel),
                              const SizedBox(height: DotGrainSpacing.gutterSm),
                              _LensPresetBar(viewModel: _viewModel),
                              const SizedBox(height: DotGrainSpacing.gutterSm),
                              TickRulerSlider(
                                label: 'Zoom',
                                valueText:
                                    '${_viewModel.zoom.toStringAsFixed(1)}x',
                                value: _viewModel.zoom,
                                min: 0.5,
                                max: 3.0,
                                step: 0.1,
                                onChanged: _viewModel.setZoom,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: DotGrainSpacing.gutterSm),
                      _ShutterDock(
                        viewModel: _viewModel,
                        onOpenFrames: _openFramesSheet,
                        onCapture: _onCapture,
                        onUpload: _onUpload,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TopCameraBar extends StatelessWidget {
  const _TopCameraBar({required this.viewModel});

  final CameraViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            StudioIconButton(
              icon: viewModel.flashMode.icon,
              semanticLabel: 'Flash mode: ${viewModel.flashMode.label}',
              isActive: viewModel.isFlashActive,
              onPressed: viewModel.cycleFlashMode,
            ),
            const SizedBox(width: DotGrainSpacing.gutterXs),
            Material(
              color: viewModel.dotsOn
                  ? DotGrainColors.inverseSurface
                  : DotGrainColors.surfaceContainer,
              borderRadius: BorderRadius.circular(DotGrainRadii.full),
              child: InkWell(
                borderRadius: BorderRadius.circular(DotGrainRadii.full),
                onTap: viewModel.toggleDots,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(DotGrainRadii.full),
                    border: viewModel.dotsOn
                        ? null
                        : Border.all(color: DotGrainColors.outlineVariant),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.grain,
                        size: 15,
                        color: viewModel.dotsOn
                            ? DotGrainColors.inverseOnSurface
                            : DotGrainColors.onSurface,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        viewModel.dotsOn ? 'Dots On' : 'Dots Off',
                        style: DotGrainTypography.labelSm(
                          color: viewModel.dotsOn
                              ? DotGrainColors.inverseOnSurface
                              : DotGrainColors.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                viewModel.telemetryText,
                textAlign: TextAlign.center,
                maxLines: 1,
                style: DotGrainTypography.monoSm(
                  color: DotGrainColors.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
        StudioIconButton(
          icon: Icons.grid_on,
          semanticLabel: 'Toggle viewfinder grid',
          isActive: viewModel.gridOn,
          onPressed: viewModel.toggleGrid,
        ),
      ],
    );
  }
}

class _ViewfinderStage extends StatelessWidget {
  const _ViewfinderStage({required this.viewModel});

  final CameraViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final maxStageHeight = MediaQuery.sizeOf(context).height * 0.48;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxStageHeight),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(DotGrainSpacing.gutterXs),
          decoration: BoxDecoration(
            color: DotGrainColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(DotGrainRadii.md),
            border: Border.all(color: DotGrainColors.outlineVariant),
          ),
          child: AspectRatio(
            aspectRatio: viewModel.aspectRatio.ratio,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(DotGrainRadii.regular),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final w = constraints.maxWidth;
                  final h = constraints.maxHeight;
                  final reticleLeft = viewModel.focusPoint.dx * w;
                  final reticleTop = viewModel.focusPoint.dy * h;

                  return GestureDetector(
                    onTapDown: (details) {
                      viewModel.setFocusAt(
                        Offset(
                          details.localPosition.dx / w,
                          details.localPosition.dy / h,
                        ),
                      );
                    },
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Live hardware camera or studio preview fallback.
                        if (viewModel.isCameraReady)
                          FittedBox(
                            fit: BoxFit.cover,
                            child: SizedBox(
                              width: viewModel
                                      .controller!.value.previewSize?.height ??
                                  w,
                              height: viewModel
                                      .controller!.value.previewSize?.width ??
                                  h,
                              child: CameraPreview(viewModel.controller!),
                            ),
                          )
                        else if (viewModel.recentPhotoBytes != null)
                          Transform.scale(
                            scale: viewModel.zoom.clamp(1.0, 3.0),
                            child: Image.memory(
                              viewModel.recentPhotoBytes!,
                              fit: BoxFit.cover,
                              gaplessPlayback: true,
                            ),
                          )
                        else
                          const ColoredBox(
                            color: DotGrainColors.surfaceContainerLowest,
                          ),

                        // Optional live dot matrix preview.
                        if (viewModel.dotsOn)
                          IgnorePointer(
                            child: CustomPaint(
                              painter: DotMatrixPainter(
                                frame: viewModel.selectedFrame,
                                style: viewModel.selectedStyle,
                                opacity: viewModel.dotOpacity,
                                dotSize: viewModel.dotSize,
                                patternScale: viewModel.dotScale,
                                patternOffset: viewModel.dotOffset,
                              ),
                            ),
                          ),

                        // Rule-of-thirds viewfinder grid.
                        if (viewModel.gridOn)
                          IgnorePointer(
                            child: CustomPaint(
                              painter: _RuleOfThirdsPainter(),
                            ),
                          ),

                        // Tap-to-focus reticle.
                        Positioned(
                          left: reticleLeft - 28,
                          top: reticleTop - 28,
                          child: IgnorePointer(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(
                                      DotGrainRadii.sm,
                                    ),
                                    border: Border.all(
                                      color: DotGrainColors.primary,
                                      width: 2,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Container(
                                    width: 6,
                                    height: 6,
                                    decoration: const BoxDecoration(
                                      color: DotGrainColors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: DotGrainColors.surfaceContainerLowest
                                        .withValues(alpha: 0.9),
                                    borderRadius: BorderRadius.circular(
                                      DotGrainRadii.sm,
                                    ),
                                  ),
                                  child: Text(
                                    'AF · LOCK',
                                    style: DotGrainTypography.monoSm(
                                      color: DotGrainColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Shutter flash overlay.
                        IgnorePointer(
                          child: AnimatedOpacity(
                            duration: const Duration(milliseconds: 100),
                            opacity: viewModel.shutterFlashVisible ? 0.7 : 0.0,
                            child: const ColoredBox(
                              color: DotGrainColors.onSurface,
                            ),
                          ),
                        ),

                        // Bottom tap hint and active aspect ratio badge.
                        Positioned(
                          left: DotGrainSpacing.gutterSm,
                          right: DotGrainSpacing.gutterSm,
                          bottom: DotGrainSpacing.gutterSm,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: DotGrainColors
                                          .surfaceContainerLowest
                                          .withValues(alpha: 0.85),
                                      borderRadius: BorderRadius.circular(
                                        DotGrainRadii.full,
                                      ),
                                      border: Border.all(
                                        color: DotGrainColors.outlineVariant,
                                      ),
                                    ),
                                    child: Text(
                                      'Tap to focus',
                                      maxLines: 1,
                                      style: DotGrainTypography.monoSm(
                                        color: DotGrainColors.onSurface,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerRight,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: DotGrainColors
                                          .surfaceContainerLowest
                                          .withValues(alpha: 0.85),
                                      borderRadius: BorderRadius.circular(
                                        DotGrainRadii.full,
                                      ),
                                      border: Border.all(
                                        color: DotGrainColors.outlineVariant,
                                      ),
                                    ),
                                    child: Text(
                                      viewModel.aspectRatio.label,
                                      maxLines: 1,
                                      style: DotGrainTypography.monoSm(
                                        color: DotGrainColors.primary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RuleOfThirdsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = DotGrainColors.onSurface.withValues(alpha: 0.20)
      ..strokeWidth = 1;

    canvas.drawLine(
      Offset(size.width / 3, 0),
      Offset(size.width / 3, size.height),
      paint,
    );
    canvas.drawLine(
      Offset(size.width * 2 / 3, 0),
      Offset(size.width * 2 / 3, size.height),
      paint,
    );
    canvas.drawLine(
      Offset(0, size.height / 3),
      Offset(size.width, size.height / 3),
      paint,
    );
    canvas.drawLine(
      Offset(0, size.height * 2 / 3),
      Offset(size.width, size.height * 2 / 3),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _AspectRatioBar extends StatelessWidget {
  const _AspectRatioBar({required this.viewModel});

  final CameraViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < CameraAspectRatio.values.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            _AspectRatioChip(
              ratio: CameraAspectRatio.values[i],
              isSelected: viewModel.aspectRatio == CameraAspectRatio.values[i],
              onTap: () =>
                  viewModel.selectAspectRatio(CameraAspectRatio.values[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _AspectRatioChip extends StatelessWidget {
  const _AspectRatioChip({
    required this.ratio,
    required this.isSelected,
    required this.onTap,
  });

  final CameraAspectRatio ratio;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected
          ? DotGrainColors.inverseSurface
          : DotGrainColors.surfaceContainer,
      borderRadius: BorderRadius.circular(DotGrainRadii.full),
      child: InkWell(
        borderRadius: BorderRadius.circular(DotGrainRadii.full),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(DotGrainRadii.full),
            border: isSelected
                ? null
                : Border.all(color: DotGrainColors.outlineVariant),
          ),
          child: Text(
            ratio.label,
            maxLines: 1,
            style: DotGrainTypography.monoSm(
              color: isSelected
                  ? DotGrainColors.inverseOnSurface
                  : DotGrainColors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _LensPresetBar extends StatelessWidget {
  const _LensPresetBar({required this.viewModel});

  final CameraViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < CameraViewModel.lensPresets.length; i++) ...[
          if (i > 0) const SizedBox(width: DotGrainSpacing.gutterSm),
          _LensChip(
            preset: CameraViewModel.lensPresets[i],
            isSelected:
                viewModel.activeFocal ==
                CameraViewModel.lensPresets[i].focalLength,
            onTap: () =>
                viewModel.selectLensPreset(CameraViewModel.lensPresets[i]),
          ),
        ],
      ],
    );
  }
}

class _LensChip extends StatelessWidget {
  const _LensChip({
    required this.preset,
    required this.isSelected,
    required this.onTap,
  });

  final LensPreset preset;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected
          ? DotGrainColors.inverseSurface
          : DotGrainColors.surfaceContainer,
      borderRadius: BorderRadius.circular(DotGrainRadii.full),
      child: InkWell(
        borderRadius: BorderRadius.circular(DotGrainRadii.full),
        onTap: onTap,
        child: Container(
          width: 48,
          padding: const EdgeInsets.symmetric(vertical: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(DotGrainRadii.full),
            border: isSelected
                ? null
                : Border.all(color: DotGrainColors.outlineVariant),
          ),
          child: Text(
            preset.label,
            style: DotGrainTypography.monoSm(
              color: isSelected
                  ? DotGrainColors.inverseOnSurface
                  : DotGrainColors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _ShutterDock extends StatelessWidget {
  const _ShutterDock({
    required this.viewModel,
    required this.onOpenFrames,
    required this.onCapture,
    required this.onUpload,
  });

  final CameraViewModel viewModel;
  final VoidCallback onOpenFrames;
  final VoidCallback onCapture;
  final VoidCallback onUpload;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: DotGrainSpacing.gutterXs,
        vertical: DotGrainSpacing.gutterXs,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.bottomLeft,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.bottomLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        StudioIconButton(
                          icon: Icons.grid_view,
                          semanticLabel: 'Choose frame',
                          showBadgeDot:
                              viewModel.dotsOn &&
                              viewModel.selectedFrame != DotFrameType.clean,
                          onPressed: onOpenFrames,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Frames',
                          style: DotGrainTypography.labelSm(
                            color: DotGrainColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: DotGrainSpacing.gutterSm),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        StudioIconButton(
                          icon: Icons.file_upload_outlined,
                          semanticLabel: 'Upload photo',
                          onPressed: onUpload,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Upload',
                          style: DotGrainTypography.labelSm(
                            color: DotGrainColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 112),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    viewModel.selectedFrame.displayName,
                    maxLines: 1,
                    style: DotGrainTypography.monoSm(
                      color: DotGrainColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Semantics(
                button: true,
                label: 'Capture photo',
                child: GestureDetector(
                  onTap: viewModel.isCapturing ? null : onCapture,
                  child: Container(
                    width: 64,
                    height: 64,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: DotGrainColors.surfaceContainerLowest,
                      border: Border.all(
                        color: DotGrainColors.onSurface,
                        width: 2,
                      ),
                    ),
                    child: Container(
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: DotGrainColors.primaryContainer,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Expanded(
            child: Align(
              alignment: Alignment.bottomRight,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  StudioIconButton(
                    icon: Icons.cameraswitch,
                    semanticLabel: 'Switch front or rear camera',
                    onPressed:
                        viewModel.canFlipCamera ? viewModel.flipCamera : null,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Flip',
                    style: DotGrainTypography.labelSm(
                      color: DotGrainColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
