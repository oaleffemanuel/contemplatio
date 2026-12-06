// Verifies the 2026-11-25 batch on a simulator (screens in build/store_shots):
// flutter drive --driver=test_driver/integration_test.dart \
//   --target=integration_test/lote_1125_test.dart -d <device>
import 'package:contemplatio/data/content_repository.dart';
import 'package:contemplatio/data/image_focus.dart';
import 'package:contemplatio/data/lumen_settings.dart';
import 'package:contemplatio/main.dart';
import 'package:contemplatio/screens/rosary_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> wait(WidgetTester t, [int ms = 1500]) async {
    for (var i = 0; i < ms ~/ 100; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> shot(WidgetTester t, String name) async {
    await wait(t, 1200);
    await binding.takeScreenshot(name);
  }

  Future<void> swipe(WidgetTester t, [int times = 1]) async {
    for (var i = 0; i < times; i++) {
      await t.fling(find.byType(PageView).first, const Offset(-320, 0), 1400);
      await wait(t, 900);
    }
  }

  testWidgets('lote 25/11', (t) async {
    SharedPreferences.setMockInitialValues({
      'onboardingDone': true,
      'tutorial_rosary': true,
      'tutorial_via': true,
      'language': 'pt',
      'themeMode': 'dark',
    });
    final settings = await LumenSettings.load();
    await ImageFocus.load();
    await t.pumpWidget(
      LumenApp(settings: settings, repository: ContentRepository()),
    );
    await wait(t, 6000);

    // Continuity: from the 5th glorious mystery straight to the joyful ones.
    RosaryScreen.open(
      t.element(find.byType(Scaffold).first),
      ContentRepository(),
      setId: 'glorious',
    );
    await wait(t, 2500);
    await swipe(t, 4);
    await shot(t, 'c1-gloriosos-5');
    await swipe(t);
    await shot(t, 'c2-depois-gozosos-1');
    expect(find.textContaining('GOZOSOS'), findsWidgets);

    // Framed wide paintings: sorrowful mysteries 2 and 4.
    await swipe(t, 11);
    await shot(t, 'i1-dolorosos-2');
    await swipe(t, 2);
    await shot(t, 'i2-dolorosos-4');
    t.state<NavigatorState>(find.byType(Navigator).first).pop();
    await wait(t);

    // Via Sacra: the end is "concluded", not "continue".
    await t.tap(find.bySemanticsLabel('Via Sacra').last);
    await wait(t);
    await t.tap(find.textContaining('Josemaria').first);
    await wait(t);
    await t.tap(find.textContaining('Começar').last);
    await wait(t);
    await swipe(t, 20);
    await shot(t, 'v1-ultima-pagina');
    await t.tap(find.byKey(const ValueKey('via-finish')));
    await wait(t);
    await shot(t, 'v2-concluida');
    expect(find.text('Rezar novamente'), findsOneWidget);
    t.state<NavigatorState>(find.byType(Navigator).first).pop();
    await wait(t);
    await shot(t, 'v3-lista');
  });
}
