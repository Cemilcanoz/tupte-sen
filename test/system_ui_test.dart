// Sahibi: Serdar (Issue #38). Kenardan kenara: çubuk stili temaya uyar, düğmeler sistem çubuklarının altında kalmaz.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tupte_sen/core/app_theme.dart';
import 'package:tupte_sen/core/models.dart';
import 'package:tupte_sen/core/system_ui.dart';
import 'package:tupte_sen/game/game_screen.dart';
import 'package:tupte_sen/photos/settings_screen.dart';

void main() {
  test('açık temada koyu ikonlar, koyu temada açık ikonlar; çubuklar şeffaf', () {
    final light = SystemUi.styleFor(Brightness.light);
    expect(light.statusBarIconBrightness, Brightness.dark);
    expect(light.systemNavigationBarIconBrightness, Brightness.dark);
    expect(light.statusBarColor, Colors.transparent);
    expect(light.systemNavigationBarColor, Colors.transparent);

    final dark = SystemUi.styleFor(Brightness.dark);
    expect(dark.statusBarIconBrightness, Brightness.light);
    expect(dark.systemNavigationBarIconBrightness, Brightness.light);
  });

  // Android 15 kenardan kenara: üstte 24 dp durum çubuğu, altta 48 dp gezinme çubuğu.
  const insets = EdgeInsets.only(top: 24, bottom: 48);

  Future<void> pumpEdgeToEdge(WidgetTester tester, Widget home,
      {ThemeMode mode = ThemeMode.light, Size screen = const Size(400, 800)}) async {
    tester.view.physicalSize = screen;
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 24, bottom: 48);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: mode,
      builder: SystemUi.wrap,
      home: home,
    ));
    await tester.pumpAndSettle();
  }

  void expectClearOfBars(WidgetTester tester, Finder f) {
    final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    for (final e in f.evaluate()) {
      final r = tester.getRect(find.byWidget(e.widget).first);
      expect(r.top, greaterThanOrEqualTo(insets.top), reason: '$r durum çubuğunun altında');
      expect(r.bottom, lessThanOrEqualTo(screen.height - insets.bottom), reason: '$r gezinme çubuğunun altında');
    }
  }

  testWidgets('MaterialApp.builder temaya göre çubuk stili verir', (tester) async {
    await pumpEdgeToEdge(tester, const Scaffold(body: SizedBox()), mode: ThemeMode.dark);
    final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
      find.byWidgetPredicate((w) => w is AnnotatedRegion<SystemUiOverlayStyle>).first,
    );
    expect(region.value.statusBarIconBrightness, Brightness.light);
  });

  testWidgets('oyun ekranı: düğmeler ve tüpler çubukların altında kalmaz', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await pumpEdgeToEdge(
      tester,
      const GameScreen(level: Level(number: 1, tubes: [[0, 1, 0, 1], [1, 0, 1, 0], [], []])),
    );
    expectClearOfBars(tester, find.byType(IconButton));
    for (var i = 0; i < 4; i++) {
      expectClearOfBars(tester, find.byKey(ValueKey('tube-$i')));
    }
  });

  testWidgets('ayarlar: son satır gezinme çubuğunun altında kalmaz', (tester) async {
    SharedPreferences.setMockInitialValues({});
    // Kısa ekran: liste kaydırılabilir olsun, en alttaki satır gezinme çubuğuna dayansın.
    await pumpEdgeToEdge(tester, const SettingsScreen(), screen: const Size(400, 360));
    final list = find.byType(Scrollable).first;
    await tester.dragUntilVisible(find.byType(ListTile).last, list, const Offset(0, -200));
    await tester.drag(list, const Offset(0, -2000));
    await tester.pumpAndSettle();
    expectClearOfBars(tester, find.byType(ListTile).last);
  });
}
