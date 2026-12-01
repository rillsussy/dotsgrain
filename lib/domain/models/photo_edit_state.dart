import 'dart:typed_data';
import 'dart:ui';

import 'dot_frame.dart';

/// Aspect ratio presets available in the Photo Editor Crop menu.
enum CropAspectPreset {
  free,
  original,
  square,
  portrait45,
  portrait34,
  landscape43,
  wide169;

  String get label => switch (this) {
        CropAspectPreset.free => 'Free',
        CropAspectPreset.original => 'Original',
        CropAspectPreset.square => '1:1',
        CropAspectPreset.portrait45 => '4:5',
        CropAspectPreset.portrait34 => '3:4',
        CropAspectPreset.landscape43 => '4:3',
        CropAspectPreset.wide169 => '16:9',
      };

  double? ratioFor(double sourceAspectRatio) => switch (this) {
        CropAspectPreset.free => null,
        CropAspectPreset.original => sourceAspectRatio,
        CropAspectPreset.square => 1.0,
        CropAspectPreset.portrait45 => 4 / 5,
        CropAspectPreset.portrait34 => 3 / 4,
        CropAspectPreset.landscape43 => 4 / 3,
        CropAspectPreset.wide169 => 16 / 9,
      };
}

/// Adjustment parameter keys in the Photo Editor.
enum AdjustmentType {
  brightness,
  contrast,
  saturation,
  warmth,
  grain;

  String get label => switch (this) {
        AdjustmentType.brightness => 'Brightness',
        AdjustmentType.contrast => 'Contrast',
        AdjustmentType.saturation => 'Saturation',
        AdjustmentType.warmth => 'Warmth',
        AdjustmentType.grain => 'Grain',
      };

  double get min => switch (this) {
        AdjustmentType.brightness => 70,
        AdjustmentType.contrast => 70,
        AdjustmentType.saturation => 0,
        AdjustmentType.warmth => 0,
        AdjustmentType.grain => 0,
      };

  double get max => switch (this) {
        AdjustmentType.brightness => 130,
        AdjustmentType.contrast => 150,
        AdjustmentType.saturation => 160,
        AdjustmentType.warmth => 60,
        AdjustmentType.grain => 100,
      };

  double get step => switch (this) {
        AdjustmentType.grain => 5,
        _ => 2,
      };

  double get neutral => switch (this) {
        AdjustmentType.brightness => 100,
        AdjustmentType.contrast => 100,
        AdjustmentType.saturation => 100,
        AdjustmentType.warmth => 0,
        AdjustmentType.grain => 0,
      };

  bool get isSigned => switch (this) {
        AdjustmentType.brightness ||
        AdjustmentType.contrast ||
        AdjustmentType.saturation =>
          true,
        AdjustmentType.warmth || AdjustmentType.grain => false,
      };
}

/// Immutable snapshot of a photo and its active DotGrain adjustments.
class PhotoEditState {
  const PhotoEditState({
    required this.imageBytes,
    required this.fileName,
    required this.sourceWidth,
    required this.sourceHeight,
    this.focalLengthLabel = '35MM',
    this.apertureLabel = 'f/2.0',
    this.brightness = 102,
    this.contrast = 112,
    this.saturation = 92,
    this.warmth = 10,
    this.grain = 35,
    this.frame = DotFrameType.mountains,
    this.dotStyle = DotOverlayStyle.whiteDots,
    this.dotOpacity = 1.0,
    this.dotSize = 1.0,
    this.dotScale = 1.0,
    this.dotOffset = Offset.zero,
    this.cropRect = const Rect.fromLTWH(0, 0, 1, 1),
    this.quarterTurns = 0,
  });

  final Uint8List imageBytes;
  final String fileName;
  final int sourceWidth;
  final int sourceHeight;
  final String focalLengthLabel;
  final String apertureLabel;

  /// Percentage values matching the DotGrain studio spec.
  final double brightness; // 70..130, neutral 100
  final double contrast; // 70..150, neutral 100
  final double saturation; // 0..160, neutral 100
  final double warmth; // 0..60, neutral 0
  final double grain; // 0..100, neutral 0
  final DotFrameType frame;
  final DotOverlayStyle dotStyle;
  final double dotOpacity;
  final double dotSize;
  final double dotScale;
  final Offset dotOffset;

  /// Normalized crop rectangle (`0..1`) in oriented image space.
  final Rect cropRect;

  /// Clockwise 90-degree rotation count (`0..3`).
  final int quarterTurns;

  int get orientedWidth => quarterTurns.isOdd ? sourceHeight : sourceWidth;

  int get orientedHeight => quarterTurns.isOdd ? sourceWidth : sourceHeight;

  double get sourceAspectRatio =>
      sourceHeight > 0 ? sourceWidth / sourceHeight : 3 / 4;

  double get orientedAspectRatio =>
      orientedHeight > 0 ? orientedWidth / orientedHeight : 3 / 4;

  int get croppedWidth =>
      (orientedWidth * cropRect.width).round().clamp(
            1,
            orientedWidth > 0 ? orientedWidth : 1,
          );

  int get croppedHeight =>
      (orientedHeight * cropRect.height).round().clamp(
            1,
            orientedHeight > 0 ? orientedHeight : 1,
          );

  double get effectiveAspectRatio =>
      croppedHeight > 0 ? croppedWidth / croppedHeight : 3 / 4;

  bool get hasCustomDotTransform =>
      (dotScale - 1.0).abs() > 0.001 || dotOffset.distance > 0.001;

  bool get hasCustomCrop =>
      quarterTurns % 4 != 0 ||
      cropRect.left.abs() > 0.001 ||
      cropRect.top.abs() > 0.001 ||
      (cropRect.width - 1.0).abs() > 0.001 ||
      (cropRect.height - 1.0).abs() > 0.001;

  double valueFor(AdjustmentType type) => switch (type) {
        AdjustmentType.brightness => brightness,
        AdjustmentType.contrast => contrast,
        AdjustmentType.saturation => saturation,
        AdjustmentType.warmth => warmth,
        AdjustmentType.grain => grain,
      };

  String formattedValueFor(AdjustmentType type) {
    final val = valueFor(type).round();
    if (type.isSigned) {
      final delta = val - 100;
      return '${delta >= 0 ? '+' : ''}$delta%';
    }
    return '$val%';
  }

  double dotValueFor(DotAdjustmentType type) => switch (type) {
        DotAdjustmentType.patternSize => dotScale,
        DotAdjustmentType.dotSize => dotSize,
        DotAdjustmentType.opacity => dotOpacity,
      };

  String formattedDotValueFor(DotAdjustmentType type) =>
      '${(dotValueFor(type) * 100).round()}%';

  String get grainIsoLabel {
    if (grain <= 0) return 'No Grain';
    final iso = (100 + (grain * 20)).round();
    final roundedIso = (iso / 100).round() * 100;
    return 'ISO $roundedIso Grain';
  }

  String get recipeDescription => frame == DotFrameType.clean
      ? 'Clean Film · $grainIsoLabel'
      : '${frame.displayName} · ${dotStyle.label} · $grainIsoLabel';

  PhotoEditState withAdjustment(AdjustmentType type, double value) {
    return switch (type) {
      AdjustmentType.brightness => copyWith(brightness: value),
      AdjustmentType.contrast => copyWith(contrast: value),
      AdjustmentType.saturation => copyWith(saturation: value),
      AdjustmentType.warmth => copyWith(warmth: value),
      AdjustmentType.grain => copyWith(grain: value),
    };
  }

  PhotoEditState withDotAdjustment(DotAdjustmentType type, double value) {
    final clamped = value.clamp(type.min, type.max);
    return switch (type) {
      DotAdjustmentType.patternSize => copyWith(dotScale: clamped),
      DotAdjustmentType.dotSize => copyWith(dotSize: clamped),
      DotAdjustmentType.opacity => copyWith(dotOpacity: clamped),
    };
  }

  PhotoEditState resetAdjustments() {
    return copyWith(
      brightness: AdjustmentType.brightness.neutral,
      contrast: AdjustmentType.contrast.neutral,
      saturation: AdjustmentType.saturation.neutral,
      warmth: AdjustmentType.warmth.neutral,
      grain: AdjustmentType.grain.neutral,
    );
  }

  PhotoEditState resetDotLayout() {
    return copyWith(
      dotOpacity: 1.0,
      dotSize: 1.0,
      dotScale: 1.0,
      dotOffset: Offset.zero,
    );
  }

  PhotoEditState resetCrop() {
    return copyWith(
      cropRect: const Rect.fromLTWH(0, 0, 1, 1),
      quarterTurns: 0,
    );
  }

  PhotoEditState copyWith({
    Uint8List? imageBytes,
    String? fileName,
    int? sourceWidth,
    int? sourceHeight,
    String? focalLengthLabel,
    String? apertureLabel,
    double? brightness,
    double? contrast,
    double? saturation,
    double? warmth,
    double? grain,
    DotFrameType? frame,
    DotOverlayStyle? dotStyle,
    double? dotOpacity,
    double? dotSize,
    double? dotScale,
    Offset? dotOffset,
    Rect? cropRect,
    int? quarterTurns,
  }) {
    return PhotoEditState(
      imageBytes: imageBytes ?? this.imageBytes,
      fileName: fileName ?? this.fileName,
      sourceWidth: sourceWidth ?? this.sourceWidth,
      sourceHeight: sourceHeight ?? this.sourceHeight,
      focalLengthLabel: focalLengthLabel ?? this.focalLengthLabel,
      apertureLabel: apertureLabel ?? this.apertureLabel,
      brightness: brightness ?? this.brightness,
      contrast: contrast ?? this.contrast,
      saturation: saturation ?? this.saturation,
      warmth: warmth ?? this.warmth,
      grain: grain ?? this.grain,
      frame: frame ?? this.frame,
      dotStyle: dotStyle ?? this.dotStyle,
      dotOpacity: dotOpacity ?? this.dotOpacity,
      dotSize: dotSize ?? this.dotSize,
      dotScale: dotScale ?? this.dotScale,
      dotOffset: dotOffset ?? this.dotOffset,
      cropRect: cropRect ?? this.cropRect,
      quarterTurns: quarterTurns ?? this.quarterTurns,
    );
  }
}
