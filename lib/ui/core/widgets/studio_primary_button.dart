import 'package:flutter/material.dart';

import '../theme/dotgrain_theme.dart';

/// Crimson pill primary CTA button matching `button-primary` in DotGrain.
class StudioPrimaryButton extends StatelessWidget {
  const StudioPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expanded = false,
    this.isLoading = false,
    this.verticalPadding = 10,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expanded;
  final bool isLoading;
  final double verticalPadding;

  @override
  Widget build(BuildContext context) {
    final child = Material(
      color: onPressed == null
          ? DotGrainColors.surfaceContainerHigh
          : DotGrainColors.primaryContainer,
      borderRadius: BorderRadius.circular(DotGrainRadii.full),
      child: InkWell(
        borderRadius: BorderRadius.circular(DotGrainRadii.full),
        onTap: isLoading ? null : onPressed,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 18,
            vertical: verticalPadding,
          ),
          child: Row(
            mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isLoading) ...[
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: DotGrainColors.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 8),
              ] else if (icon != null) ...[
                Icon(
                  icon,
                  size: 16,
                  color: DotGrainColors.onPrimaryContainer,
                ),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: DotGrainTypography.labelLg(
                      color: DotGrainColors.onPrimaryContainer,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return expanded ? SizedBox(width: double.infinity, child: child) : child;
  }
}
