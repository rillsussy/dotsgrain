import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../data/services/image_processor.dart';
import '../../../../data/services/media_service.dart';
import '../../../../domain/models/dot_frame.dart';
import '../../../../domain/models/photo_edit_state.dart';
import '../../../core/theme/dotgrain_theme.dart';
import '../../../core/widgets/dot_matrix_painter.dart';
import '../../../core/widgets/dot_style_selector_bar.dart';
import '../../../core/widgets/frame_selector_grid.dart';
import '../../../core/widgets/photo_canvas_preview.dart';
import '../../../core/widgets/studio_icon_button.dart';
import '../../../core/widgets/studio_primary_button.dart';
import '../../../core/widgets/tick_ruler_slider.dart';
import '../../export/views/export_share_screen.dart';
import '../view_models/editor_view_model.dart';

class PhotoEditorScreen extends StatefulWidget {
  const PhotoEditorScreen({
    super.key,
    required this.initialState,
    required this.imageProcessor,
    required this.mediaService,
  });

  final PhotoEditState initialState;
  final ImageProcessor imageProcessor;
  final MediaService mediaService;

  @override
  State<PhotoEditorScreen> createState() => _PhotoEditorScreenState();
}

class _PhotoEditorScreenState extends State<PhotoEditorScreen> {
  late final EditorViewModel _viewModel;
  Offset? _scaleStartFocal;

  @override
  void initState() {
    super.initState();
    _viewModel = EditorViewModel(initialState: widget.initialState);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _openExport() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ExportShareScreen(
          editState: _viewModel.state,
          imageProcessor: widget.imageProcessor,
          mediaService: widget.mediaService,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;

    return Scaffold(
      backgroundColor: DotGrainColors.surface,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) {
            final state = _viewModel.state;
            final active = _viewModel.activeAdjustment;
            final activeDot = _viewModel.activeDotAdjustment;
            final isCropMode = _viewModel.mode == EditorMode.crop;
            final gesturesActive = !isCropMode &&
                !_viewModel.showingOriginal &&
                state.frame != DotFrameType.clean;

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
                      // Top Studio Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              StudioIconButton(
                                icon: Icons.arrow_back,
                                semanticLabel: 'Back to camera',
                                onPressed: () => Navigator.of(context).pop(),
                              ),
                              const SizedBox(width: DotGrainSpacing.gutterXs),
                              StudioIconButton(
                                icon: Icons.photo_camera,
                                semanticLabel: 'Open built-in camera',
                                onPressed: () => Navigator.of(context).pop(),
                              ),
                            ],
                          ),
                          const SizedBox(width: DotGrainSpacing.gutterSm),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  StudioIconButton(
                                    icon: Icons.undo,
                                    semanticLabel: 'Undo edit',
                                    onPressed: _viewModel.canUndo
                                        ? _viewModel.undo
                                        : null,
                                  ),
                                  const SizedBox(
                                    width: DotGrainSpacing.gutterXs,
                                  ),
                                  StudioPrimaryButton(
                                    label: 'Export Photo',
                                    icon: Icons.ios_share,
                                    verticalPadding: 8,
                                    onPressed: _openExport,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: DotGrainSpacing.gutterSm),

                      // Pinned Main Photo Canvas Stage
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: screenHeight * 0.43,
                        ),
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.all(
                              DotGrainSpacing.gutterSm,
                            ),
                            decoration: BoxDecoration(
                              color: DotGrainColors.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(
                                DotGrainRadii.md,
                              ),
                              border: Border.all(
                                color: DotGrainColors.outlineVariant,
                              ),
                            ),
                            child: AspectRatio(
                              aspectRatio: isCropMode
                                  ? state.orientedAspectRatio
                                  : state.effectiveAspectRatio,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  DotGrainRadii.regular,
                                ),
                                child: LayoutBuilder(
                                  builder: (context, constraints) {
                                    final stageW = constraints.maxWidth;
                                    final stageH = constraints.maxHeight;

                                    if (isCropMode) {
                                      return _CropStage(
                                        state: state,
                                        showOriginal:
                                            _viewModel.showingOriginal,
                                        lockedRatio: _viewModel.cropPreset
                                            .ratioFor(
                                          state.orientedAspectRatio,
                                        ),
                                        onCropStart:
                                            _viewModel.beginCropGesture,
                                        onCropUpdate: _viewModel.updateCropRect,
                                        onCropEnd: _viewModel.commitCropGesture,
                                      );
                                    }

                                    return Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        GestureDetector(
                                          behavior: HitTestBehavior.opaque,
                                          onScaleStart: gesturesActive
                                              ? (details) {
                                                  _scaleStartFocal =
                                                      details.localFocalPoint;
                                                  _viewModel
                                                      .beginDotTransform();
                                                }
                                              : null,
                                          onScaleUpdate: gesturesActive
                                              ? (details) {
                                                  final start =
                                                      _scaleStartFocal ??
                                                          details
                                                              .localFocalPoint;
                                                  final delta =
                                                      details.localFocalPoint -
                                                          start;
                                                  _viewModel.updateDotTransform(
                                                    scaleMultiplier:
                                                        details.scale,
                                                    normalizedDelta: Offset(
                                                      stageW > 0
                                                          ? delta.dx / stageW
                                                          : 0.0,
                                                      stageH > 0
                                                          ? delta.dy / stageH
                                                          : 0.0,
                                                    ),
                                                  );
                                                }
                                              : null,
                                          onScaleEnd: gesturesActive
                                              ? (_) {
                                                  _scaleStartFocal = null;
                                                  _viewModel
                                                      .commitDotTransform();
                                                }
                                              : null,
                                          child: PhotoCanvasPreview(
                                            state: state,
                                            showOriginal:
                                                _viewModel.showingOriginal,
                                          ),
                                        ),
                                          Positioned(
                                            top: DotGrainSpacing.gutterSm,
                                            left: DotGrainSpacing.gutterSm,
                                            right: DotGrainSpacing.gutterSm,
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Flexible(
                                                  child: FittedBox(
                                                    fit: BoxFit.scaleDown,
                                                    alignment:
                                                        Alignment.centerLeft,
                                                    child: Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 10,
                                                        vertical: 4,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: DotGrainColors
                                                            .surfaceContainerLowest
                                                            .withValues(
                                                          alpha: 0.85,
                                                        ),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(
                                                          DotGrainRadii.full,
                                                        ),
                                                        border: Border.all(
                                                          color: DotGrainColors
                                                              .outlineVariant,
                                                        ),
                                                      ),
                                                      child: Text(
                                                        '${state.focalLengthLabel} · ${state.apertureLabel}',
                                                        maxLines: 1,
                                                        style:
                                                            DotGrainTypography
                                                                .monoSm(
                                                          color: DotGrainColors
                                                              .onSurface,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                Flexible(
                                                  child: FittedBox(
                                                    fit: BoxFit.scaleDown,
                                                    alignment:
                                                        Alignment.centerRight,
                                                    child: Material(
                                                      color: _viewModel
                                                              .showingOriginal
                                                          ? DotGrainColors
                                                              .inverseSurface
                                                          : DotGrainColors
                                                              .surfaceContainer
                                                              .withValues(
                                                                alpha: 0.9,
                                                              ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        DotGrainRadii.full,
                                                      ),
                                                      child: InkWell(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(
                                                          DotGrainRadii.full,
                                                        ),
                                                        onTap: _viewModel
                                                            .toggleCompareOriginal,
                                                        child: Container(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                            horizontal: 10,
                                                            vertical: 4,
                                                          ),
                                                          decoration:
                                                              BoxDecoration(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                              DotGrainRadii
                                                                  .full,
                                                            ),
                                                            border: Border.all(
                                                              color: DotGrainColors
                                                                  .outlineVariant,
                                                            ),
                                                          ),
                                                          child: Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .min,
                                                            children: [
                                                              Icon(
                                                                Icons.compare,
                                                                size: 14,
                                                                color: _viewModel
                                                                        .showingOriginal
                                                                    ? DotGrainColors
                                                                        .inverseOnSurface
                                                                    : DotGrainColors
                                                                        .onSurface,
                                                              ),
                                                              const SizedBox(
                                                                width: 4,
                                                              ),
                                                              Text(
                                                                'Original',
                                                                style:
                                                                    DotGrainTypography
                                                                        .labelSm(
                                                                  color: _viewModel
                                                                          .showingOriginal
                                                                      ? DotGrainColors
                                                                          .inverseOnSurface
                                                                      : DotGrainColors
                                                                          .onSurface,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          if (gesturesActive)
                                            Positioned(
                                              bottom: DotGrainSpacing.gutterSm,
                                              left: DotGrainSpacing.gutterSm,
                                              right: DotGrainSpacing.gutterSm,
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Flexible(
                                                    child: FittedBox(
                                                      fit: BoxFit.scaleDown,
                                                      alignment:
                                                          Alignment.centerLeft,
                                                      child: IgnorePointer(
                                                        child: Container(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                            horizontal: 8,
                                                            vertical: 3,
                                                          ),
                                                          decoration:
                                                              BoxDecoration(
                                                            color: DotGrainColors
                                                                .surfaceContainerLowest
                                                                .withValues(
                                                              alpha: 0.85,
                                                            ),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                              DotGrainRadii
                                                                  .full,
                                                            ),
                                                            border: Border.all(
                                                              color: DotGrainColors
                                                                  .outlineVariant,
                                                            ),
                                                          ),
                                                          child: Text(
                                                            'Drag · Pinch',
                                                            style:
                                                                DotGrainTypography
                                                                    .monoSm(
                                                              color:
                                                                  DotGrainColors
                                                                      .onSurface,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  if (state
                                                      .hasCustomDotTransform) ...[
                                                    const SizedBox(width: 6),
                                                    Flexible(
                                                      child: FittedBox(
                                                        fit: BoxFit.scaleDown,
                                                        alignment: Alignment
                                                            .centerRight,
                                                        child: Material(
                                                          color: DotGrainColors
                                                              .surfaceContainerLowest
                                                              .withValues(
                                                            alpha: 0.9,
                                                          ),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(
                                                            DotGrainRadii.full,
                                                          ),
                                                          child: InkWell(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                              DotGrainRadii
                                                                  .full,
                                                            ),
                                                            onTap: _viewModel
                                                                .resetDotPosition,
                                                            child: Container(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .symmetric(
                                                                horizontal: 8,
                                                                vertical: 3,
                                                              ),
                                                              decoration:
                                                                  BoxDecoration(
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                  DotGrainRadii
                                                                      .full,
                                                                ),
                                                                border:
                                                                    Border.all(
                                                                  color:
                                                                      DotGrainColors
                                                                          .primary,
                                                                ),
                                                              ),
                                                              child: Row(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .min,
                                                                children: [
                                                                  const Icon(
                                                                    Icons
                                                                        .center_focus_strong,
                                                                    size: 12,
                                                                    color: DotGrainColors
                                                                        .primary,
                                                                  ),
                                                                  const SizedBox(
                                                                    width: 4,
                                                                  ),
                                                                  Text(
                                                                    'Reset Pos',
                                                                    style: DotGrainTypography
                                                                        .monoSm(
                                                                      color: DotGrainColors
                                                                          .primary,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: DotGrainSpacing.gutterMd),

                      // Scrollable Mode & Tool Controls below pinned canvas
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const ClampingScrollPhysics(),
                          child: Column(
                            children: [
                              _ModeSwitcher(
                                mode: _viewModel.mode,
                                onSelect: _viewModel.setMode,
                              ),
                              const SizedBox(height: DotGrainSpacing.gutterSm),
                              if (_viewModel.mode == EditorMode.edit) ...[
                                _AdjustmentTabBar(
                                  active: active,
                                  onSelect: _viewModel.selectAdjustment,
                                ),
                                const SizedBox(
                                  height: DotGrainSpacing.gutterSm,
                                ),
                                TickRulerSlider(
                                  label: active.label,
                                  valueText: state.formattedValueFor(active),
                                  value: state.valueFor(active),
                                  min: active.min,
                                  max: active.max,
                                  step: active.step,
                                  onChanged: _viewModel.updateActiveAdjustment,
                                  onChangeEnd:
                                      _viewModel.commitActiveAdjustment,
                                ),
                                const SizedBox(
                                  height: DotGrainSpacing.gutterXs,
                                ),
                                TextButton.icon(
                                  onPressed: _viewModel.resetAll,
                                  icon: const Icon(
                                    Icons.restart_alt,
                                    size: 15,
                                    color: DotGrainColors.onSurfaceVariant,
                                  ),
                                  label: Text(
                                    'reset all',
                                    style: DotGrainTypography.labelSm(
                                      color: DotGrainColors.onSurfaceVariant,
                                    ).copyWith(
                                      decoration: TextDecoration.underline,
                                      decorationColor:
                                          DotGrainColors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ] else if (_viewModel.mode == EditorMode.crop) ...[
                                _CropControlsPanel(
                                  selectedPreset: _viewModel.cropPreset,
                                  hasCustomCrop: state.hasCustomCrop,
                                  onSelectPreset: _viewModel.selectCropPreset,
                                  onRotate: _viewModel.rotateRight,
                                  onReset: _viewModel.resetCrop,
                                  onDone: () =>
                                      _viewModel.setMode(EditorMode.edit),
                                ),
                              ] else ...[
                                FrameSelectorGrid(
                                  selectedFrame: state.frame,
                                  previewImageBytes: state.imageBytes,
                                  onSelect: _viewModel.selectFrame,
                                ),
                                const SizedBox(
                                  height: DotGrainSpacing.gutterSm,
                                ),
                                DotStyleSelectorBar(
                                  selectedStyle: state.dotStyle,
                                  onSelect: _viewModel.selectStyle,
                                ),
                                const SizedBox(
                                  height: DotGrainSpacing.gutterSm,
                                ),
                                _DotAdjustmentTabBar(
                                  active: activeDot,
                                  onSelect: _viewModel.selectDotAdjustment,
                                ),
                                const SizedBox(
                                  height: DotGrainSpacing.gutterSm,
                                ),
                                TickRulerSlider(
                                  label: activeDot.label,
                                  valueText:
                                      state.formattedDotValueFor(activeDot),
                                  value: state.dotValueFor(activeDot),
                                  min: activeDot.min,
                                  max: activeDot.max,
                                  step: activeDot.step,
                                  onChanged:
                                      _viewModel.updateActiveDotAdjustment,
                                  onChangeEnd:
                                      _viewModel.commitActiveDotAdjustment,
                                ),
                                const SizedBox(
                                  height: DotGrainSpacing.gutterXs,
                                ),
                                TextButton.icon(
                                  onPressed: _viewModel.resetDots,
                                  icon: const Icon(
                                    Icons.restart_alt,
                                    size: 15,
                                    color: DotGrainColors.onSurfaceVariant,
                                  ),
                                  label: Text(
                                    'reset dots',
                                    style: DotGrainTypography.labelSm(
                                      color: DotGrainColors.onSurfaceVariant,
                                    ).copyWith(
                                      decoration: TextDecoration.underline,
                                      decorationColor:
                                          DotGrainColors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: DotGrainSpacing.gutterSm),
                      StudioPrimaryButton(
                        label: 'Export Photo',
                        icon: Icons.ios_share,
                        expanded: true,
                        onPressed: _openExport,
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

class _ModeSwitcher extends StatelessWidget {
  const _ModeSwitcher({
    required this.mode,
    required this.onSelect,
  });

  final EditorMode mode;
  final ValueChanged<EditorMode> onSelect;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: DotGrainColors.surfaceContainer,
          borderRadius: BorderRadius.circular(DotGrainRadii.full),
          border: Border.all(color: DotGrainColors.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ModePill(
              label: 'Edit',
              icon: Icons.tune,
              selected: mode == EditorMode.edit,
              onTap: () => onSelect(EditorMode.edit),
            ),
            const SizedBox(width: 4),
            _ModePill(
              label: 'Crop',
              icon: Icons.crop,
              selected: mode == EditorMode.crop,
              onTap: () => onSelect(EditorMode.crop),
            ),
            const SizedBox(width: 4),
            _ModePill(
              label: 'Frames',
              icon: Icons.grid_view,
              selected: mode == EditorMode.frames,
              onTap: () => onSelect(EditorMode.frames),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModePill extends StatelessWidget {
  const _ModePill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: selected
              ? DotGrainColors.surfaceContainerLowest
              : Colors.transparent,
          borderRadius: BorderRadius.circular(DotGrainRadii.full),
          border: selected
              ? Border.all(color: DotGrainColors.outlineVariant)
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: selected
                  ? DotGrainColors.primary
                  : DotGrainColors.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: DotGrainTypography.labelSm(
                color: selected
                    ? DotGrainColors.primary
                    : DotGrainColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdjustmentTabBar extends StatelessWidget {
  const _AdjustmentTabBar({
    required this.active,
    required this.onSelect,
  });

  final AdjustmentType active;
  final ValueChanged<AdjustmentType> onSelect;

  IconData _iconFor(AdjustmentType type) => switch (type) {
        AdjustmentType.brightness => Icons.brightness_6,
        AdjustmentType.contrast => Icons.contrast,
        AdjustmentType.saturation => Icons.palette,
        AdjustmentType.warmth => Icons.thermostat,
        AdjustmentType.grain => Icons.blur_on,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: DotGrainColors.surfaceContainer,
        borderRadius: BorderRadius.circular(DotGrainRadii.md),
        border: Border.all(color: DotGrainColors.outlineVariant),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final type in AdjustmentType.values)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: GestureDetector(
                  onTap: () => onSelect(type),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 100),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: active == type
                          ? DotGrainColors.surfaceContainerLowest
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(
                        DotGrainRadii.regular,
                      ),
                      border: active == type
                          ? Border.all(color: DotGrainColors.outlineVariant)
                          : null,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _iconFor(type),
                          size: 18,
                          color: active == type
                              ? DotGrainColors.primary
                              : DotGrainColors.onSurfaceVariant,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          type.label,
                          style: DotGrainTypography.labelSm(
                            color: active == type
                                ? DotGrainColors.primary
                                : DotGrainColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DotAdjustmentTabBar extends StatelessWidget {
  const _DotAdjustmentTabBar({
    required this.active,
    required this.onSelect,
  });

  final DotAdjustmentType active;
  final ValueChanged<DotAdjustmentType> onSelect;

  IconData _iconFor(DotAdjustmentType type) => switch (type) {
        DotAdjustmentType.patternSize => Icons.open_in_full,
        DotAdjustmentType.dotSize => Icons.blur_circular,
        DotAdjustmentType.opacity => Icons.opacity,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: DotGrainColors.surfaceContainer,
        borderRadius: BorderRadius.circular(DotGrainRadii.md),
        border: Border.all(color: DotGrainColors.outlineVariant),
      ),
      child: Row(
        children: [
          for (var i = 0; i < DotAdjustmentType.values.length; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: GestureDetector(
                onTap: () => onSelect(DotAdjustmentType.values[i]),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 100),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: active == DotAdjustmentType.values[i]
                        ? DotGrainColors.surfaceContainerLowest
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(
                      DotGrainRadii.regular,
                    ),
                    border: active == DotAdjustmentType.values[i]
                        ? Border.all(color: DotGrainColors.outlineVariant)
                        : null,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _iconFor(DotAdjustmentType.values[i]),
                        size: 17,
                        color: active == DotAdjustmentType.values[i]
                            ? DotGrainColors.primary
                            : DotGrainColors.onSurfaceVariant,
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          DotAdjustmentType.values[i].label,
                          maxLines: 1,
                          style: DotGrainTypography.labelSm(
                            color: active == DotAdjustmentType.values[i]
                                ? DotGrainColors.primary
                                : DotGrainColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

enum _CropHandle {
  topLeft,
  topRight,
  bottomLeft,
  bottomRight,
  move,
}

class _CropStage extends StatefulWidget {
  const _CropStage({
    required this.state,
    required this.showOriginal,
    required this.lockedRatio,
    required this.onCropStart,
    required this.onCropUpdate,
    required this.onCropEnd,
  });

  final PhotoEditState state;
  final bool showOriginal;
  final double? lockedRatio;
  final VoidCallback onCropStart;
  final ValueChanged<Rect> onCropUpdate;
  final VoidCallback onCropEnd;

  @override
  State<_CropStage> createState() => _CropStageState();
}

class _CropStageState extends State<_CropStage> {
  _CropHandle? _activeHandle;
  Offset? _dragStartPos;
  Rect? _dragStartRect;

  _CropHandle _hitTestHandle(Offset localPos, Size size, Rect cropRect) {
    final pxRect = Rect.fromLTRB(
      cropRect.left * size.width,
      cropRect.top * size.height,
      cropRect.right * size.width,
      cropRect.bottom * size.height,
    );
    const hitRadius = 28.0;
    final corners = <(_CropHandle, Offset)>[
      (_CropHandle.topLeft, pxRect.topLeft),
      (_CropHandle.topRight, pxRect.topRight),
      (_CropHandle.bottomLeft, pxRect.bottomLeft),
      (_CropHandle.bottomRight, pxRect.bottomRight),
    ];

    _CropHandle? best;
    var bestDist = hitRadius;
    for (final (handle, pt) in corners) {
      final d = (localPos - pt).distance;
      if (d <= bestDist) {
        bestDist = d;
        best = handle;
      }
    }
    return best ?? _CropHandle.move;
  }

  Rect _computeUpdatedRect(Offset localPos, Size size) {
    final startPos = _dragStartPos!;
    final startRect = _dragStartRect!;
    final dx = size.width > 0 ? (localPos.dx - startPos.dx) / size.width : 0.0;
    final dy =
        size.height > 0 ? (localPos.dy - startPos.dy) / size.height : 0.0;
    const minSide = 0.15;

    if (_activeHandle == _CropHandle.move) {
      final left = (startRect.left + dx).clamp(0.0, 1.0 - startRect.width);
      final top = (startRect.top + dy).clamp(0.0, 1.0 - startRect.height);
      return Rect.fromLTWH(left, top, startRect.width, startRect.height);
    }

    final double anchorX;
    final double anchorY;
    final double movingX;
    final double movingY;
    final int signX;
    final int signY;

    switch (_activeHandle!) {
      case _CropHandle.topLeft:
        anchorX = startRect.right;
        anchorY = startRect.bottom;
        movingX = (startRect.left + dx).clamp(0.0, anchorX - minSide);
        movingY = (startRect.top + dy).clamp(0.0, anchorY - minSide);
        signX = -1;
        signY = -1;
      case _CropHandle.topRight:
        anchorX = startRect.left;
        anchorY = startRect.bottom;
        movingX = (startRect.right + dx).clamp(anchorX + minSide, 1.0);
        movingY = (startRect.top + dy).clamp(0.0, anchorY - minSide);
        signX = 1;
        signY = -1;
      case _CropHandle.bottomLeft:
        anchorX = startRect.right;
        anchorY = startRect.top;
        movingX = (startRect.left + dx).clamp(0.0, anchorX - minSide);
        movingY = (startRect.bottom + dy).clamp(anchorY + minSide, 1.0);
        signX = -1;
        signY = 1;
      case _CropHandle.bottomRight:
        anchorX = startRect.left;
        anchorY = startRect.top;
        movingX = (startRect.right + dx).clamp(anchorX + minSide, 1.0);
        movingY = (startRect.bottom + dy).clamp(anchorY + minSide, 1.0);
        signX = 1;
        signY = 1;
      case _CropHandle.move:
        return startRect;
    }

    var w = (movingX - anchorX).abs();
    var h = (movingY - anchorY).abs();

    final locked = widget.lockedRatio;
    if (locked != null && locked > 0) {
      final normRatio = locked / widget.state.orientedAspectRatio;
      final maxW = signX < 0 ? anchorX : (1.0 - anchorX);
      final maxH = signY < 0 ? anchorY : (1.0 - anchorY);

      if (w / math.max(h, 0.001) > normRatio) {
        h = w / normRatio;
      } else {
        w = h * normRatio;
      }

      if (w > maxW) {
        w = maxW;
        h = w / normRatio;
      }
      if (h > maxH) {
        h = maxH;
        w = h * normRatio;
      }
      if (w < minSide) {
        w = minSide;
        h = w / normRatio;
      }
      if (h < minSide) {
        h = minSide;
        w = h * normRatio;
      }
    }

    final left = signX < 0 ? anchorX - w : anchorX;
    final top = signY < 0 ? anchorY - h : anchorY;
    return Rect.fromLTWH(
      left.clamp(0.0, 1.0 - minSide),
      top.clamp(0.0, 1.0 - minSide),
      w.clamp(minSide, 1.0),
      h.clamp(minSide, 1.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final matrix = ColorFilterMatrix.build(
      brightness: widget.state.brightness,
      contrast: widget.state.contrast,
      saturation: widget.state.saturation,
      warmth: widget.state.warmth,
    );

    final rawImage = RotatedBox(
      quarterTurns: widget.state.quarterTurns % 4,
      child: Image.memory(
        widget.state.imageBytes,
        fit: BoxFit.fill,
        gaplessPlayback: true,
      ),
    );

    final displayedImage = widget.showOriginal
        ? rawImage
        : ColorFiltered(
            colorFilter: ColorFilter.matrix(matrix),
            child: rawImage,
          );

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanStart: (details) {
            _activeHandle = _hitTestHandle(
              details.localPosition,
              size,
              widget.state.cropRect,
            );
            _dragStartPos = details.localPosition;
            _dragStartRect = widget.state.cropRect;
            widget.onCropStart();
          },
          onPanUpdate: (details) {
            if (_activeHandle == null ||
                _dragStartPos == null ||
                _dragStartRect == null) {
              return;
            }
            widget.onCropUpdate(
              _computeUpdatedRect(details.localPosition, size),
            );
          },
          onPanEnd: (_) {
            _activeHandle = null;
            _dragStartPos = null;
            _dragStartRect = null;
            widget.onCropEnd();
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              displayedImage,
              IgnorePointer(
                child: CustomPaint(
                  painter: _CropOverlayPainter(
                    cropRect: widget.state.cropRect,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CropOverlayPainter extends CustomPainter {
  const _CropOverlayPainter({required this.cropRect});

  final Rect cropRect;

  @override
  void paint(Canvas canvas, Size size) {
    final pxRect = Rect.fromLTRB(
      cropRect.left * size.width,
      cropRect.top * size.height,
      cropRect.right * size.width,
      cropRect.bottom * size.height,
    );

    // Dark scrim outside the crop box.
    final scrimPath = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRect(pxRect);
    canvas.drawPath(
      scrimPath,
      Paint()..color = const Color(0x990D0D0D),
    );

    // Rule-of-thirds grid inside the crop box.
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.32)
      ..strokeWidth = 0.8;
    for (var i = 1; i <= 2; i++) {
      final gx = pxRect.left + pxRect.width * (i / 3);
      final gy = pxRect.top + pxRect.height * (i / 3);
      canvas.drawLine(
        Offset(gx, pxRect.top),
        Offset(gx, pxRect.bottom),
        gridPaint,
      );
      canvas.drawLine(
        Offset(pxRect.left, gy),
        Offset(pxRect.right, gy),
        gridPaint,
      );
    }

    // Crisp outer border.
    canvas.drawRect(
      pxRect,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    // L-shaped crimson/white corner handles.
    final handleLen = math.min(18.0, math.min(pxRect.width, pxRect.height) * 0.3);
    final handlePaint = Paint()
      ..color = DotGrainColors.primary
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    // Top-left
    canvas.drawLine(
      pxRect.topLeft,
      pxRect.topLeft + Offset(handleLen, 0),
      handlePaint,
    );
    canvas.drawLine(
      pxRect.topLeft,
      pxRect.topLeft + Offset(0, handleLen),
      handlePaint,
    );
    // Top-right
    canvas.drawLine(
      pxRect.topRight,
      pxRect.topRight + Offset(-handleLen, 0),
      handlePaint,
    );
    canvas.drawLine(
      pxRect.topRight,
      pxRect.topRight + Offset(0, handleLen),
      handlePaint,
    );
    // Bottom-left
    canvas.drawLine(
      pxRect.bottomLeft,
      pxRect.bottomLeft + Offset(handleLen, 0),
      handlePaint,
    );
    canvas.drawLine(
      pxRect.bottomLeft,
      pxRect.bottomLeft + Offset(0, -handleLen),
      handlePaint,
    );
    // Bottom-right
    canvas.drawLine(
      pxRect.bottomRight,
      pxRect.bottomRight + Offset(-handleLen, 0),
      handlePaint,
    );
    canvas.drawLine(
      pxRect.bottomRight,
      pxRect.bottomRight + Offset(0, -handleLen),
      handlePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CropOverlayPainter oldDelegate) {
    return oldDelegate.cropRect != cropRect;
  }
}

class _CropControlsPanel extends StatelessWidget {
  const _CropControlsPanel({
    required this.selectedPreset,
    required this.hasCustomCrop,
    required this.onSelectPreset,
    required this.onRotate,
    required this.onReset,
    required this.onDone,
  });

  final CropAspectPreset selectedPreset;
  final bool hasCustomCrop;
  final ValueChanged<CropAspectPreset> onSelectPreset;
  final VoidCallback onRotate;
  final VoidCallback onReset;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: DotGrainColors.surfaceContainer,
            borderRadius: BorderRadius.circular(DotGrainRadii.md),
            border: Border.all(color: DotGrainColors.outlineVariant),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                for (var i = 0; i < CropAspectPreset.values.length; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  _CropAspectChip(
                    preset: CropAspectPreset.values[i],
                    selected: CropAspectPreset.values[i] == selectedPreset,
                    onTap: () => onSelectPreset(CropAspectPreset.values[i]),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: DotGrainSpacing.gutterSm),
        Row(
          children: [
            Expanded(
              child: _CropActionPill(
                icon: Icons.rotate_right,
                label: 'Rotate 90°',
                onTap: onRotate,
              ),
            ),
            const SizedBox(width: DotGrainSpacing.gutterSm),
            Expanded(
              child: _CropActionPill(
                icon: Icons.restart_alt,
                label: 'Reset Crop',
                enabled: hasCustomCrop ||
                    selectedPreset != CropAspectPreset.free,
                onTap: onReset,
              ),
            ),
            const SizedBox(width: DotGrainSpacing.gutterSm),
            Expanded(
              child: _CropActionPill(
                icon: Icons.check,
                label: 'Done',
                primary: true,
                onTap: onDone,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CropAspectChip extends StatelessWidget {
  const _CropAspectChip({
    required this.preset,
    required this.selected,
    required this.onTap,
  });

  final CropAspectPreset preset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? DotGrainColors.inverseSurface
          : DotGrainColors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(DotGrainRadii.full),
      child: InkWell(
        borderRadius: BorderRadius.circular(DotGrainRadii.full),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(DotGrainRadii.full),
            border: selected
                ? null
                : Border.all(color: DotGrainColors.outlineVariant),
          ),
          child: Text(
            preset.label,
            style: DotGrainTypography.labelSm(
              color: selected
                  ? DotGrainColors.inverseOnSurface
                  : DotGrainColors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _CropActionPill extends StatelessWidget {
  const _CropActionPill({
    required this.icon,
    required this.label,
    required this.onTap,
    this.enabled = true,
    this.primary = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool enabled;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final bgColor = primary
        ? DotGrainColors.inverseSurface
        : DotGrainColors.surfaceContainerLow;
    final fgColor = !enabled
        ? DotGrainColors.onSurfaceVariant.withValues(alpha: 0.45)
        : (primary
            ? DotGrainColors.inverseOnSurface
            : DotGrainColors.onSurface);

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(DotGrainRadii.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(DotGrainRadii.md),
        onTap: enabled ? onTap : null,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(DotGrainRadii.md),
            border: primary
                ? null
                : Border.all(color: DotGrainColors.outlineVariant),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 15, color: fgColor),
                const SizedBox(width: 5),
                Text(
                  label,
                  maxLines: 1,
                  style: DotGrainTypography.labelSm(color: fgColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
