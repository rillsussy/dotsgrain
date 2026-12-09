import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../domain/models/dot_frame.dart';
import '../theme/dotgrain_theme.dart';
import 'dot_matrix_painter.dart';

/// Horizontal scrollable preview strip for choosing DotGrain frames.
class FrameSelectorGrid extends StatelessWidget {
  const FrameSelectorGrid({
    super.key,
    required this.selectedFrame,
    required this.onSelect,
    this.previewImageBytes,
  });

  final DotFrameType selectedFrame;
  final ValueChanged<DotFrameType> onSelect;
  final Uint8List? previewImageBytes;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(DotGrainSpacing.gutterSm),
      decoration: BoxDecoration(
        color: DotGrainColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(DotGrainRadii.md),
        border: Border.all(color: DotGrainColors.outlineVariant),
      ),
      child: SizedBox(
        height: 112,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          itemCount: DotFrameType.values.length,
          separatorBuilder: (_, _) =>
              const SizedBox(width: DotGrainSpacing.gutterSm),
          itemBuilder: (context, index) {
            final frame = DotFrameType.values[index];
            return DotFrameCard(
              frame: frame,
              isSelected: frame == selectedFrame,
              previewImageBytes: previewImageBytes,
              width: 94,
              onTap: () => onSelect(frame),
            );
          },
        ),
      ),
    );
  }
}

/// Reusable DotGrain frame preview card used in both the horizontal strip and 2-column sheet.
class DotFrameCard extends StatelessWidget {
  const DotFrameCard({
    super.key,
    required this.frame,
    required this.isSelected,
    required this.onTap,
    this.previewImageBytes,
    this.width,
  });

  final DotFrameType frame;
  final bool isSelected;
  final VoidCallback onTap;
  final Uint8List? previewImageBytes;
  final double? width;

  static const Color _cardPaperColor = Color(0xFFF2EFE9);
  static const Color _cardDotColor = Color(0xFF3E352D);

  @override
  Widget build(BuildContext context) {
    final isClean = frame == DotFrameType.clean;

    final content = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        AspectRatio(
          aspectRatio: 4 / 3,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            decoration: BoxDecoration(
              color: isClean ? Colors.white : _cardPaperColor,
              borderRadius: BorderRadius.circular(DotGrainRadii.regular),
              border: Border.all(
                color: isSelected
                    ? DotGrainColors.primary
                    : DotGrainColors.outlineVariant,
                width: isSelected ? 2 : 1,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(
                DotGrainRadii.regular - (isSelected ? 2 : 1),
              ),
              child: isClean
                  ? _buildCleanThumbnail()
                  : _buildDotCardThumbnail(),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          frame.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: DotGrainTypography.labelSm(
            color: isSelected
                ? DotGrainColors.onSurface
                : DotGrainColors.onSurfaceVariant,
          ),
        ),
      ],
    );

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: width != null ? SizedBox(width: width, child: content) : content,
    );
  }

  Widget _buildCleanThumbnail() {
    return const ColoredBox(color: Colors.white);
  }

  Widget _buildDotCardThumbnail() {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: _cardPaperColor),
        CustomPaint(
          painter: _CardPerimeterTicksPainter(),
        ),
        CustomPaint(
          painter: DotMatrixPainter(
            frame: frame,
            style: DotOverlayStyle.darkDots,
            fillFrameBox: true,
            includePaperTexture: false,
            dotColorOverride: _cardDotColor,
          ),
        ),
        if (frame.hasAaBadge)
          Positioned(
            top: 4,
            left: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 5,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.88),
                borderRadius: BorderRadius.circular(DotGrainRadii.full),
                border: Border.all(
                  color: const Color(0x22000000),
                  width: 0.5,
                ),
              ),
              child: Text(
                'Aa',
                style: DotGrainTypography.monoSm(
                  color: const Color(0xFF231E1A),
                ).copyWith(fontSize: 9, height: 1.0),
              ),
            ),
          ),
      ],
    );
  }
}

class _CardPerimeterTicksPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final tickPaint = Paint()
      ..color = const Color(0x383E352D)
      ..strokeWidth = 0.8;
    final cornerDotPaint = Paint()
      ..color = const Color(0x4A3E352D)
      ..style = PaintingStyle.fill;

    const inset = 2.5;
    const step = 8.0;

    for (var x = inset + step; x <= size.width - inset - step; x += step) {
      final isMid = ((x - size.width / 2).abs() < step * 0.6);
      final len = isMid ? 3.5 : 2.0;
      canvas.drawLine(
        Offset(x, inset),
        Offset(x, inset + len),
        tickPaint,
      );
      canvas.drawLine(
        Offset(x, size.height - inset),
        Offset(x, size.height - inset - len),
        tickPaint,
      );
    }

    for (var y = inset + step; y <= size.height - inset - step; y += step) {
      final isMid = ((y - size.height / 2).abs() < step * 0.6);
      final len = isMid ? 3.5 : 2.0;
      canvas.drawLine(
        Offset(inset, y),
        Offset(inset + len, y),
        tickPaint,
      );
      canvas.drawLine(
        Offset(size.width - inset, y),
        Offset(size.width - inset - len, y),
        tickPaint,
      );
    }

    const cornerOffset = 4.0;
    for (final pt in [
      Offset(cornerOffset, cornerOffset),
      Offset(size.width - cornerOffset, cornerOffset),
      Offset(cornerOffset, size.height - cornerOffset),
      Offset(size.width - cornerOffset, size.height - cornerOffset),
    ]) {
      canvas.drawCircle(pt, 0.9, cornerDotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
