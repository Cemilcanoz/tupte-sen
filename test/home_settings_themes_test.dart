// Issue #18. Ana ekran ve Ayarlar: iki temada render + Ayarlar içinden anahtar/tema etkileşimi.
// Mevcut testlerin (level_select_screen, settings_screen, theme_picker, sound_switch,
// haptics_switch) kapsamadığı boşluklar: koyu temada ana ekran, küçük ekranda taşma yok,
// SettingsScreen İÇİNDE ses/titreşim dokunuşunun kalıcı tercihi değiştirmesi ve tema
// seçicinin uygulamanın gerçek temasını değiştirmesi.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tupte_sen/core/app_theme.dart';
import 'package:tupte_sen/core/haptics.dart';
import 'package:tupte_sen/core/sounds.dart';
import 'package:tupte_sen/levels/level_select_screen.dart';
import 'package:tupte_sen/photos/settings_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> resetState([Map<String, Object> prefs = const {}]) async {
    SharedPreferences.setMockInitialValues(prefs);
    AppTheme.mode.value = ThemeMode.system;
    Sounds.instance.resetForTesting();
    await Haptics.instance.load();
  }

  setUp(() async => resetState());
  tearDown(() {
    Sounds.instance.resetForTesting();
    AppTheme.mode.value = ThemeMode.system;
  });

  // Telefon boyutu (360x640 dp), tüm Ayarlar öğeleri taşma olmadan denensin.
  void usePhoneSize(WidgetTester tester) {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(360, 1200);
    addTearDown(tester.view.reset);
  }

  Widget app(Widget home, ThemeMode mode) => MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: mode,
        home: home,
      );

  // AppTheme.mode'u gerçek uygulamadaki gibi dinleyen sarmalayıcı.
  Widget liveApp(Widget home) => ValueListenableBuilder<ThemeMode>(
        valueListenable: AppTheme.mode,
        builder: (_, mode, __) => app(home, mode),
      );

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('ana ekran ${mode.name} temada taşmadan çizilir, açık seviyeler görünür',
        (tester) async {
      await resetState({'highest_unlocked': 5});
      usePhoneSize(tester);
      await tester.pumpWidget(app(const LevelSelectScreen(), mode));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final brightness =
          Theme.of(tester.element(find.byType(LevelSelectScreen))).brightness;
      expect(brightness,
          mode == ThemeMode.dark ? Brightness.dark : Brightness.light);

      expect(find.text('Tüpte Sen'), findsOneWidget);
      for (var i = 1; i <= 5; i++) {
        expect(find.byKey(ValueKey('level-$i')), findsOneWidget);
        expect(find.text('$i'), findsOneWidget);
      }
      expect(find.text('6'), findsNothing);
      expect(find.widgetWithText(FilledButton, 'Devam: Seviye 5'),
          findsOneWidget);
    });

    testWidgets('ayarlar ${mode.name} temada taşmadan çizilir', (tester) async {
      usePhoneSize(tester);
      await tester.pumpWidget(app(const SettingsScreen(), mode));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final brightness =
          Theme.of(tester.element(find.byType(SettingsScreen))).brightness;
      expect(brightness,
          mode == ThemeMode.dark ? Brightness.dark : Brightness.light);
      expect(find.text('Ayarlar'), findsOneWidget);
      expect(find.text('Tema'), findsOneWidget);
      expect(find.text('Ses'), findsOneWidget);
      expect(find.text('Titreşim'), findsOneWidget);
    });

    testWidgets('Ayarlar içinde Ses ve Titreşim dokunuşu tercihi kaydeder (${mode.name})',
        (tester) async {
      usePhoneSize(tester);
      await tester.pumpWidget(app(const SettingsScreen(), mode));
      await tester.pumpAndSettle();

      final sound = find.widgetWithText(SwitchListTile, 'Ses');
      final haptics = find.widgetWithText(SwitchListTile, 'Titreşim');
      expect(tester.widget<SwitchListTile>(sound).value, isTrue);
      expect(tester.widget<SwitchListTile>(haptics).value, isTrue);

      await tester.tap(sound);
      await tester.pumpAndSettle();
      expect(tester.widget<SwitchListTile>(sound).value, isFalse);
      expect(tester.widget<SwitchListTile>(haptics).value, isTrue,
          reason: 'ses anahtarı titreşimi etkilememeli');

      await tester.tap(haptics);
      await tester.pumpAndSettle();
      expect(tester.widget<SwitchListTile>(haptics).value, isFalse);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('sound_on'), isFalse);
      expect(prefs.getBool('haptics_on'), isFalse);
      expect(Haptics.instance.isOn, isFalse);
      expect(await Sounds.instance.isOn(), isFalse);
    });
  }

  testWidgets('Ayarlar içinde Koyu seçilince uygulama teması gerçekten koyulaşır',
      (tester) async {
    usePhoneSize(tester);
    await tester.pumpWidget(liveApp(const SettingsScreen()));
    await tester.pumpAndSettle();

    Brightness current() =>
        Theme.of(tester.element(find.byType(SettingsScreen))).brightness;
    expect(current(), Brightness.light); // test ortamında sistem açık

    await tester.tap(find.text('Koyu'));
    await tester.pumpAndSettle();
    expect(AppTheme.mode.value, ThemeMode.dark);
    expect(current(), Brightness.dark);

    await tester.tap(find.text('Açık'));
    await tester.pumpAndSettle();
    expect(AppTheme.mode.value, ThemeMode.light);
    expect(current(), Brightness.light);

    await tester.tap(find.text('Sistem'));
    await tester.pumpAndSettle();
    expect(AppTheme.mode.value, ThemeMode.system);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('theme_mode'), 'system');
  });

  testWidgets('kayıtlı koyu tema ayarlarda Koyu segmentini seçili gösterir',
      (tester) async {
    await resetState({'theme_mode': 'dark'});
    await AppTheme.load();
    usePhoneSize(tester);
    await tester.pumpWidget(liveApp(const SettingsScreen()));
    await tester.pumpAndSettle();

    final button = tester.widget<SegmentedButton<ThemeMode>>(
        find.byType(SegmentedButton<ThemeMode>));
    expect(button.selected, {ThemeMode.dark});
    expect(
        Theme.of(tester.element(find.byType(SettingsScreen))).brightness,
        Brightness.dark);
  });
}
