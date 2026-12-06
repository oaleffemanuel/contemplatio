import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app/theme.dart';
import 'data/content_repository.dart';
import 'data/image_focus.dart';
import 'data/lumen_settings.dart';
import 'screens/home_shell.dart';
import 'screens/onboarding_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = await LumenSettings.load();
  await ImageFocus.load();
  runApp(LumenApp(settings: settings, repository: ContentRepository()));
}

class LumenApp extends StatefulWidget {
  const LumenApp({super.key, required this.settings, required this.repository});

  final LumenSettings settings;
  final ContentRepository repository;

  @override
  State<LumenApp> createState() => _LumenAppState();
}

class _LumenAppState extends State<LumenApp> with WidgetsBindingObserver {
  /// Tab of the shell, kept here so a theme or language change (which
  /// rebuilds the app) does not send the person back to Início.
  int _tab = 0;

  /// The phone's appearance and languages as last applied. A change is
  /// applied at once on the tabs, but waits while a prayer screen is open:
  /// rebuilding the app would close it.
  Brightness _brightness = PlatformDispatcher.instance.platformBrightness;
  List<Locale> _locales = PlatformDispatcher.instance.locales;

  /// Watches the current navigator (a new one each time the app rebuilds).
  late _PopObserver _observer = _PopObserver(_applyPhoneChanges);

  void _applyPhoneChanges() {
    if (_observer.navigator?.canPop() ?? false) return;
    final b = PlatformDispatcher.instance.platformBrightness;
    final l = PlatformDispatcher.instance.locales;
    if (b == _brightness && listEquals(l, _locales)) return;
    setState(() {
      _brightness = b;
      _locales = l;
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// "Automático" follows the phone.
  @override
  void didChangePlatformBrightness() => _applyPhoneChanges();

  /// "Do aparelho" follows the phone's language too.
  @override
  void didChangeLocales(List<Locale>? locales) => _applyPhoneChanges();

  LumenPalette _palette() => switch (widget.settings.themeMode) {
    'light' => LumenPalette.light,
    'system' =>
      _brightness == Brightness.light ? LumenPalette.light : LumenPalette.dark,
    _ => LumenPalette.dark,
  };

  @override
  Widget build(BuildContext context) {
    final settings = widget.settings;
    return LumenScope(
      settings: settings,
      child: ListenableBuilder(
        listenable: settings,
        builder: (context, _) {
          // Colors are read from the current palette while building, so the
          // whole tree is rebuilt (keyed) when the theme changes.
          final palette = _palette();
          LumenPalette.current = palette;
          final light = palette.brightness == Brightness.light;
          final language = settings.resolvedLanguageFor(_locales);
          widget.repository.language = language;
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value:
                light ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light,
            child: MaterialApp(
              // Rebuilt on theme or language change, so every screen reads
              // its texts again.
              key: ValueKey((palette.brightness, language)),
              navigatorObservers: [
                _observer = _PopObserver(_applyPhoneChanges),
              ],
              title: 'Lumen',
              debugShowCheckedModeBanner: false,
              // System widgets have no Latin; they use Italian there.
              locale: Locale(language == 'la' ? 'it' : language),
              supportedLocales: const [
                Locale('pt'),
                Locale('it'),
                Locale('fr'),
                Locale('es'),
              ],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              theme: buildLumenTheme(),
              // The app has its own text size setting; cap the system one so
              // layouts stay composed (Biblia Traditio does the same).
              builder:
                  (context, child) => MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.3,
                    child: child!,
                  ),
              home:
                  settings.onboardingDone
                      ? HomeShell(
                        repository: widget.repository,
                        initialTab: _tab,
                        onTab: (i) => _tab = i,
                      )
                      : OnboardingScreen(
                        onDone: () => settings.onboardingDone = true,
                      ),
            ),
          );
        },
      ),
    );
  }
}

/// Calls back when a screen is closed, to apply phone changes held back
/// while it was open.
class _PopObserver extends NavigatorObserver {
  _PopObserver(this.onPop);

  final VoidCallback onPop;

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      WidgetsBinding.instance.addPostFrameCallback((_) => onPop());
}
