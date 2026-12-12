import 'package:flutter/material.dart';

import '../../../../data/services/image_processor.dart';
import '../../../../data/services/media_service.dart';
import '../../../../domain/models/export_config.dart';
import '../../../../domain/models/photo_edit_state.dart';
import '../../../core/theme/dotgrain_theme.dart';
import '../../../core/widgets/photo_canvas_preview.dart';
import '../../../core/widgets/studio_icon_button.dart';
import '../../../core/widgets/studio_primary_button.dart';
import '../view_models/export_view_model.dart';

class ExportShareScreen extends StatefulWidget {
  const ExportShareScreen({
    super.key,
    required this.editState,
    required this.imageProcessor,
    required this.mediaService,
  });

  final PhotoEditState editState;
  final ImageProcessor imageProcessor;
  final MediaService mediaService;

  @override
  State<ExportShareScreen> createState() => _ExportShareScreenState();
}

class _ExportShareScreenState extends State<ExportShareScreen> {
  late final ExportViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ExportViewModel(
      editState: widget.editState,
      imageProcessor: widget.imageProcessor,
      mediaService: widget.mediaService,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final ok = await _viewModel.saveToPhotos();
    if (!mounted) return;
    final msg = _viewModel.statusMessage;
    if (msg != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: ok
              ? DotGrainColors.surfaceContainerHigh
              : DotGrainColors.primaryContainer,
          content: Text(
            msg,
            style: DotGrainTypography.labelSm(
              color: DotGrainColors.onSurface,
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DotGrainColors.surface,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) {
            final state = _viewModel.editState;
            final cfg = _viewModel.config;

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
                      // Contextual Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          StudioIconButton(
                            icon: Icons.arrow_back,
                            semanticLabel: 'Back to photo editor',
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'Export & Share',
                                  maxLines: 1,
                                  style: DotGrainTypography.headlineMd(
                                    color: DotGrainColors.onSurface,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          StudioIconButton(
                            icon: Icons.photo_camera,
                            semanticLabel: 'Open built-in camera',
                            onPressed: () => Navigator.of(context)
                                .popUntil((route) => route.isFirst),
                          ),
                        ],
                      ),
                      const SizedBox(height: DotGrainSpacing.gutterMd),
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const ClampingScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Compact Final Render Preview Card
                              Container(
                                padding: const EdgeInsets.all(
                                  DotGrainSpacing.gutterMd,
                                ),
                                decoration: BoxDecoration(
                                  color: DotGrainColors.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(
                                    DotGrainRadii.md,
                                  ),
                                  border: Border.all(
                                    color: DotGrainColors.outlineVariant,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 80,
                                      height: 106,
                                      child: FittedBox(
                                        fit: BoxFit.contain,
                                        child: SizedBox(
                                          width: 240,
                                          child: AspectRatio(
                                            aspectRatio: state
                                                .effectiveAspectRatio
                                                .clamp(0.56, 1.78),
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: DotGrainColors
                                                    .surfaceContainerLowest,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                  DotGrainRadii.regular * 3,
                                                ),
                                                border: Border.all(
                                                  color: DotGrainColors
                                                      .outlineVariant,
                                                  width: 3,
                                                ),
                                              ),
                                              clipBehavior: Clip.antiAlias,
                                              child: ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                  DotGrainRadii.regular * 3 - 3,
                                                ),
                                                child: PhotoCanvasPreview(
                                                  state: state,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(
                                      width: DotGrainSpacing.gutterMd,
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  state.fileName,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style:
                                                      DotGrainTypography.labelLg(
                                                    color: DotGrainColors
                                                        .onSurface,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 2,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: DotGrainColors
                                                      .surfaceContainerHigh,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                    DotGrainRadii.full,
                                                  ),
                                                ),
                                                child: Text(
                                                  _viewModel.estimatedSizeLabel,
                                                  style:
                                                      DotGrainTypography.monoSm(
                                                    color:
                                                        DotGrainColors.primary,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            _viewModel.resolutionReadout,
                                            style: DotGrainTypography.monoSm(
                                              color: DotGrainColors
                                                  .onSurfaceVariant,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            state.recipeDescription,
                                            style: DotGrainTypography.labelSm(
                                              color: DotGrainColors
                                                  .onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: DotGrainSpacing.gutterMd),

                              // Format Chips
                              _SectionLabel('FORMAT'),
                              const SizedBox(height: DotGrainSpacing.gutterSm),
                              Row(
                                children: [
                                  for (var i = 0;
                                      i < ExportFormat.values.length;
                                      i++) ...[
                                    if (i > 0)
                                      const SizedBox(
                                        width: DotGrainSpacing.gutterSm,
                                      ),
                                    Expanded(
                                      child: _SelectablePillChip(
                                        label: ExportFormat.values[i].label,
                                        selected:
                                            cfg.format ==
                                            ExportFormat.values[i],
                                        onTap: () => _viewModel.setFormat(
                                          ExportFormat.values[i],
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: DotGrainSpacing.gutterMd),

                              // Resolution Chips
                              _SectionLabel('RESOLUTION'),
                              const SizedBox(height: DotGrainSpacing.gutterSm),
                              Row(
                                children: [
                                  for (var i = 0;
                                      i < ExportScale.values.length;
                                      i++) ...[
                                    if (i > 0)
                                      const SizedBox(
                                        width: DotGrainSpacing.gutterSm,
                                      ),
                                    Expanded(
                                      child: _SelectablePillChip(
                                        label: ExportScale.values[i].label,
                                        selected:
                                            cfg.scale == ExportScale.values[i],
                                        onTap: () => _viewModel.setScale(
                                          ExportScale.values[i],
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: DotGrainSpacing.gutterMd),

                              // Compression Quality Slider
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: DotGrainColors.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(
                                    DotGrainRadii.md,
                                  ),
                                  border: Border.all(
                                    color: DotGrainColors.outlineVariant,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Flexible(
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            alignment: Alignment.centerLeft,
                                            child: Text(
                                              'Compression Quality',
                                              maxLines: 1,
                                              style: DotGrainTypography.labelSm(
                                                color: DotGrainColors.onSurface,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '${cfg.quality}%',
                                          style: DotGrainTypography.monoMd(
                                            color: DotGrainColors.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Slider(
                                      value: cfg.quality.toDouble(),
                                      min: 60,
                                      max: 100,
                                      divisions: 20,
                                      onChanged: (v) =>
                                          _viewModel.setQuality(v.round()),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: DotGrainSpacing.gutterMd),

                              // Metadata Toggle Row
                              Container(
                                padding: const EdgeInsets.all(
                                  DotGrainSpacing.gutterMd,
                                ),
                                decoration: BoxDecoration(
                                  color: DotGrainColors.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(
                                    DotGrainRadii.md,
                                  ),
                                  border: Border.all(
                                    color: DotGrainColors.outlineVariant,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Embed Lens & Dot Recipe',
                                            style: DotGrainTypography.labelSm(
                                              color: DotGrainColors.onSurface,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Keep focal length and grain EXIF',
                                            style: DotGrainTypography.labelSm(
                                              color: DotGrainColors
                                                  .onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(
                                      width: DotGrainSpacing.gutterSm,
                                    ),
                                    _StudioSwitch(
                                      value: cfg.embedMetadata,
                                      onChanged: (_) =>
                                          _viewModel.toggleEmbedMetadata(),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: DotGrainSpacing.gutterMd),

                              // Quick Share Targets
                              _SectionLabel('QUICK SHARE'),
                              const SizedBox(height: DotGrainSpacing.gutterSm),
                              Row(
                                children: [
                                  Expanded(
                                    child: _QuickShareTile(
                                      icon: Icons.wifi_tethering,
                                      label: 'AirDrop',
                                      onTap: () =>
                                          _viewModel.quickShare('AirDrop'),
                                    ),
                                  ),
                                  const SizedBox(
                                    width: DotGrainSpacing.gutterSm,
                                  ),
                                  Expanded(
                                    child: _QuickShareTile(
                                      icon: Icons.chat_bubble_outline,
                                      label: 'Messages',
                                      onTap: () =>
                                          _viewModel.quickShare('Messages'),
                                    ),
                                  ),
                                  const SizedBox(
                                    width: DotGrainSpacing.gutterSm,
                                  ),
                                  Expanded(
                                    child: _QuickShareTile(
                                      icon: Icons.photo_library_outlined,
                                      label: 'Stories',
                                      onTap: () =>
                                          _viewModel.quickShare('Stories'),
                                    ),
                                  ),
                                  const SizedBox(
                                    width: DotGrainSpacing.gutterSm,
                                  ),
                                  Expanded(
                                    child: _QuickShareTile(
                                      icon: Icons.more_horiz,
                                      label: 'More',
                                      onTap: () =>
                                          _viewModel.quickShare('More'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: DotGrainSpacing.gutterSm),
                      StudioPrimaryButton(
                        label: _viewModel.isSaved
                            ? 'Saved to Photos'
                            : 'Save to Photos',
                        icon: _viewModel.isSaved
                            ? Icons.check_circle
                            : Icons.download,
                        expanded: true,
                        isLoading: _viewModel.isExporting,
                        verticalPadding: 12,
                        onPressed: _handleSave,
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

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: DotGrainTypography.labelSm(
        color: DotGrainColors.onSurfaceVariant,
      ).copyWith(letterSpacing: 1.0),
    );
  }
}

class _SelectablePillChip extends StatelessWidget {
  const _SelectablePillChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? DotGrainColors.inverseSurface
          : DotGrainColors.surfaceContainer,
      borderRadius: BorderRadius.circular(DotGrainRadii.full),
      child: InkWell(
        borderRadius: BorderRadius.circular(DotGrainRadii.full),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(DotGrainRadii.full),
            border: selected
                ? null
                : Border.all(color: DotGrainColors.outlineVariant),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: DotGrainTypography.labelSm(
                color: selected
                    ? DotGrainColors.inverseOnSurface
                    : DotGrainColors.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StudioSwitch extends StatelessWidget {
  const _StudioSwitch({
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        width: 44,
        height: 24,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: value
              ? DotGrainColors.primaryContainer
              : DotGrainColors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(DotGrainRadii.full),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 100),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 20,
            height: 20,
            decoration: const BoxDecoration(
              color: DotGrainColors.onPrimaryContainer,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickShareTile extends StatelessWidget {
  const _QuickShareTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: DotGrainColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(DotGrainRadii.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(DotGrainRadii.md),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(DotGrainRadii.md),
            border: Border.all(color: DotGrainColors.outlineVariant),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20, color: DotGrainColors.onSurface),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: DotGrainTypography.labelSm(
                    color: DotGrainColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
