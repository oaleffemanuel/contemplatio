import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../l10n/strings.dart';
import '../widgets/lumen_button.dart';
import '../widgets/sacred_image.dart';

/// First-launch introduction: what Lumen is and how to use it.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pages = PageController();
  int _page = 0;

  /// One painting per page; texts come from [S.onboarding].
  static const _images = [
    'joyful_1_annunciation_1.jpg',
    'luminous_4_transfiguration_1.jpg',
    'glorious_1_resurrection_1.jpg',
    'sorrowful_4_cross_opt1.jpg',
  ];

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _next() {
    if (_page == _images.length - 1) {
      widget.onDone();
      return;
    }
    _pages.nextPage(
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.15,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final last = _page == _images.length - 1;
    return Scaffold(
      backgroundColor: LumenColors.imageInk,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pages,
            itemCount: _images.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (context, i) {
              final (eyebrow, title, text) = S.of(context).onboarding[i];
              return Stack(
                fit: StackFit.expand,
                children: [
                  SacredImage(file: _images[i], drift: true),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      26,
                      0,
                      26,
                      MediaQuery.paddingOf(context).bottom + 120,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          eyebrow,
                          style: LumenType.eyebrow(LumenColors.onHeroMuted),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          title,
                          style: LumenType.title(
                            36,
                            color: LumenColors.onImage,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          text,
                          style: LumenType.body(
                            color: LumenColors.onImage,
                            1,
                          ).copyWith(fontSize: 18, color: LumenColors.onImage),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          Positioned(
            left: 26,
            right: 26,
            bottom: MediaQuery.paddingOf(context).bottom + 28,
            child: Row(
              children: [
                for (var i = 0; i < _images.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.only(right: 6),
                    width: i == _page ? 22 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color:
                          i == _page
                              ? LumenColors.accent
                              : LumenColors.onImage.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                const Spacer(),
                if (!last)
                  TextButton(
                    onPressed: widget.onDone,
                    child: Text(
                      S.of(context).skip,
                      style: TextStyle(color: LumenColors.muted),
                    ),
                  ),
                LumenButton(
                  label: last ? S.of(context).start : S.of(context).next,
                  onPressed: _next,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
