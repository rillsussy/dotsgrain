import 'package:flutter/material.dart';

import '../../../domain/models/dot_frame.dart';
import '../theme/dotgrain_theme.dart';

/// Compact 4-pill switcher for [DotOverlayStyle] options.
class DotStyleSelectorBar extends StatelessWidget {
  const DotStyleSelectorBar({
    super.key,
    required this.selectedStyle,
    required this.onSelect,
    this.compact = false,
  });

  final DotOverlayStyle selectedStyle;
  final ValueChanged<DotOverlayStyle> onSelect;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < DotOverlayStyle.values.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: _StylePill(
              style: DotOverlayStyle.values[i],
              selected: DotOverlayStyle.values[i] == selectedStyle,
              compact: compact,
              onTap: () => onSelect(DotOverlayStyle.values[i]),
            ),
          ),
        ],
      ],
    );
  }
}

class _StylePill extends StatelessWidget {
  const _StylePill({
    required this.style,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  final DotOverlayStyle style;
  final bool selected;
  final bool compact;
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
          padding: EdgeInsets.symmetric(
            horizontal: 6,
            vertical: compact ? 6 : 8,
          ),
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
              style.label,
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
