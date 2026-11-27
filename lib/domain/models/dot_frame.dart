/// Supported DotGrain frame styles.
enum DotFrameType {
  mountains,
  wildHorse,
  oceanWave,
  pineForest,
  crescentMoon,
  soaringBird,
  bonsaiTree,
  lighthouse,
  fiveMoons,
  scattered,
  dotCluster,
  moonOrbit,
  littleCluster,
  dotField,
  clean;

  String get label => switch (this) {
        DotFrameType.mountains => 'Mountains',
        DotFrameType.wildHorse => 'Wild Horse',
        DotFrameType.oceanWave => 'Ocean Wave',
        DotFrameType.pineForest => 'Pine Forest',
        DotFrameType.crescentMoon => 'Crescent Moon',
        DotFrameType.soaringBird => 'Soaring Bird',
        DotFrameType.bonsaiTree => 'Bonsai Tree',
        DotFrameType.lighthouse => 'Lighthouse',
        DotFrameType.fiveMoons => 'Five Moons',
        DotFrameType.scattered => 'Scattered',
        DotFrameType.dotCluster => 'Dot Cluster',
        DotFrameType.moonOrbit => 'Moon & Orbit',
        DotFrameType.littleCluster => 'Little Cluster',
        DotFrameType.dotField => 'Dot Field',
        DotFrameType.clean => 'Clean',
      };

  String get displayName => switch (this) {
        DotFrameType.mountains => 'Mountains, dots',
        DotFrameType.wildHorse => 'Wild horse, dots',
        DotFrameType.oceanWave => 'Ocean wave, dots',
        DotFrameType.pineForest => 'Pine forest, dots',
        DotFrameType.crescentMoon => 'Crescent moon, dots',
        DotFrameType.soaringBird => 'Soaring bird, dots',
        DotFrameType.bonsaiTree => 'Bonsai tree, dots',
        DotFrameType.lighthouse => 'Lighthouse, dots',
        DotFrameType.fiveMoons => 'Five moons',
        DotFrameType.scattered => 'Scattered dots',
        DotFrameType.dotCluster => 'Dot cluster',
        DotFrameType.moonOrbit => 'Moon & orbit',
        DotFrameType.littleCluster => 'Little cluster',
        DotFrameType.dotField => 'Dot field',
        DotFrameType.clean => 'Clean',
      };

  bool get hasAaBadge => switch (this) {
        DotFrameType.fiveMoons ||
        DotFrameType.scattered ||
        DotFrameType.dotCluster ||
        DotFrameType.moonOrbit ||
        DotFrameType.littleCluster ||
        DotFrameType.dotField =>
          true,
        DotFrameType.mountains ||
        DotFrameType.wildHorse ||
        DotFrameType.oceanWave ||
        DotFrameType.pineForest ||
        DotFrameType.crescentMoon ||
        DotFrameType.soaringBird ||
        DotFrameType.bonsaiTree ||
        DotFrameType.lighthouse ||
        DotFrameType.clean =>
          false,
      };

  bool get isBitmapMatrix => switch (this) {
        DotFrameType.mountains ||
        DotFrameType.wildHorse ||
        DotFrameType.oceanWave ||
        DotFrameType.pineForest ||
        DotFrameType.crescentMoon ||
        DotFrameType.soaringBird ||
        DotFrameType.bonsaiTree ||
        DotFrameType.lighthouse =>
          true,
        _ => false,
      };
}

/// Visual rendering mode for DotGrain overlays and cutout masks.
enum DotOverlayStyle {
  whiteDots,
  darkDots,
  paperMask,
  darkMask;

  String get label => switch (this) {
        DotOverlayStyle.whiteDots => 'White Dots',
        DotOverlayStyle.darkDots => 'Dark Dots',
        DotOverlayStyle.paperMask => 'Paper Mask',
        DotOverlayStyle.darkMask => 'Dark Mask',
      };

  bool get isMask =>
      this == DotOverlayStyle.paperMask || this == DotOverlayStyle.darkMask;
}

/// Parameter keys for DotGrain frame customization in Editor.
enum DotAdjustmentType {
  patternSize,
  dotSize,
  opacity;

  String get label => switch (this) {
        DotAdjustmentType.patternSize => 'Pattern Size',
        DotAdjustmentType.dotSize => 'Dot Size',
        DotAdjustmentType.opacity => 'Opacity',
      };

  double get min => switch (this) {
        DotAdjustmentType.patternSize => 0.4,
        DotAdjustmentType.dotSize => 0.4,
        DotAdjustmentType.opacity => 0.0,
      };

  double get max => switch (this) {
        DotAdjustmentType.patternSize => 2.0,
        DotAdjustmentType.dotSize => 1.8,
        DotAdjustmentType.opacity => 1.0,
      };

  double get step => 0.05;

  double get neutral => 1.0;
}
