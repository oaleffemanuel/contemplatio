import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app/theme.dart';
import '../l10n/strings.dart';
import '../widgets/coach_overlay.dart';
import '../widgets/language_notice.dart';
import '../widgets/readable_width.dart';
import '../data/content_repository.dart';
import '../data/lumen_settings.dart';
import '../data/models.dart';
import '../widgets/cards.dart';
import '../widgets/glass.dart';
import '../widgets/lumen_button.dart';
import '../widgets/prayer_text.dart';
import '../widgets/sacred_image.dart';
import 'rosary_screen.dart' show RosaryScreen;

/// Via Sacra hub: St Josemaría first, then Pope Francis (2025), the
/// "A melodia do Calvário" anthology and the short Via Sacra.
class ViaSacraScreen extends StatefulWidget {
  const ViaSacraScreen({
    super.key,
    required this.repository,
    this.scrollController,
  });

  final ContentRepository repository;
  final ScrollController? scrollController;

  @override
  State<ViaSacraScreen> createState() => _ViaSacraScreenState();
}

class _ViaSacraScreenState extends State<ViaSacraScreen> {
  late final Future<(List<ViaSacraCollection>, List<ViaSacraAnthology>)> _data =
      () async {
        return (
          await widget.repository.viaSacraCollections(),
          await widget.repository.anthologies(),
        );
      }();

  @override
  Widget build(BuildContext context) {
    final bottom =
        MediaQuery.paddingOf(context).bottom + RosaryScreen.tabBarSpace;
    return FutureBuilder(
      future: _data,
      builder: (context, snapshot) {
        final data = snapshot.data;
        if (data == null) return const SizedBox.expand();
        final (collections, anthologies) = data;
        final standalone = collections.where((c) => c.group == null).toList();
        final featured = standalone.where((c) => c.kind != 'jaculatorias');
        final short = standalone.where((c) => c.kind == 'jaculatorias');

        return CustomScrollView(
          controller: widget.scrollController,
          slivers: [
            SliverToBoxAdapter(
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        S.of(context).tabViaSacra,
                        style: LumenType.title(34),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        S.of(context).viaSacraSubtitle,
                        style: LumenType.caption.copyWith(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              sliver: SliverList.list(
                children: [
                  for (final (i, c) in featured.indexed) ...[
                    _FeatureCard(
                      collection: c,
                      image: i == 0 ? 'viacrucis_02.jpg' : 'viacrucis_11.jpg',
                    ),
                    const SizedBox(height: 14),
                  ],
                ],
              ),
            ),
            for (final anthology in anthologies)
              SliverToBoxAdapter(
                child: _AnthologySection(
                  anthology: anthology,
                  collections:
                      collections
                          .where((c) => c.group == anthology.id)
                          .toList(),
                ),
              ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, bottom + 16),
              sliver: SliverList.list(
                children: [for (final c in short) _CompactCard(collection: c)],
              ),
            ),
          ],
        );
      },
    );
  }
}

void _openCollection(BuildContext context, ViaSacraCollection c) {
  HapticFeedback.selectionClick();
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => CollectionScreen(collection: c)),
  );
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({required this.collection, required this.image});

  final ViaSacraCollection collection;
  final String image;

  @override
  Widget build(BuildContext context) {
    final last = LumenScope.of(context).lastStation(collection.id);
    final done = LumenScope.of(context).viaCompleted(collection.id);
    return GestureDetector(
      onTap: () => _openCollection(context, collection),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: SizedBox(
          height: 230,
          child: Stack(
            fit: StackFit.expand,
            children: [
              SacredImage(file: image, shade: ImageShade.none),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.2, 1],
                    colors: [
                      Colors.transparent,
                      LumenColors.heroEnd.withValues(alpha: 0.96),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      collection.title.toUpperCase(),
                      style: LumenType.eyebrow(LumenColors.onHeroMuted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      collection.author,
                      style: LumenType.title(30, color: LumenColors.onImage),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      done
                          ? '✓ ${S.of(context).viaDone}'
                          : last != null
                          ? S.of(context).continueAt(romanNumeral(last + 1))
                          : S.of(context).fourteenStations,
                      style: LumenType.caption.copyWith(
                        color: LumenColors.onHeroMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnthologySection extends StatelessWidget {
  const _AnthologySection({required this.anthology, required this.collections});

  final ViaSacraAnthology anthology;
  final List<ViaSacraCollection> collections;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(S.of(context).anthology, style: LumenType.section),
                const SizedBox(height: 8),
                Text(anthology.title, style: LumenType.title(28)),
                const SizedBox(height: 2),
                Wrap(
                  spacing: 8,
                  runSpacing: 2,
                  children: [
                    Text(
                      S.of(context).organizedBy(anthology.organizer),
                      style: LumenType.caption,
                    ),
                    if (anthology.instagram != null) ...[
                      GestureDetector(
                        onTap:
                            () => launchUrl(
                              Uri.parse(anthology.instagram!),
                              mode: LaunchMode.externalApplication,
                            ),
                        child: Text(
                          '@pe_albertoshintani',
                          style: LumenType.caption.copyWith(
                            color: LumenColors.accent,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 250,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: collections.length + 1,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, i) {
                if (i == collections.length) {
                  return _ReadingsCard(anthology: anthology);
                }
                final c = collections[i];
                return _PortraitCard(
                  title: c.author,
                  subtitle: S.of(context).tabViaSacra,
                  image:
                      'viacrucis_${((i * 3) % 14 + 1).toString().padLeft(2, '0')}.jpg',
                  onTap: () => _openCollection(context, c),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PortraitCard extends StatelessWidget {
  const _PortraitCard({
    required this.title,
    required this.subtitle,
    required this.image,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String image;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          width: 168,
          child: Stack(
            fit: StackFit.expand,
            children: [
              SacredImage(file: image, thumbnail: true, shade: ImageShade.full),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      subtitle.toUpperCase(),
                      style: LumenType.eyebrow(
                        LumenColors.onHeroMuted,
                      ).copyWith(fontSize: 10),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      title,
                      style: LumenType.title(22, color: LumenColors.onImage),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReadingsCard extends StatelessWidget {
  const _ReadingsCard({required this.anthology});

  final ViaSacraAnthology anthology;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap:
          () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => AnthologyReadingsScreen(anthology: anthology),
            ),
          ),
      child: Container(
        width: 168,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: LumenColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: LumenColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(FluentIcons.book_open_24_regular, color: LumenColors.accent),
            const Spacer(),
            Text(S.of(context).prefaceAndReadings, style: LumenType.title(22)),
            const SizedBox(height: 6),
            Text(
              S.of(context).textsToPrepare(anthology.readings.length + 1),
              style: LumenType.caption,
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactCard extends StatelessWidget {
  const _CompactCard({required this.collection});

  final ViaSacraCollection collection;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: ListCard(
        image: 'viacrucis_12.jpg',
        title: collection.title,
        subtitle: collection.author,
        onTap: () => _openCollection(context, collection),
      ),
    );
  }
}

/// A collection: cover, opening prayer and the grid of 14 stations.
class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key, required this.collection});

  final ViaSacraCollection collection;

  void _open(BuildContext context, int page) =>
      openReader(context, collection, page);

  /// Opens the reader at [page] with a fade: a slide route would let the
  /// iOS edge swipe close the reader instead of going back one station.
  static Future<void> openReader(
    BuildContext context,
    ViaSacraCollection collection,
    int page,
  ) {
    return Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 320),
        pageBuilder:
            (_, _, _) =>
                StationReader(collection: collection, initialPage: page),
        transitionsBuilder:
            (_, a, _, child) => FadeTransition(opacity: a, child: child),
      ),
    );
  }

  /// Page of the reader where [collection] continues (the opening prayer,
  /// when there is one, is page 0).
  static int resumePage(ViaSacraCollection collection, int? last) =>
      last == null ? 0 : last + (collection.intro.isNotEmpty ? 1 : 0);

  @override
  Widget build(BuildContext context) {
    final settings = LumenScope.of(context);
    final last = settings.lastStation(collection.id);
    final done = settings.viaCompleted(collection.id);
    final hasIntro = collection.intro.isNotEmpty;
    final offset = hasIntro ? 1 : 0;
    final height = MediaQuery.sizeOf(context).height;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(),
      body: ReadableWidth(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: SizedBox(
                height: height * 0.5,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    SacredImage(
                      file: collection.stations.first.image,
                      drift: true,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 0, 22, 20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            collection.title.toUpperCase(),
                            style: LumenType.eyebrow(LumenColors.onHeroMuted),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            collection.author,
                            style: LumenType.title(
                              40,
                              color: LumenColors.onImage,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                child: LanguageNotice(contentLanguage: collection.language),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: LumenButton(
                        expand: true,
                        icon: FluentIcons.play_24_filled,
                        onPressed:
                            () => _open(context, resumePage(collection, last)),
                        label:
                            done && last == null
                                ? S.of(context).prayAgain
                                : last != null
                                ? S
                                    .of(context)
                                    .continueDot(romanNumeral(last + 1))
                                : (hasIntro
                                    ? S.of(context).startWithOpeningPrayer
                                    : S.of(context).start),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (collection.source != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 4, 22, 4),
                  child: Text(collection.source!, style: LumenType.caption),
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
              sliver: SliverGrid.count(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.78,
                children: [
                  for (final (i, s) in collection.stations.indexed)
                    GestureDetector(
                      onTap: () => _open(context, i + offset),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            SacredImage(file: s.image, thumbnail: true),
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    romanNumeral(s.number),
                                    style: LumenType.title(
                                      26,
                                      color: LumenColors.gold,
                                    ),
                                  ),
                                  Text(
                                    s.title,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: LumenType.ui,
                                      fontSize: 12.5,
                                      height: 1.3,
                                      fontWeight: FontWeight.w500,
                                      color: LumenColors.onImage,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (i == last)
                              Positioned(
                                top: 10,
                                right: 10,
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: LumenColors.gold,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Station by station: the painting fills the screen to be contemplated;
/// the text lives in a sheet that can be lowered (only the image) or raised.
class StationReader extends StatefulWidget {
  const StationReader({
    super.key,
    required this.collection,
    required this.initialPage,
  });

  final ViaSacraCollection collection;
  final int initialPage;

  @override
  State<StationReader> createState() => _StationReaderState();
}

class _StationReaderState extends State<StationReader> {
  late final PageController _pages = PageController(
    initialPage: widget.initialPage,
  );
  late int _page = widget.initialPage;

  List<_ReaderPage> _all(S s) {
    final c = widget.collection;
    return [
      if (c.intro.isNotEmpty)
        _ReaderPage(
          eyebrow: s.openingPrayer,
          title: c.author,
          image: c.stations.first.image,
          paragraphs: c.intro,
        ),
      for (final st in c.stations)
        _ReaderPage(
          eyebrow: s.stationEyebrow(romanNumeral(st.number)),
          title: st.title,
          image: st.image,
          paragraphs: st.paragraphs,
          stationIndex: st.number - 1,
        ),
      if (c.closing.isNotEmpty)
        _ReaderPage(
          eyebrow: s.closingPrayer,
          title: c.author,
          image: c.stations.last.image,
          paragraphs: c.closing,
        ),
    ];
  }

  @override
  void initState() {
    super.initState();
    // The page it opens on counts as read too (onPageChanged only fires on
    // a swipe).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _record(widget.initialPage, _all(S.of(context)));
    });
  }

  /// Keeps where the person is; reaching the end marks it done, not
  /// "to continue".
  void _record(int i, List<_ReaderPage> pages) {
    final settings = LumenScope.of(context);
    final id = widget.collection.id;
    final station = pages[i].stationIndex;
    if (i == pages.length - 1) {
      settings.setLastStation(id, null);
      settings.setViaCompleted(id, true);
    } else if (station != null) {
      settings.setLastStation(id, station);
      settings.setViaCompleted(id, false);
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  /// First-use tutorial step; null when not showing.
  int? _coach;
  bool _coachChecked = false;

  List<CoachStep> _coachList(S s) => [
    CoachStep(
      text: s.tutorialStationSwipe,
      gesture: CoachGesture.swipeLeft,
      at: const Alignment(0, -0.35),
      cardAt: const Alignment(0, 0.1),
    ),
    CoachStep(
      text: s.tutorialStationTap,
      at: const Alignment(0, -0.45),
      cardAt: const Alignment(0, 0.25),
    ),
    CoachStep(
      text: s.tutorialStationPull,
      gesture: CoachGesture.swipeUp,
      at: const Alignment(0, 0.35),
      cardAt: const Alignment(0, -0.35),
    ),
    CoachStep(
      text: s.tutorialDone,
      gesture: CoachGesture.none,
      cardAt: const Alignment(0, -0.2),
    ),
  ];

  void _coachDid(int from) {
    if (_coach == from) setState(() => _coach = from + 1);
  }

  void _coachNext() {
    final next = (_coach ?? 0) + 1;
    if (next >= 4) return _coachEnd();
    setState(() => _coach = next);
  }

  void _coachEnd() {
    LumenScope.of(context).setTutorialSeen('via', true);
    setState(() => _coach = null);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final pages = _all(s);
    final settings = LumenScope.of(context);
    if (!_coachChecked) {
      _coachChecked = true;
      if (!settings.tutorialSeen('via')) _coach = 0;
    }
    // The versicle goes in the language of the texts.
    final versicle = S.forCode(widget.collection.language).versicle;
    return Scaffold(
      backgroundColor: LumenColors.ink,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pages,
            itemCount: pages.length,
            onPageChanged: (i) {
              HapticFeedback.selectionClick();
              _record(i, pages);
              setState(() => _page = i);
              _coachDid(0);
            },
            itemBuilder:
                (context, i) => _ReaderPageView(
                  page: pages[i],
                  versicle: versicle,
                  showNotice: i == 0,
                  language: widget.collection.language,
                  onToggled: () => _coachDid(1),
                  onExpanded: () => _coachDid(2),
                  scale: settings.textScale,
                  jaculatorias: widget.collection.kind == 'jaculatorias',
                  addVersicle:
                      !pages[i].paragraphs.first.startsWith('℣') &&
                      pages[i].stationIndex != null &&
                      widget.collection.kind != 'jaculatorias',
                ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
              child: Row(
                children: [
                  Glass(
                    radius: 20,
                    tint: 0.4,
                    child: IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 20,
                        color: LumenColors.onImage,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Row(
                      children: [
                        for (var i = 0; i < pages.length; i++)
                          Expanded(
                            child: Container(
                              height: 2.5,
                              margin: const EdgeInsets.symmetric(
                                horizontal: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    i <= _page
                                        ? LumenColors.gold
                                        : LumenColors.onImage.withValues(
                                          alpha: 0.22,
                                        ),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (_page == pages.length - 1)
                    Glass(
                      radius: 20,
                      tint: 0.4,
                      child: TextButton.icon(
                        key: const ValueKey('via-finish'),
                        onPressed: () {
                          settings.setLastStation(widget.collection.id, null);
                          settings.setViaCompleted(widget.collection.id, true);
                          Navigator.of(context).pop();
                        },
                        icon: Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: LumenColors.gold,
                        ),
                        label: Text(
                          s.finish,
                          style: LumenType.imageCaption.copyWith(
                            color: LumenColors.onImage,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (_coach != null)
            Positioned.fill(
              child: CoachOverlay(
                steps: _coachList(s),
                index: _coach!,
                onNext: _coachNext,
                onSkip: _coachEnd,
              ),
            ),
        ],
      ),
    );
  }
}

final class _ReaderPage {
  const _ReaderPage({
    required this.eyebrow,
    required this.title,
    required this.image,
    required this.paragraphs,
    this.stationIndex,
  });

  final String eyebrow;
  final String title;
  final String image;
  final List<String> paragraphs;
  final int? stationIndex;
}

class _ReaderPageView extends StatefulWidget {
  const _ReaderPageView({
    required this.page,
    required this.scale,
    required this.jaculatorias,
    required this.addVersicle,
    required this.versicle,
    required this.language,
    required this.showNotice,
    required this.onToggled,
    required this.onExpanded,
  });

  final String versicle;

  /// Language of the texts, for the "only in Portuguese" line.
  final String language;
  final bool showNotice;
  final VoidCallback onToggled;
  final VoidCallback onExpanded;
  final _ReaderPage page;
  final double scale;
  final bool jaculatorias;
  final bool addVersicle;

  @override
  State<_ReaderPageView> createState() => _ReaderPageViewState();
}

class _ReaderPageViewState extends State<_ReaderPageView> {
  final DraggableScrollableController _sheet = DraggableScrollableController();
  static const _min = 0.16, _initial = 0.42, _max = 0.94;

  @override
  void initState() {
    super.initState();
    // Pulling the text up is the last gesture the tutorial teaches.
    _sheet.addListener(() {
      if (_sheet.isAttached && _sheet.size > 0.7) widget.onExpanded();
    });
  }

  @override
  void dispose() {
    _sheet.dispose();
    super.dispose();
  }

  /// Tapping the painting lowers the sheet to contemplate, or raises it back.
  void _toggle() {
    if (!_sheet.isAttached) return;
    final target = _sheet.size > _min + 0.05 ? _min : _initial;
    widget.onToggled();
    _sheet.animateTo(
      target,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final side = width > 728 ? (width - 680) / 2 : 24.0;
    final paragraphs = [
      if (widget.addVersicle) widget.versicle,
      ...widget.page.paragraphs,
    ];
    // The station text first; the numbered points of meditation apart,
    // under their own heading.
    final firstPoint = paragraphs.indexWhere(PrayerText.isPoint);
    if (firstPoint > 0) {
      paragraphs.insert(firstPoint, '# ${S.of(context).meditationPoints}');
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        // The painting fills only the part above the sheet (plus the rounded
        // corner), so Christ is never hidden under the text; it grows as the
        // sheet is lowered and is framed again on its focus point.
        LayoutBuilder(
          builder:
              (context, box) => ListenableBuilder(
                listenable: _sheet,
                builder: (context, child) {
                  final extent = _sheet.isAttached ? _sheet.size : _initial;
                  final height = (box.maxHeight * (1 - extent) + 28).clamp(
                    0.0,
                    box.maxHeight,
                  );
                  return Align(
                    alignment: Alignment.topCenter,
                    child: SizedBox(height: height, child: child),
                  );
                },
                child: GestureDetector(
                  onTap: _toggle,
                  child: SacredImage(
                    file: widget.page.image,
                    drift: true,
                    shade: ImageShade.none,
                  ),
                ),
              ),
        ),
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  LumenColors.imageInk.withValues(alpha: 0.6),
                  Colors.transparent,
                  Colors.transparent,
                ],
                stops: const [0, 0.18, 1],
              ),
            ),
          ),
        ),
        DraggableScrollableSheet(
          controller: _sheet,
          minChildSize: _min,
          initialChildSize: _initial,
          maxChildSize: _max,
          snap: true,
          snapSizes: const [_initial],
          builder:
              (context, scroll) => Container(
                decoration: BoxDecoration(
                  color: LumenColors.ink.withValues(alpha: 0.94),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                  border: Border(top: BorderSide(color: LumenColors.line)),
                ),
                child: ListView(
                  controller: scroll,
                  // On iPad the lines keep a readable length.
                  padding: EdgeInsets.fromLTRB(
                    side,
                    12,
                    side,
                    MediaQuery.paddingOf(context).bottom + 32,
                  ),
                  children: [
                    Center(
                      child: Container(
                        width: 38,
                        height: 4,
                        decoration: BoxDecoration(
                          color: LumenColors.ivory.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      widget.page.eyebrow,
                      style: LumenType.eyebrow(
                        LumenColors.accentFor('passion'),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.page.title,
                      style: LumenType.title(30 * widget.scale),
                    ),
                    const SizedBox(height: 20),
                    if (widget.showNotice)
                      LanguageNotice(contentLanguage: widget.language),
                    PrayerText(
                      paragraphs: paragraphs,
                      scale: widget.scale,
                      jaculatorias: widget.jaculatorias,
                    ),
                  ],
                ),
              ),
        ),
      ],
    );
  }
}

/// Preface and introductory readings of an anthology.
class AnthologyReadingsScreen extends StatelessWidget {
  const AnthologyReadingsScreen({super.key, required this.anthology});

  final ViaSacraAnthology anthology;

  @override
  Widget build(BuildContext context) {
    final articles = [anthology.preface, ...anthology.readings];
    return Scaffold(
      appBar: AppBar(title: Text(anthology.title)),
      body: ReadableWidth(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
          itemCount: articles.length,
          separatorBuilder: (_, _) => const Divider(height: 28),
          itemBuilder: (context, i) {
            final a = articles[i];
            return InkWell(
              onTap:
                  () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ArticleScreen(article: a),
                    ),
                  ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      i == 0 ? S.of(context).preface : S.of(context).reading(i),
                      style: LumenType.eyebrow(LumenColors.gold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      a.title.replaceFirst('Prefácio: ', ''),
                      style: LumenType.title(24),
                    ),
                    if (a.author.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(a.author, style: LumenType.caption),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class ArticleScreen extends StatelessWidget {
  const ArticleScreen({super.key, required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) {
    final scale = LumenScope.of(context).textScale;
    return Scaffold(
      appBar: AppBar(),
      body: ReadableWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 48),
          children: [
            Text(
              article.title.replaceFirst('Prefácio: ', ''),
              style: LumenType.title(32),
            ),
            if (article.author.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(article.author, style: LumenType.caption),
            ],
            const SizedBox(height: 24),
            PrayerText(paragraphs: article.paragraphs, scale: scale),
          ],
        ),
      ),
    );
  }
}
