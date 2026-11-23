import 'dart:ui' show Offset;

/// Centre line of the home map route, sampled from the 52 dashes of
/// `assets/icons/home_map_path.svg` (frame 660:1632).
///
/// The exported SVG is the dashed line itself, not a stroke: a dash phase
/// cannot be animated on it. These are the dash midpoints in route order
/// (bottom-left to top-right), so the map can draw the same curve with any dash
/// phase and move a highlight along it. Regenerate with
/// `node design/figma/tools/extract_route.mjs`.
const homeRoute = <Offset>[
  Offset(-127.1, 443.9),
  Offset(-114, 439.6),
  Offset(-99.4, 434.2),
  Offset(-84.9, 428.2),
  Offset(-70.7, 421.6),
  Offset(-56.9, 414.3),
  Offset(-43.6, 406.1),
  Offset(-31, 396.9),
  Offset(-19.2, 386.7),
  Offset(-8.4, 375.4),
  Offset(1.1, 363),
  Offset(9.2, 349.6),
  Offset(15.9, 335.5),
  Offset(21.4, 320.9),
  Offset(26.2, 306),
  Offset(30.8, 291.1),
  Offset(35.8, 276.3),
  Offset(42, 261.9),
  Offset(50, 248.5),
  Offset(60, 236.6),
  Offset(70.4, 227.7),
  Offset(86.1, 217.7),
  Offset(101.2, 210.9),
  Offset(117, 206.3),
  Offset(133.4, 204),
  Offset(150, 203.9),
  Offset(166.5, 205.4),
  Offset(182.8, 208),
  Offset(199.1, 211.2),
  Offset(215.4, 214.2),
  Offset(231.8, 216.1),
  Offset(248.3, 215.5),
  Offset(262.1, 211.4),
  Offset(277.6, 202.5),
  Offset(290, 192.8),
  Offset(301.2, 181.8),
  Offset(311.2, 169.7),
  Offset(320.2, 156.8),
  Offset(328.3, 143.3),
  Offset(335.8, 129.5),
  Offset(343, 115.4),
  Offset(350, 101.3),
  Offset(357.1, 87.3),
  Offset(364.7, 73.5),
  Offset(372.9, 60.1),
  Offset(382.1, 47.3),
  Offset(392.5, 35.5),
  Offset(404.2, 25),
  Offset(417.3, 16.3),
  Offset(431.4, 9.6),
  Offset(446.5, 4.9),
  Offset(460, 2.3),
];
