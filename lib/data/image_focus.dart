import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart';

/// Where the heart of each painting is (Our Lady, Christ, the scene of the
/// mystery), so a cropped view keeps it on screen instead of cutting the
/// centre of the canvas.
///
/// `assets/data/image_focus.json` maps a file to
/// `[fx, fy, width, height, x0, y0, x1, y1]`: the main figure (fx, fy, as a
/// fraction of the image), the pixel size, and optionally the box of the
/// whole scene. When the scene fits in the view it is shown whole; when it
/// does not, the view keeps the main figure (Our Lady, Christ).
class ImageFocus {
  ImageFocus._();

  static final Map<String, List<double>> _points = {};

  static Future<void> load() async {
    try {
      final raw = await rootBundle.loadString('assets/data/image_focus.json');
      final data = json.decode(raw) as Map<String, dynamic>;
      _points
        ..clear()
        ..addAll(
          data.map(
            (k, v) => MapEntry(
              k,
              (v as List).map((e) => (e as num).toDouble()).toList(),
            ),
          ),
        );
    } catch (_) {
      // Without the map every painting is simply centred.
    }
  }

  /// Pixel size of the painting, when known.
  static Size? sizeOf(String file) {
    final p = _points[file];
    if (p == null || p.length < 4 || p[2] <= 0 || p[3] <= 0) return null;
    return Size(p[2], p[3]);
  }

  /// Visible for tests.
  static void debugSet(String file, List<double> point) =>
      _points[file] = point;

  /// The [BoxFit.cover] alignment that puts the focus point as close to
  /// ([targetX], [targetY]) of the [box] as the painting allows. Full-screen
  /// pages aim a little above the middle, because text covers the bottom.
  static Alignment alignmentFor(
    String file,
    Size box, {
    double targetX = 0.5,
    double targetY = 0.5,
  }) {
    final p = _points[file];
    if (p == null || p.length < 4 || box.isEmpty || !box.isFinite) {
      return Alignment.center;
    }
    final (fx, fy, w, h) = (p[0], p[1], p[2], p[3]);
    final scene = p.length >= 8 ? (p[4], p[5], p[6], p[7]) : null;
    final scale =
        (box.width / w) > (box.height / h) ? box.width / w : box.height / h;
    double axis(
      double focus,
      double imageSide,
      double boxSide,
      double target,
      double? from,
      double? to,
    ) {
      final scaled = imageSide * scale;
      final slack = scaled - boxSide;
      if (slack <= 0.5) return 0;
      var point = focus;
      // The whole scene fits: centre it instead of the main figure.
      if (from != null && to != null && (to - from) * scaled <= boxSide) {
        point = (from + to) / 2;
        target = 0.5 + (target - 0.5) * 0.5;
      }
      final offset = (point * scaled - boxSide * target).clamp(0.0, slack);
      return 2 * offset / slack - 1;
    }

    final x = axis(fx, w, box.width, targetX, scene?.$1, scene?.$3);
    final y = axis(fy, h, box.height, targetY, scene?.$2, scene?.$4);
    if (!x.isFinite || !y.isFinite) return Alignment.center;
    return Alignment(x, y);
  }
}
