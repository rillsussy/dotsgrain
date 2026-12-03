import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../domain/models/dot_frame.dart';
import '../../../domain/models/dot_frame_catalog.dart';

/// Resolved pixel-space circle geometry used by both live canvas and offscreen export.
typedef ResolvedDotCircle = ({Offset center, double radius});

/// Builds a 4x5 color matrix combining brightness, contrast, saturation, and warmth (sepia).
abstract final class ColorFilterMatrix {
  static List<double> build({
    required double brightness, // 70..130, 100 = neutral
    required double contrast, // 70..150, 100 = neutral
    required double saturation, // 0..160, 100 = neutral
    required double warmth, // 0..60, 0 = neutral
  }) {
    var m = _identity();
    m = _multiply(_brightnessMatrix(brightness / 100.0), m);
    m = _multiply(_contrastMatrix(contrast / 100.0), m);
    m = _multiply(_saturationMatrix(saturation / 100.0), m);
    if (warmth > 0) {
      m = _multiply(_sepiaMatrix(warmth / 100.0), m);
    }
    return m;
  }

  static List<double> _identity() => <double>[
        1, 0, 0, 0, 0,
        0, 1, 0, 0, 0,
        0, 0, 1, 0, 0,
        0, 0, 0, 1, 0,
      ];

  static List<double> _brightnessMatrix(double factor) => <double>[
        factor, 0, 0, 0, 0,
        0, factor, 0, 0, 0,
        0, 0, factor, 0, 0,
        0, 0, 0, 1, 0,
      ];

  static List<double> _contrastMatrix(double factor) {
    final t = (1.0 - factor) * 128.0;
    return <double>[
      factor, 0, 0, 0, t,
      0, factor, 0, 0, t,
      0, 0, factor, 0, t,
      0, 0, 0, 1, 0,
    ];
  }

  static List<double> _saturationMatrix(double s) {
    const lr = 0.2126;
    const lg = 0.7152;
    const lb = 0.0722;
    final sr = (1.0 - s) * lr;
    final sg = (1.0 - s) * lg;
    final sb = (1.0 - s) * lb;
    return <double>[
      sr + s, sg, sb, 0, 0,
      sr, sg + s, sb, 0, 0,
      sr, sg, sb + s, 0, 0,
      0, 0, 0, 1, 0,
    ];
  }

  static List<double> _sepiaMatrix(double amount) {
    final inv = 1.0 - amount;
    return <double>[
      inv + amount * 0.393, amount * 0.769, amount * 0.189, 0, 0,
      amount * 0.349, inv + amount * 0.686, amount * 0.168, 0, 0,
      amount * 0.272, amount * 0.534, inv + amount * 0.131, 0, 0,
      0, 0, 0, 1, 0,
    ];
  }

  static List<double> _multiply(List<double> a, List<double> b) {
    final out = List<double>.filled(20, 0);
    for (var row = 0; row < 4; row++) {
      for (var col = 0; col < 5; col++) {
        if (col < 4) {
          out[row * 5 + col] =
              a[row * 5 + 0] * b[0 * 5 + col] +
              a[row * 5 + 1] * b[1 * 5 + col] +
              a[row * 5 + 2] * b[2 * 5 + col] +
              a[row * 5 + 3] * b[3 * 5 + col];
        } else {
          out[row * 5 + 4] =
              a[row * 5 + 0] * b[0 * 5 + 4] +
              a[row * 5 + 1] * b[1 * 5 + 4] +
              a[row * 5 + 2] * b[2 * 5 + 4] +
              a[row * 5 + 3] * b[3 * 5 + 4] +
              a[row * 5 + 4];
        }
      }
    }
    return out;
  }
}
