import 'package:flutter/material.dart';

import '../../../domain/models/dot_frame.dart';
import '../../../domain/models/photo_edit_state.dart';
import 'dot_matrix_painter.dart';

/// Live filtered photo canvas with non-destructive crop/rotation, FilmGrain, Vignette, and DotMatrix layers.
class PhotoCanvasPreview extends StatelessWidget {
  const PhotoCanvasPreview({
    super.key,
    required this.state,
    this.showOriginal = false,
  });

  final PhotoEditState state;
  final bool showOriginal;

  @override
  Widget build(BuildContext context) {
    final matrix = ColorFilterMatrix.build(
      brightness: state.brightness,
      contrast: state.contrast,
      saturation: state.saturation,
      warmth: state.warmth,
    );

    final rawImage = RotatedBox(
      quarterTurns: state.quarterTurns % 4,
      child: Image.memory(
        state.imageBytes,
        fit: BoxFit.fill,
        gaplessPlayback: true,
      ),
    );

    final filteredImage = showOriginal
        ? rawImage
        : ColorFiltered(
            colorFilter: ColorFilter.matrix(matrix),
            child: rawImage,
          );

    return Stack(
      fit: StackFit.expand,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final cropW = state.cropRect.width.clamp(0.05, 1.0);
            final cropH = state.cropRect.height.clamp(0.05, 1.0);
            final fullW = constraints.maxWidth / cropW;
            final fullH = constraints.maxHeight / cropH;
            return ClipRect(
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  Positioned(
                    left: -state.cropRect.left * fullW,
                    top: -state.cropRect.top * fullH,
                    width: fullW,
                    height: fullH,
                    child: filteredImage,
                  ),
                ],
              ),
            );
          },
        ),
        if (!showOriginal) ...[
          IgnorePointer(
            child: CustomPaint(
              painter: FilmGrainPainter(intensity: state.grain / 100.0),
            ),
          ),
          if (state.dotStyle != DotOverlayStyle.paperMask)
            const IgnorePointer(
              child: CustomPaint(
                painter: ShadowVignettePainter(),
              ),
            ),
          IgnorePointer(
            child: CustomPaint(
              painter: DotMatrixPainter(
                frame: state.frame,
                style: state.dotStyle,
                opacity: state.dotOpacity,
                dotSize: state.dotSize,
                patternScale: state.dotScale,
                patternOffset: state.dotOffset,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
