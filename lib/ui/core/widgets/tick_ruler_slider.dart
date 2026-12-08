import 'package:flutter/material.dart';

import '../theme/dotgrain_theme.dart';

/// Precision tick-ruler slider with faded edge ticks and crimson vertical needle.
class TickRulerSlider extends StatelessWidget {
  const TickRulerSlider({
    super.key,
    required this.label,
    required this.valueText,
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.onChanged,
    this.onChangeEnd,
  });

  final String label;
  final String valueText;
  final double value;
  final double min;
  final double max;
  final double step;
  final ValueChanged<double> onChanged;
  final ValueChanged<double>? onChangeEnd;

  double _valueFromDx(double dx, double width) {
    final usableStart = width * 0.06;
    final usableWidth = width * 0.88;
    final ratio = ((dx - usableStart) / usableWidth).clamp(0.0, 1.0);
    final raw = min + ratio * (max - min);
    final snapped = (raw / step).round() * step;
    return snapped.clamp(min, max);
  }

  @override
  Widget build(BuildContext context) {
    final ratio = ((value - min) / (max - min)).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: DotGrainTypography.labelSm(
                      color: DotGrainColors.onSurface,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                valueText,
                style: DotGrainTypography.monoMd(
                  color: DotGrainColors.primary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final needleX = width * (0.06 + ratio * 0.88);

            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (details) {
                final next = _valueFromDx(details.localPosition.dx, width);
                onChanged(next);
                onChangeEnd?.call(next);
              },
              onHorizontalDragUpdate: (details) {
                final next = _valueFromDx(details.localPosition.dx, width);
                onChanged(next);
              },
              onHorizontalDragEnd: (_) {
                onChangeEnd?.call(value);
              },
              child: Container(
                height: 44,
                decoration: BoxDecoration(
                  color: DotGrainColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(DotGrainRadii.md),
                  border: Border.all(color: DotGrainColors.outlineVariant),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          colors: [
                            Colors.transparent,
                            Colors.white,
                            Colors.white,
                            Colors.transparent,
                          ],
                          stops: [0.0, 0.12, 0.88, 1.0],
                        ).createShader(bounds),
                        blendMode: BlendMode.dstIn,
                        child: CustomPaint(
                          painter: _TickRulerPainter(),
                        ),
                      ),
                    ),
                    Positioned(
                      left: needleX - 1,
                      top: 6,
                      bottom: 6,
                      child: Container(
                        width: 2,
                        decoration: BoxDecoration(
                          color: DotGrainColors.primaryContainer,
                          borderRadius: BorderRadius.circular(
                            DotGrainRadii.full,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _TickRulerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final minorPaint = Paint()
      ..color = DotGrainColors.onSurfaceVariant.withValues(alpha: 0.45)
      ..strokeWidth = 1;

    final majorPaint = Paint()
      ..color = DotGrainColors.onSurface.withValues(alpha: 0.85)
      ..strokeWidth = 2;

    final centerY = size.height / 2;
    const leftPad = 12.0;
    final rightEdge = size.width - 12.0;

    for (var x = leftPad; x <= rightEdge; x += 10) {
      final isMajor = ((x - leftPad).round() % 50) == 0;
      if (isMajor) {
        canvas.drawLine(
          Offset(x, centerY - 12),
          Offset(x, centerY + 12),
          majorPaint,
        );
      } else {
        canvas.drawLine(
          Offset(x, centerY - 7),
          Offset(x, centerY + 7),
          minorPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
