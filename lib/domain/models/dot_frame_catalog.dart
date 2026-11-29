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

  /// Dot cluster (47 circles)
  static const List<DotCircle> dotCluster = <DotCircle>[
    DotCircle(0.3277, 0.1236, 0.0431),
    DotCircle(0.5938, 0.1282, 0.0467),
    DotCircle(0.8176, 0.1312, 0.0442),
    DotCircle(0.2482, 0.2639, 0.0400),
    DotCircle(0.3657, 0.2208, 0.0425),
    DotCircle(0.4316, 0.2631, 0.0412),
    DotCircle(0.4838, 0.2342, 0.0412),
    DotCircle(0.5247, 0.2162, 0.0471),
    DotCircle(0.5464, 0.2824, 0.0440),
    DotCircle(0.6969, 0.2674, 0.0390),
    DotCircle(0.7629, 0.2193, 0.0459),
    DotCircle(0.1922, 0.3283, 0.0412),
    DotCircle(0.3319, 0.3076, 0.0400),
    DotCircle(0.3485, 0.3646, 0.0419),
    DotCircle(0.4118, 0.3301, 0.0428),
    DotCircle(0.4594, 0.3516, 0.0388),
    DotCircle(0.4929, 0.3150, 0.0397),
    DotCircle(0.6108, 0.3439, 0.0436),
    DotCircle(0.6512, 0.3329, 0.0385),
    DotCircle(0.1560, 0.3849, 0.0490),
    DotCircle(0.2870, 0.4004, 0.0418),
    DotCircle(0.3830, 0.4092, 0.0390),
    DotCircle(0.4359, 0.4383, 0.0406),
    DotCircle(0.5017, 0.4508, 0.0394),
    DotCircle(0.5361, 0.4533, 0.0422),
    DotCircle(0.5391, 0.3760, 0.0393),
    DotCircle(0.6005, 0.4510, 0.0483),
    DotCircle(0.7106, 0.4311, 0.0460),
    DotCircle(0.7573, 0.3824, 0.0391),
    DotCircle(0.9042, 0.4213, 0.0423),
    DotCircle(0.2707, 0.4852, 0.0389),
    DotCircle(0.3026, 0.4759, 0.0389),
    DotCircle(0.3259, 0.5195, 0.0415),
    DotCircle(0.3918, 0.4829, 0.0385),
    DotCircle(0.4731, 0.4800, 0.0383),
    DotCircle(0.5010, 0.5274, 0.0436),
    DotCircle(0.5440, 0.5412, 0.0480),
    DotCircle(0.5991, 0.5269, 0.0472),
    DotCircle(0.6629, 0.5228, 0.0406),
    DotCircle(0.3771, 0.5628, 0.0443),
    DotCircle(0.6681, 0.6076, 0.0440),
    DotCircle(0.2894, 0.6560, 0.0496),
    DotCircle(0.5141, 0.6915, 0.0502),
    DotCircle(0.5604, 0.6297, 0.0476),
    DotCircle(0.5950, 0.6884, 0.0457),
    DotCircle(0.3193, 0.7142, 0.0490),
    DotCircle(0.8046, 0.7120, 0.0459),
  ];

  /// Moon & orbit (17 circles)
  static const List<DotCircle> moonAndOrbit = <DotCircle>[
    DotCircle(0.1660, 0.0782, 0.0598),
    DotCircle(0.2050, 0.1109, 0.0597),
    DotCircle(0.0475, 0.1436, 0.0598),
    DotCircle(0.3399, 0.1448, 0.0661),
    DotCircle(0.7388, 0.1531, 0.0661),
    DotCircle(0.9547, 0.1347, 0.0591),
    DotCircle(0.0663, 0.2845, 0.0612),
    DotCircle(0.2954, 0.2685, 0.0662),
    DotCircle(0.8083, 0.2192, 0.0584),
    DotCircle(0.8469, 0.2519, 0.0585),
    DotCircle(0.2117, 0.3109, 0.0637),
    DotCircle(0.7385, 0.3117, 0.0610),
    DotCircle(0.5000, 0.4561, 0.2509),
    DotCircle(0.1546, 0.7227, 0.0640),
    DotCircle(0.8583, 0.7583, 0.0588),
    DotCircle(0.8967, 0.7904, 0.0589),
    DotCircle(0.1476, 0.8562, 0.0642),
  ];

  /// Little cluster (13 circles)
  static const List<DotCircle> littleCluster = <DotCircle>[
    DotCircle(0.4080, 0.2341, 0.0512),
    DotCircle(0.6284, 0.2846, 0.0495),
    DotCircle(0.3784, 0.3304, 0.0457),
    DotCircle(0.4258, 0.3599, 0.0493),
    DotCircle(0.4754, 0.3232, 0.0442),
    DotCircle(0.5469, 0.3679, 0.0473),
    DotCircle(0.3755, 0.3971, 0.0472),
    DotCircle(0.4348, 0.4327, 0.0494),
    DotCircle(0.5037, 0.4516, 0.0470),
    DotCircle(0.5825, 0.4484, 0.0439),
    DotCircle(0.3742, 0.4819, 0.0457),
    DotCircle(0.4635, 0.4906, 0.0515),
    DotCircle(0.3576, 0.5995, 0.0492),
  ];

  /// Dot field (34 circles)
  static const List<DotCircle> dotField = <DotCircle>[
    DotCircle(0.6640, 0.0912, 0.0460),
    DotCircle(0.8299, 0.1195, 0.0450),
    DotCircle(0.8848, 0.1007, 0.0462),
    DotCircle(0.3406, 0.1675, 0.0457),
    DotCircle(0.4537, 0.1412, 0.0491),
    DotCircle(0.5644, 0.1610, 0.0480),
    DotCircle(0.7345, 0.1907, 0.0487),
    DotCircle(0.0871, 0.2426, 0.0489),
    DotCircle(0.3551, 0.2881, 0.0480),
    DotCircle(0.3901, 0.2146, 0.0462),
    DotCircle(0.8872, 0.2491, 0.0460),
    DotCircle(0.1281, 0.3713, 0.0468),
    DotCircle(0.1887, 0.3648, 0.0471),
    DotCircle(0.4113, 0.3465, 0.0441),
    DotCircle(0.5456, 0.3335, 0.0495),
    DotCircle(0.6944, 0.3238, 0.0450),
    DotCircle(0.7738, 0.3360, 0.0483),
    DotCircle(0.9088, 0.3617, 0.0485),
    DotCircle(0.3254, 0.4190, 0.0440),
    DotCircle(0.4783, 0.4087, 0.0490),
    DotCircle(0.5647, 0.4402, 0.0471),
    DotCircle(0.4732, 0.5197, 0.0449),
    DotCircle(0.8168, 0.4639, 0.0484),
    DotCircle(0.1415, 0.5838, 0.0465),
    DotCircle(0.2348, 0.5724, 0.0489),
    DotCircle(0.3967, 0.6249, 0.0456),
    DotCircle(0.6422, 0.5983, 0.0473),
    DotCircle(0.7396, 0.5571, 0.0489),
    DotCircle(0.8689, 0.5581, 0.0475),
    DotCircle(0.1129, 0.6985, 0.0493),
    DotCircle(0.3132, 0.6675, 0.0449),
    DotCircle(0.4669, 0.6541, 0.0455),
    DotCircle(0.5437, 0.6887, 0.0472),
    DotCircle(0.9240, 0.7143, 0.0455),
  ];
}
