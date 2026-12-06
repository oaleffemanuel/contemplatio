import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../data/image_focus.dart';

/// A painting shown full-bleed. With [drift] it slowly zooms (Ken Burns) to
/// invite contemplation. A gradient keeps overlaid text legible.
class SacredImage extends StatefulWidget {
  const SacredImage({
    super.key,
    required this.file,
    this.alignment = Alignment.center,
    this.drift = false,
    this.shade = ImageShade.bottom,
    this.thumbnail = false,
    this.frameWide = false,
  });

  final String file;
  final Alignment alignment;
  final bool drift;
  final ImageShade shade;

  /// Cards and grids decode a small version instead of the full painting.
  final bool thumbnail;

  /// Full-screen contemplation: a painting much wider than the screen is not
  /// cut down to a narrow strip. It is shown almost whole, centred in the
  /// space above the words, over a blurred copy of itself.
  final bool frameWide;

  @override
  State<SacredImage> createState() => _SacredImageState();
}

enum ImageShade { bottom, full, none }

class _SacredImageState extends State<SacredImage>
    with SingleTickerProviderStateMixin {
  AnimationController? _drift;

  @override
  void initState() {
    super.initState();
    if (widget.drift) {
      _drift = AnimationController(
        vsync: this,
        duration: const Duration(seconds: 28),
      )..repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _drift?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // An explicit alignment wins; otherwise frame the painting on its focus
    // point (Our Lady, Christ) for this box size.
    if (widget.alignment != Alignment.center) return _build(widget.alignment);
    return LayoutBuilder(
      builder:
          (context, box) =>
              _framed(box.biggest) ??
              _build(
                ImageFocus.alignmentFor(
                  widget.file,
                  box.biggest,
                  // Tall pages carry title, prayer and thumbnails at the bottom.
                  targetY:
                      widget.shade == ImageShade.bottom &&
                              box.biggest.height > box.biggest.width * 1.4
                          ? 0.36
                          : 0.5,
                ),
              ),
    );
  }

  /// Share of the painting's width kept on screen in the framed view.
  static const _visibleWidth = 0.74;

  Widget? _framed(Size box) {
    if (!widget.frameWide || box.isEmpty || !box.isFinite) return null;
    final size = ImageFocus.sizeOf(widget.file);
    if (size == null) return null;
    final paintingRatio = size.width / size.height;
    final boxRatio = box.width / box.height;
    // Tall paintings already fill the screen well.
    if (paintingRatio < boxRatio * 2.0) return null;
    final frameH = math.min(
      box.width / _visibleWidth / paintingRatio,
      box.height * 0.6,
    );
    // Centred in the upper part: title, prayer and thumbnails sit below.
    final top = (box.height * 0.39 - frameH / 2).clamp(
      0.0,
      box.height - frameH,
    );
    final frame = Size(box.width, frameH);
    final painting = Image.asset(
      'assets/images/${widget.file}',
      fit: BoxFit.cover,
      alignment: ImageFocus.alignmentFor(widget.file, frame),
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => const _Placeholder(),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
          child: Image.asset(
            'assets/images/${widget.file}',
            fit: BoxFit.cover,
            gaplessPlayback: true,
            cacheWidth: 240,
            errorBuilder: (_, _, _) => const _Placeholder(),
          ),
        ),
        ColoredBox(color: LumenColors.imageInk.withValues(alpha: 0.45)),
        Positioned(
          top: top,
          left: 0,
          right: 0,
          height: frameH,
          child: ClipRect(
            child:
                _drift == null
                    ? painting
                    : AnimatedBuilder(
                      animation: _drift!,
                      builder:
                          (_, child) => Transform.scale(
                            scale:
                                1.0 +
                                0.05 *
                                    Curves.easeInOut.transform(_drift!.value),
                            child: child,
                          ),
                      child: painting,
                    ),
          ),
        ),
        if (widget.shade != ImageShade.none) _shade(),
      ],
    );
  }

  Widget _build(Alignment alignment) {
    final image = Image.asset(
      'assets/images/${widget.file}',
      fit: BoxFit.cover,
      alignment: alignment,
      gaplessPlayback: true,
      cacheWidth:
          widget.thumbnail
              ? (420 * MediaQuery.devicePixelRatioOf(context) / 3).round()
              : null,
      errorBuilder: (_, _, _) => const _Placeholder(),
    );
    // The slow zoom must not spill past the box (it showed as a strip of
    // painting under the title of a Via Sacra).
    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_drift case final drift?)
            AnimatedBuilder(
              animation: drift,
              builder:
                  (_, child) => Transform.scale(
                    scale:
                        1.04 + 0.06 * Curves.easeInOut.transform(drift.value),
                    alignment: alignment,
                    child: child,
                  ),
              child: image,
            )
          else
            image,
          if (widget.shade != ImageShade.none) _shade(),
        ],
      ),
    );
  }

  Widget _shade() => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops:
            widget.shade == ImageShade.full
                ? const [0, 1]
                : const [0, 0.3, 0.5, 0.78, 1],
        colors:
            widget.shade == ImageShade.full
                ? [
                  LumenColors.imageInk.withValues(alpha: 0.35),
                  LumenColors.imageInk.withValues(alpha: 0.85),
                ]
                : [
                  LumenColors.imageInk.withValues(alpha: 0.75),
                  Colors.transparent,
                  Colors.transparent,
                  LumenColors.imageInk.withValues(alpha: 0.78),
                  LumenColors.imageInk.withValues(alpha: 0.97),
                ],
      ),
    ),
  );
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -0.35),
          radius: 1.15,
          colors: [Color(0xFF26304A), LumenColors.imageInk],
        ),
      ),
    );
  }
}
