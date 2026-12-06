import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../l10n/strings.dart';

/// What the animated hand shows.
enum CoachGesture { tap, swipeLeft, swipeUp, none }

/// One step of the interactive tutorial.
final class CoachStep {
  const CoachStep({
    required this.text,
    this.gesture = CoachGesture.tap,
    this.at = Alignment.center,
    this.target,
    this.cardAt = const Alignment(0, 0.62),
  });

  final String text;
  final CoachGesture gesture;

  /// Where the hand is, unless [target] gives a widget to point at.
  final Alignment at;
  final GlobalKey? target;

  /// Where the explanation card sits (away from what must be touched).
  final Alignment cardAt;
}

/// The first-use tutorial drawn over a real screen. Touches go through to the
/// screen (except on the card), so the person learns by doing: the screen
/// calls the next step when the gesture happens, or the person taps
/// "Entendi".
class CoachOverlay extends StatefulWidget {
  const CoachOverlay({
    super.key,
    required this.steps,
    required this.index,
    required this.onNext,
    required this.onSkip,
  });

  final List<CoachStep> steps;
  final int index;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  @override
  State<CoachOverlay> createState() => _CoachOverlayState();
}

class _CoachOverlayState extends State<CoachOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1700),
  )..repeat();

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  Offset _point(Size size, CoachStep step) {
    final box = step.target?.currentContext?.findRenderObject();
    final self = context.findRenderObject();
    if (box is RenderBox && box.hasSize && self is RenderBox) {
      return self.globalToLocal(
        box.localToGlobal(box.size.center(Offset.zero)),
      );
    }
    return step.at.alongSize(size);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final step = widget.steps[widget.index];
    final last = widget.index == widget.steps.length - 1;
    return LayoutBuilder(
      builder: (context, box) {
        final size = box.biggest;
        return Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(
              child: AnimatedBuilder(
                animation: _loop,
                builder:
                    (context, _) => CustomPaint(
                      painter: _CoachPainter(
                        point: _point(size, step),
                        gesture: step.gesture,
                        t: _loop.value,
                      ),
                    ),
              ),
            ),
            Align(
              alignment: step.cardAt,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: _Card(
                    key: ValueKey(widget.index),
                    text: step.text,
                    counter: s.tutorialStep(
                      widget.index + 1,
                      widget.steps.length,
                    ),
                    button: last ? s.start : s.gotIt,
                    skip: last ? null : s.skipTutorial,
                    onNext: widget.onNext,
                    onSkip: widget.onSkip,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    super.key,
    required this.text,
    required this.counter,
    required this.button,
    required this.skip,
    required this.onNext,
    required this.onSkip,
  });

  final String text, counter, button;
  final String? skip;
  final VoidCallback onNext, onSkip;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      builder:
          (context, v, child) => Opacity(
            opacity: v,
            child: Transform.translate(
              offset: Offset(0, 12 * (1 - v)),
              child: child,
            ),
          ),
      child: Material(
        color: const Color(0xF2161617),
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                counter.toUpperCase(),
                style: LumenType.eyebrow(LumenColors.gold),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  text,
                  style: const TextStyle(
                    color: LumenColors.onImage,
                    fontSize: 16.5,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  if (skip != null)
                    TextButton(
                      onPressed: onSkip,
                      style: TextButton.styleFrom(
                        foregroundColor: LumenColors.onImage.withValues(
                          alpha: 0.6,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                      ),
                      child: Text(skip!),
                    ),
                  const Spacer(),
                  TextButton(
                    onPressed: onNext,
                    style: TextButton.styleFrom(
                      foregroundColor: LumenColors.gold,
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15.5,
                      ),
                    ),
                    child: Text(button),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dims the screen, opens a light around the point and draws the hand.
class _CoachPainter extends CustomPainter {
  _CoachPainter({required this.point, required this.gesture, required this.t});

  final Offset point;
  final CoachGesture gesture;
  final double t;

  static final _hand = Icons.touch_app_rounded;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final hole = gesture == CoachGesture.tap ? 62.0 : 0.0;
    canvas.saveLayer(rect, Paint());
    canvas.drawRect(rect, Paint()..color = const Color(0x8C000000));
    if (hole > 0) {
      canvas.drawCircle(
        point,
        hole,
        Paint()
          ..blendMode = BlendMode.dstOut
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
      );
    }
    canvas.restore();

    if (gesture == CoachGesture.none) return;
    // The hand travels for swipes, presses for taps.
    var p = point;
    var opacity = 1.0;
    final move = Curves.easeInOut.transform((t / 0.75).clamp(0, 1));
    switch (gesture) {
      case CoachGesture.swipeLeft:
        p = point + Offset(70 - 140 * move, 0);
        opacity = t < 0.1 ? t / 0.1 : (t > 0.8 ? (1 - t) / 0.2 : 1);
      case CoachGesture.swipeUp:
        p = point + Offset(0, 60 - 140 * move);
        opacity = t < 0.1 ? t / 0.1 : (t > 0.8 ? (1 - t) / 0.2 : 1);
      case CoachGesture.tap:
        // Expanding ring at the press.
        final r = 18 + 34 * t;
        canvas.drawCircle(
          point,
          r,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5
            ..color = LumenColors.gold.withValues(alpha: (1 - t) * 0.9),
        );
      case CoachGesture.none:
        break;
    }
    final press =
        gesture == CoachGesture.tap
            ? 1 -
                0.12 *
                    Curves.easeOut.transform(
                      (1 - (t - 0.5).abs() * 2).clamp(0, 1),
                    )
            : 1.0;
    final tp = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(_hand.codePoint),
        style: TextStyle(
          inherit: false,
          fontSize: 54 * press,
          fontFamily: _hand.fontFamily,
          package: _hand.fontPackage,
          color: Colors.white.withValues(alpha: opacity.clamp(0, 1)),
          shadows: const [Shadow(blurRadius: 12, color: Color(0x99000000))],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    // The fingertip of the icon is near its top centre.
    tp.paint(canvas, p - Offset(tp.width * 0.45, tp.height * 0.12));
  }

  @override
  bool shouldRepaint(_CoachPainter old) =>
      old.t != t || old.point != point || old.gesture != gesture;
}
