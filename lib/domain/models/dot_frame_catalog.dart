/// Geometry catalog for DotGrain frames extracted from reference assets.
///
/// Self-contained (`dart:core` only) immutable data definitions.
library;

/// A normalized circular dot inside an organic DotGrain frame.
///
/// [x] and [y] are normalized centers in `0.0..1.0` relative to the frame box.
/// [r] is normalized relative to `min(frameWidth, frameHeight)`.
class DotCircle {
  const DotCircle(this.x, this.y, this.r);

  final double x;
  final double y;
  final double r;
}

/// A binary dot-matrix pattern defined as [rows] x [cols] ASCII bitmap rows.
///
/// `#` indicates an active dot cell and `.` indicates an empty cell.
class DotMatrixPattern {
  const DotMatrixPattern(this.rows, this.cols, this.bitmap);

  final int rows;
  final int cols;
  final List<String> bitmap;

  /// Returns `true` if cell `(row, col)` contains a dot.
  bool hasDot(int row, int col) => bitmap[row][col] == '#';
}

/// Verified DotGrain reference frames (6 organic dot frames + 2 dot matrices).
abstract final class DotFrameCatalog {
  /// Five moons (5 circles)
  static const List<DotCircle> fiveMoons = <DotCircle>[
    DotCircle(0.2098, 0.1329, 0.0531),
    DotCircle(0.8501, 0.1376, 0.0523),
    DotCircle(0.3957, 0.2288, 0.0527),
    DotCircle(0.5515, 0.2979, 0.0586),
    DotCircle(0.1486, 0.5599, 0.0595),
  ];

  /// Scattered dots (25 circles)
  static const List<DotCircle> scatteredDots = <DotCircle>[
    DotCircle(0.0966, 0.0911, 0.0716),
    DotCircle(0.2718, 0.1194, 0.0708),
    DotCircle(0.8625, 0.1069, 0.0646),
    DotCircle(0.4148, 0.1352, 0.0639),
    DotCircle(0.5588, 0.1335, 0.0695),
    DotCircle(0.7218, 0.1975, 0.0736),
    DotCircle(0.1114, 0.2533, 0.0673),
    DotCircle(0.2726, 0.2814, 0.0727),
    DotCircle(0.9015, 0.2380, 0.0671),
    DotCircle(0.4531, 0.2971, 0.0702),
    DotCircle(0.6734, 0.3245, 0.0661),
    DotCircle(0.7865, 0.3128, 0.0697),
    DotCircle(0.0791, 0.4294, 0.0710),
    DotCircle(0.9064, 0.4956, 0.0732),
    DotCircle(0.1094, 0.6011, 0.0673),
    DotCircle(0.7145, 0.7701, 0.0678),
    DotCircle(0.9393, 0.7855, 0.0684),
    DotCircle(0.1960, 0.8556, 0.0702),
    DotCircle(0.3631, 0.8543, 0.0712),
    DotCircle(0.5340, 0.8090, 0.0693),
    DotCircle(0.6583, 0.7999, 0.0679),
    DotCircle(0.6956, 0.8699, 0.0681),
    DotCircle(0.8244, 0.8573, 0.0684),
    DotCircle(0.0821, 0.9038, 0.0661),
    DotCircle(0.4578, 0.8842, 0.0689),
  ];
}
