import 'package:flutter/material.dart';

import 'package:url_launcher/url_launcher.dart';

import '../app/theme.dart';
import '../l10n/strings.dart';
import '../widgets/readable_width.dart';
import '../data/content_repository.dart';
import '../data/models.dart';
import 'guide_screen.dart';
import 'onboarding_screen.dart';
import 'rosary_screen.dart' show RosaryScreen;
import '../data/lumen_settings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.repository,
    this.scrollController,
  });

  final ContentRepository repository;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    final settings = LumenScope.of(context);
    final s = S.of(context);
    final bottom =
        MediaQuery.paddingOf(context).bottom + RosaryScreen.tabBarSpace;
    return SafeArea(
      bottom: false,
      child: ListView(
        controller: scrollController,
        padding: EdgeInsets.fromLTRB(20, 18, 20, bottom + 16),
        children: [
          Text(s.settings, style: LumenType.title(34)),
          const SizedBox(height: 24),
          _Group(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.textSize,
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      s.textSample,
                      style: LumenType.meditation(
                        settings.textScale * 0.85,
                        color: LumenColors.ivory,
                      ),
                    ),
                    Slider(
                      value: settings.textScale,
                      min: 0.85,
                      max: 1.35,
                      divisions: 10,
                      onChanged: (v) => settings.textScale = v,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _Group(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.theme,
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<String>(
                        showSelectedIcon: false,
                        style: SegmentedButton.styleFrom(
                          selectedBackgroundColor: LumenColors.accent,
                          selectedForegroundColor: Colors.white,
                          foregroundColor: LumenColors.ivory,
                          side: BorderSide(color: LumenColors.line),
                        ),
                        segments: [
                          ButtonSegment(
                            value: 'dark',
                            label: _SegmentLabel(s.themeDark),
                          ),
                          ButtonSegment(
                            value: 'light',
                            label: _SegmentLabel(s.themeLight),
                          ),
                          ButtonSegment(
                            value: 'system',
                            label: _SegmentLabel(s.themeAuto),
                          ),
                        ],
                        selected: {settings.themeMode},
                        onSelectionChanged: (v) => settings.themeMode = v.first,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _Group(
            children: [
              _Row(
                icon: Icons.translate_rounded,
                label: s.language,
                value:
                    settings.language == 'system'
                        ? '${s.languageAuto} · ${s.languageName}'
                        : s.languageName,
                onTap: () => _pickLanguage(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _Group(
            children: [
              _Row(
                icon: Icons.touch_app_outlined,
                label: s.showTutorial,
                onTap: () {
                  // Shown again the next time each screen opens.
                  settings
                    ..setTutorialSeen('rosary', false)
                    ..setTutorialSeen('via', false);
                  RosaryScreen.open(
                    context,
                    repository,
                    setId: mysterySetForWeekday(DateTime.now().weekday),
                  );
                },
              ),
              _Row(
                icon: Icons.waving_hand_outlined,
                label: s.showIntro,
                onTap:
                    () => _push(
                      context,
                      OnboardingScreen(
                        onDone: () => Navigator.of(context).pop(),
                      ),
                    ),
              ),
              _Row(
                icon: Icons.menu_book_outlined,
                label: s.contemplateMysteries,
                onTap: () => GuideScreen.open(context, repository),
              ),
              _Row(
                icon: Icons.favorite_border_rounded,
                label: s.creditsAndWorks,
                onTap:
                    () => _push(context, CreditsScreen(repository: repository)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // WhatsApp is only for reporting problems with the app.
          _Group(
            children: [
              _Row(
                icon: Icons.bug_report_outlined,
                label: s.talkOnWhatsApp,
                onTap: () => openWhatsApp(context, s.whatsAppGreeting),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Center(child: Text(s.footer, style: LumenType.caption)),
        ],
      ),
    );
  }

  static Future<void> _pickLanguage(BuildContext context) async {
    final settings = LumenScope.of(context);
    final s = S.of(context);
    final chosen = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: LumenColors.surface,
      showDragHandle: true,
      builder:
          (context) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (value, label) in [
                  ('system', s.languageAuto),
                  for (final l in S.all) (l.code, l.languageName),
                ])
                  ListTile(
                    title: Text(label),
                    trailing:
                        settings.language == value
                            ? Icon(
                              Icons.check_rounded,
                              color: LumenColors.accent,
                            )
                            : null,
                    onTap: () => Navigator.of(context).pop(value),
                  ),
                const SizedBox(height: 8),
              ],
            ),
          ),
    );
    if (chosen != null) settings.language = chosen;
  }

  static void _push(BuildContext context, Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
}

/// Developer's WhatsApp (+55 31 97596-5032), shared with Biblia Traditio.
const _whatsAppPhone = '5531975965032';

Future<void> openWhatsApp(BuildContext context, String message) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final error = S.of(context).whatsAppError;
  final uri = Uri.parse(
    'https://wa.me/$_whatsAppPhone?text=${Uri.encodeComponent(message)}',
  );
  var ok = false;
  try {
    ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {}
  if (!ok) {
    messenger?.showSnackBar(SnackBar(content: Text(error)));
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: LumenColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide.none,
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(indent: 56),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.label,
    required this.onTap,
    this.value,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// Current choice, shown in grey before the chevron.
  final String? value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
      leading: Icon(icon, color: LumenColors.accent, size: 22),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (value != null)
            Text(value!, style: LumenType.caption.copyWith(fontSize: 14)),
          Icon(Icons.chevron_right_rounded, color: LumenColors.muted),
        ],
      ),
      onTap: onTap,
    );
  }
}

/// Texts, anthology, paintings and fonts.
class CreditsScreen extends StatelessWidget {
  const CreditsScreen({super.key, required this.repository});

  final ContentRepository repository;

  Future<
    (List<ViaSacraAnthology>, List<ViaSacraCollection>, List<ArtworkCredit>)
  >
  _load() async {
    // One line per distinct work, sorted by artist.
    final seen = <String>{};
    final images =
        (await repository.artworkCredits()).values
            .where((c) => seen.add('${c.artist}|${c.title}'))
            .toList()
          ..sort((a, b) => a.artist.compareTo(b.artist));
    return (
      await repository.anthologies(),
      await repository.viaSacraCollections(),
      images,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.credits)),
      body: ReadableWidth(
        child: FutureBuilder(
          future: _load(),
          builder: (context, snapshot) {
            final data = snapshot.data;
            if (data == null) return const SizedBox.expand();
            final (anthologies, collections, images) = data;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
              children: [
                for (final a in anthologies) ...[
                  Text(s.anthology, style: LumenType.section),
                  const SizedBox(height: 6),
                  Text(a.title, style: LumenType.title(26)),
                  Text(
                    s.anthologyCredit(a.organizer),
                    style: LumenType.caption.copyWith(fontSize: 13.5),
                  ),
                  if (a.instagram != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          foregroundColor: LumenColors.accent,
                        ),
                        onPressed:
                            () => launchUrl(
                              Uri.parse(a.instagram!),
                              mode: LaunchMode.externalApplication,
                            ),
                        icon: const Icon(Icons.open_in_new_rounded, size: 16),
                        label: Text(s.onInstagram('@pe_albertoshintani')),
                      ),
                    ),
                  const Divider(height: 32),
                ],
                Text(s.texts, style: LumenType.section),
                const SizedBox(height: 8),
                for (final c in collections.where((c) => c.group == null))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      '${c.title} — ${c.author}'
                      '${c.source != null ? '\n${c.source}' : ''}',
                      style: LumenType.caption.copyWith(fontSize: 13.5),
                    ),
                  ),
                const Divider(height: 32),
                Text(s.paintings, style: LumenType.section),
                const SizedBox(height: 8),
                if (images.isEmpty)
                  Text(s.comingSoon, style: LumenType.caption)
                else
                  for (final c in images)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        '${c.artist} — ${c.title}'
                        '${c.year.isEmpty ? '' : ' (${c.year})'}\n'
                        '${c.location.isEmpty ? '' : '${c.location} · '}${s.licence(c.license)}',
                        style: LumenType.caption.copyWith(fontSize: 13),
                      ),
                    ),
                const Divider(height: 32),
                Text(s.typography, style: LumenType.section),
                const SizedBox(height: 8),
                Text(
                  s.fontsLine,
                  style: LumenType.caption.copyWith(fontSize: 13.5),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Keeps segment labels on one line on small phones ("Automático").
class _SegmentLabel extends StatelessWidget {
  const _SegmentLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(text, maxLines: 1, softWrap: false),
  );
}
