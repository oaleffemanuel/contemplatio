import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// User preferences and reading positions, persisted on device.
final class LumenSettings extends ChangeNotifier {
  LumenSettings(this._prefs);

  final SharedPreferences _prefs;

  static Future<LumenSettings> load() async =>
      LumenSettings(await SharedPreferences.getInstance());

  /// Multiplier for prayer text (meditations, stations).
  double get textScale => _prefs.getDouble('textScale') ?? 1.0;
  set textScale(double value) {
    _prefs.setDouble('textScale', value);
    notifyListeners();
  }

  /// The set chosen by hand today, if any; tomorrow the app opens on the
  /// mysteries of the day again.
  String? chosenSetFor(DateTime day) =>
      _prefs.getString('chosenSetDate') == _dayKey(day)
          ? _prefs.getString('chosenSet')
          : null;

  void chooseSet(String setId, DateTime day) {
    _prefs
      ..setString('chosenSet', setId)
      ..setString('chosenSetDate', _dayKey(day));
  }

  /// `dark`, `light` or `system`.
  String get themeMode => _prefs.getString('themeMode') ?? 'dark';
  set themeMode(String value) {
    _prefs.setString('themeMode', value);
    notifyListeners();
  }

  bool get onboardingDone => _prefs.getBool('onboardingDone') ?? false;
  set onboardingDone(bool value) {
    _prefs.setBool('onboardingDone', value);
    notifyListeners();
  }

  /// `system` (the phone's language when it is one of ours) or a code.
  String get language => _prefs.getString('language') ?? 'system';
  set language(String value) {
    _prefs.setString('language', value);
    notifyListeners();
  }

  static const languages = ['pt', 'la', 'it', 'fr', 'es'];

  /// The language actually shown: Portuguese when the phone's is not one of
  /// the five (the app was born in Portuguese).
  String get resolvedLanguage =>
      resolvedLanguageFor(PlatformDispatcher.instance.locales);

  /// Same, for a given list of phone languages (the app keeps a snapshot so
  /// a change does not close what is open).
  String resolvedLanguageFor(List<Locale> locales) {
    if (language != 'system') return language;
    for (final locale in locales) {
      if (languages.contains(locale.languageCode)) return locale.languageCode;
    }
    return 'pt';
  }

  /// Interactive tutorial seen on the contemplation and Via Sacra screens.
  bool tutorialSeen(String screen) =>
      _prefs.getBool('tutorial_$screen') ?? false;

  void setTutorialSeen(String screen, bool seen) =>
      _prefs.setBool('tutorial_$screen', seen);

  int meditationIndex(String setId, int mystery) =>
      _prefs.getInt('med_${setId}_$mystery') ?? 0;

  void setMeditationIndex(String setId, int mystery, int index) =>
      _prefs.setInt('med_${setId}_$mystery', index);

  /// Index of the last station read; null when not started (or finished).
  int? lastStation(String collectionId) =>
      _prefs.getInt('station_$collectionId');

  void setLastStation(String collectionId, int? index) {
    if (_prefs.getInt('station_$collectionId') == index) return;
    if (index == null) {
      _prefs.remove('station_$collectionId');
    } else {
      _prefs.setInt('station_$collectionId', index);
    }
    notifyListeners();
  }

  /// The whole Via Sacra was prayed; cleared when it is started again.
  bool viaCompleted(String collectionId) =>
      _prefs.getBool('via_done_$collectionId') ?? false;

  void setViaCompleted(String collectionId, bool done) {
    if (viaCompleted(collectionId) == done) return;
    _prefs.setBool('via_done_$collectionId', done);
    notifyListeners();
  }

  static String _dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';
}

/// Gives every screen access to [LumenSettings] and rebuilds on change.
class LumenScope extends InheritedNotifier<LumenSettings> {
  const LumenScope({
    super.key,
    required LumenSettings settings,
    required super.child,
  }) : super(notifier: settings);

  static LumenSettings of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LumenScope>()!.notifier!;
}
