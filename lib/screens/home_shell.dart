import 'package:flutter/material.dart';

import '../widgets/readable_width.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';

import '../data/content_repository.dart';
import '../l10n/strings.dart';
import '../widgets/liquid_tab_bar.dart';
import '../widgets/lumen_icons.dart';
import 'home_screen.dart';
import 'rosary_sets_screen.dart';
import 'settings_screen.dart';
import 'via_sacra_screen.dart';

/// Início · Rosário · Via Sacra · Ajustes under a liquid-glass tab bar.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.repository,
    this.initialTab = 0,
    this.onTab,
  });

  final ContentRepository repository;

  /// Tab to open on; the app passes the last one so a theme or language
  /// change keeps the person where they were.
  final int initialTab;
  final ValueChanged<int>? onTab;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late int _tab = widget.initialTab;

  void _go(int tab) {
    setState(() => _tab = tab);
    widget.onTab?.call(tab);
  }

  final _scrolls = List.generate(4, (_) => ScrollController());

  @override
  void dispose() {
    for (final c in _scrolls) {
      c.dispose();
    }
    super.dispose();
  }

  /// Tapping the open tab again brings its list back to the top.
  void _scrollToTop(int tab) {
    final c = _scrolls[tab];
    if (c.hasClients && c.offset > 0) {
      c.animateTo(
        0,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    }
  }

  static Widget Function(Color) _fi(IconData icon) =>
      (c) => Icon(icon, color: c, size: 26);

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    // Android back on another tab goes to Início first, not out of the app.
    return PopScope(
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _go(0);
      },
      child: Scaffold(
        extendBody: true,
        body: IndexedStack(
          index: _tab,
          children: [
            for (final page in <Widget>[
              HomeScreen(
                repository: widget.repository,
                scrollController: _scrolls[0],
                onOpenTab: _go,
              ),
              RosarySetsScreen(
                repository: widget.repository,
                scrollController: _scrolls[1],
              ),
              ViaSacraScreen(
                repository: widget.repository,
                scrollController: _scrolls[2],
              ),
              SettingsScreen(
                repository: widget.repository,
                scrollController: _scrolls[3],
              ),
            ])
              ReadableWidth(child: page),
          ],
        ),
        bottomNavigationBar: ReadableWidth(
          maxWidth: 560,
          shrinkHeight: true,
          child: LiquidTabBar(
            index: _tab,
            onChanged: _go,
            onReselect: _scrollToTop,
            tabs: [
              LiquidTab(
                label: s.tabHome,
                icon: _fi(FluentIcons.home_24_regular),
                selectedIcon: _fi(FluentIcons.home_24_filled),
              ),
              LiquidTab(
                label: s.tabMysteries,
                icon: (c) => RosaryIcon(color: c, size: 26),
                selectedIcon:
                    (c) => RosaryIcon(color: c, size: 26, filled: true),
              ),
              LiquidTab(
                label: s.tabViaSacra,
                icon: (c) => CrossIcon(color: c, size: 26),
                selectedIcon:
                    (c) => CrossIcon(color: c, size: 26, filled: true),
              ),
              LiquidTab(
                label: s.tabSettings,
                icon: _fi(FluentIcons.settings_24_regular),
                selectedIcon: _fi(FluentIcons.settings_24_filled),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
