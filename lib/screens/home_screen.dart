import 'package:flutter/material.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';

import '../app/theme.dart';
import '../l10n/strings.dart';
import '../data/content_repository.dart';
import '../data/lumen_settings.dart';
import '../data/models.dart';
import '../widgets/cards.dart';
import '../widgets/lumen_icons.dart';
import '../widgets/lumen_button.dart';
import '../widgets/sacred_image.dart';
import 'rosary_screen.dart';
import 'guide_screen.dart';
import 'saints_screen.dart';
import 'via_sacra_screen.dart';

/// "Início", in Biblia Traditio's layout: greeting, today's mysteries as the
/// hero, quick shortcuts and where to continue.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.repository,
    required this.onOpenTab,
    this.scrollController,
  });

  final ContentRepository repository;
  final ValueChanged<int> onOpenTab;
  final ScrollController? scrollController;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final Future<
    (List<MysterySet>, List<ViaSacraCollection>, List<SaintWork>)
  >
  _data = _load();

  Future<(List<MysterySet>, List<ViaSacraCollection>, List<SaintWork>)>
  _load() async => (
    await widget.repository.mysterySets(),
    await widget.repository.viaSacraCollections(),
    await widget.repository.saintWorks(),
  );

  static String _greeting(S s) {
    final h = DateTime.now().hour;
    if (h < 12) return s.greetingMorning;
    if (h < 18) return s.greetingAfternoon;
    return s.greetingEvening;
  }

  @override
  Widget build(BuildContext context) {
    final settings = LumenScope.of(context);
    final s = S.of(context);
    final bottom =
        MediaQuery.paddingOf(context).bottom + RosaryScreen.tabBarSpace;
    return FutureBuilder(
      future: _data,
      builder: (context, snapshot) {
        final data = snapshot.data;
        if (data == null) return const SizedBox.expand();
        final (sets, collections, saints) = data;
        final now = DateTime.now();
        final today = sets.firstWhere(
          (s) => s.id == mysterySetForWeekday(now.weekday),
        );
        final started =
            collections.where((c) => settings.lastStation(c.id) != null).toList();

        return SafeArea(
          bottom: false,
          child: ListView(
            controller: widget.scrollController,
            padding: EdgeInsets.fromLTRB(20, 16, 20, bottom + 12),
            children: [
              Text(
                _greeting(s),
                style: LumenType.caption.copyWith(fontSize: 15),
              ),
              const SizedBox(height: 4),
              Text(s.longDate(now), style: LumenType.title(32)),
              const SizedBox(height: 20),
              _TodayHero(
                set: today,
                onPray:
                    () => RosaryScreen.open(
                      context,
                      widget.repository,
                      setId: today.id,
                    ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: QuickCard(
                      icon: RosaryIcon(color: LumenColors.accent, size: 22),
                      label: s.tabMysteries,
                      onTap: () => widget.onOpenTab(1),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: QuickCard(
                      icon: CrossIcon(color: LumenColors.accent, size: 22),
                      label: s.tabViaSacra,
                      onTap: () => widget.onOpenTab(2),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: QuickCard(
                      icon: Icon(
                        FluentIcons.book_open_24_regular,
                        color: LumenColors.accent,
                        size: 22,
                      ),
                      label: s.guide,
                      onTap: () => GuideScreen.open(context, widget.repository),
                    ),
                  ),
                ],
              ),
              if (started.isNotEmpty) ...[
                SectionLabel(s.continueSection),
                for (final c in started) ...[
                  ListCard(
                    image: c.stations[settings.lastStation(c.id)!].image,
                    title: c.author,
                    subtitle: s.viaSacraAt(
                      romanNumeral(settings.lastStation(c.id)! + 1),
                    ),
                    // Straight back into the reader, at that station.
                    onTap:
                        () => CollectionScreen.openReader(
                          context,
                          c,
                          CollectionScreen.resumePage(
                            c,
                            settings.lastStation(c.id),
                          ),
                        ),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
              SectionLabel(s.withTheSaints),
              for (final w in saints) ...[
                ListCard(
                  image: 'joyful_1_annunciation_1.jpg',
                  title: '${w.title} · ${w.author}',
                  subtitle: s.saintsSubtitle,
                  onTap:
                      () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder:
                              (_) => SaintWorkScreen(
                                repository: widget.repository,
                                work: w,
                              ),
                        ),
                      ),
                ),
                const SizedBox(height: 10),
              ],
              SectionLabel(s.toContemplate),
              ListCard(
                image: collections.first.stations.first.image,
                title: s.viaSacraBy(collections.first.author),
                subtitle: s.fourteenStationsWithJesus,
                onTap:
                    () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder:
                            (_) =>
                                CollectionScreen(collection: collections.first),
                      ),
                    ),
              ),
              const SizedBox(height: 10),
              for (final set in sets.where((x) => x.id != today.id)) ...[
                ListCard(
                  image: set.mysteries.first.image,
                  title: set.title,
                  subtitle: s.daysForSet(set.id),
                  onTap:
                      () => RosaryScreen.open(
                        context,
                        widget.repository,
                        setId: set.id,
                      ),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// Today's mysteries: the painting under a terracotta gradient, as in
/// Biblia Traditio's Gospel hero.
class _TodayHero extends StatelessWidget {
  const _TodayHero({required this.set, required this.onPray});

  final MysterySet set;
  final VoidCallback onPray;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onPray,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          height: 340,
          child: Stack(
            fit: StackFit.expand,
            children: [
              SacredImage(
                file: set.mysteries.first.image,
                shade: ImageShade.none,
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0, 0.45, 1],
                    colors: [
                      Colors.transparent,
                      LumenColors.heroStart.withValues(alpha: 0.55),
                      LumenColors.heroEnd.withValues(alpha: 0.97),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      S.of(context).todaysMysteries,
                      style: LumenType.eyebrow(LumenColors.onHeroMuted),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      set.shortTitle,
                      style: LumenType.title(38, color: LumenColors.onImage),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      set.mysteries.map((m) => m.name).take(3).join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: LumenType.caption.copyWith(
                        color: LumenColors.onHeroMuted,
                      ),
                    ),
                    const SizedBox(height: 16),
                    LumenButton(
                      label: S.of(context).start,
                      icon: FluentIcons.play_24_filled,
                      onPressed: onPray,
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
