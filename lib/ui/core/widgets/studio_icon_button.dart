import 'package:flutter/material.dart';

import '../theme/dotgrain_theme.dart';

/// 36x36 circular studio icon button matching `button-icon` in the DotGrain spec.
class StudioIconButton extends StatelessWidget {
  const StudioIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.isActive = false,
    this.showBadgeDot = false,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final bool isActive;
  final bool showBadgeDot;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: isActive
                ? DotGrainColors.surfaceContainerHigh
                : DotGrainColors.surfaceContainer,
            shape: CircleBorder(
              side: BorderSide(
                color: isActive
                    ? DotGrainColors.primary
                    : DotGrainColors.outlineVariant,
              ),
            ),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onPressed,
              child: SizedBox(
                width: 36,
                height: 36,
                child: Icon(
                  icon,
                  size: 18,
                  color: isActive
                      ? DotGrainColors.primary
                      : DotGrainColors.onSurface,
                ),
              ),
            ),
          ),
          if (showBadgeDot)
            Positioned(
              top: -2,
              right: -2,
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: DotGrainColors.primaryContainer,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: DotGrainColors.surface,
                    width: 1.5,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
