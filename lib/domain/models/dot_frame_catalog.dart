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
}
