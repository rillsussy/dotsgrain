enum ExportFormat {
  png,
  jpg,
  tiff;

  String get label => switch (this) {
        ExportFormat.png => 'PNG',
        ExportFormat.jpg => 'JPG',
        ExportFormat.tiff => 'TIFF',
      };

  String get extension => switch (this) {
        ExportFormat.png => 'png',
        ExportFormat.jpg => 'jpg',
        ExportFormat.tiff => 'tiff',
      };

  String get mimeType => switch (this) {
        ExportFormat.png => 'image/png',
        ExportFormat.jpg => 'image/jpeg',
        ExportFormat.tiff => 'image/tiff',
      };

  double get sizeMultiplier => switch (this) {
        ExportFormat.png => 1.5,
        ExportFormat.jpg => 0.7,
        ExportFormat.tiff => 3.2,
      };
}

enum ExportScale {
  web1x,
  original,
  print2x;

  String get label => switch (this) {
        ExportScale.web1x => '1x Web',
        ExportScale.original => 'Original',
        ExportScale.print2x => '2x Print',
      };

  double get factor => switch (this) {
        ExportScale.web1x => 0.5,
        ExportScale.original => 1.0,
        ExportScale.print2x => 2.0,
      };
}

class ExportConfig {
  const ExportConfig({
    this.format = ExportFormat.png,
    this.scale = ExportScale.original,
    this.quality = 92,
    this.embedMetadata = true,
  });

  final ExportFormat format;
  final ExportScale scale;
  final int quality; // 60..100
  final bool embedMetadata;

  double estimatedMegabytes(int sourceWidth, int sourceHeight) {
    final basePixels = (sourceWidth * sourceHeight) / (3024 * 4032);
    final normalizedBase = basePixels.clamp(0.25, 4.0);
    final q = quality / 100.0;
    return 2.8 * normalizedBase * format.sizeMultiplier * scale.factor * q;
  }

  String resolutionReadout(
    int sourceWidth,
    int sourceHeight,
    String focalLength,
  ) {
    final w = (sourceWidth * scale.factor).round();
    final h = (sourceHeight * scale.factor).round();
    return '$w × $h PX · $focalLength';
  }

  ExportConfig copyWith({
    ExportFormat? format,
    ExportScale? scale,
    int? quality,
    bool? embedMetadata,
  }) {
    return ExportConfig(
      format: format ?? this.format,
      scale: scale ?? this.scale,
      quality: quality ?? this.quality,
      embedMetadata: embedMetadata ?? this.embedMetadata,
    );
  }
}
