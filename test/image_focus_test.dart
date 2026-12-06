import 'package:contemplatio/data/image_focus.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // A landscape painting 2000×1000 shown in a phone-shaped box: only a slice
  // of its width is visible.
  const box = Size(400, 870);

  test('unknown painting stays centred', () {
    expect(ImageFocus.alignmentFor('nada.jpg', box), Alignment.center);
  });

  test('main figure near the right edge pulls the view right', () {
    ImageFocus.debugSet('a.jpg', [0.85, 0.5, 2000, 1000]);
    final a = ImageFocus.alignmentFor('a.jpg', box);
    expect(a.x, greaterThan(0.5));
    expect(a.x, lessThanOrEqualTo(1));
  });

  test('a scene that fits is centred, one that does not keeps the figure', () {
    // Visible width in this box ≈ 400 / (870/1000*2000) ≈ 23% of the image.
    ImageFocus.debugSet('fits.jpg', [0.8, 0.5, 2000, 1000, 0.6, 0.2, 0.8, 0.8]);
    ImageFocus.debugSet('wide.jpg', [0.8, 0.5, 2000, 1000, 0.1, 0.2, 0.8, 0.8]);
    final fits = ImageFocus.alignmentFor('fits.jpg', box);
    final wide = ImageFocus.alignmentFor('wide.jpg', box);
    // Centre of the scene (0.7) is left of the main figure (0.8).
    expect(fits.x, lessThan(wide.x));
    // When the scene is too wide, the view follows the main figure.
    ImageFocus.debugSet('f.jpg', [0.8, 0.5, 2000, 1000]);
    final figureOnly = ImageFocus.alignmentFor('f.jpg', box);
    expect(wide.x, closeTo(figureOnly.x, 1e-9));
  });

  test('unbounded or degenerate boxes fall back to centre', () {
    ImageFocus.debugSet('x.jpg', [0.9, 0.1, 2000, 1000]);
    expect(
      ImageFocus.alignmentFor('x.jpg', const Size(300, double.infinity)),
      Alignment.center,
    );
  });
}
