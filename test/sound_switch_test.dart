// Issue #10. SoundSwitch: ses açık/kapalı anahtarı ve kalıcı tercih testi.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tupte_sen/core/app_theme.dart';
import 'package:tupte_sen/core/sounds.dart';
import 'package:tupte_sen/settings/sound_switch.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Sounds.instance.resetForTesting();
  });

  tearDown(() {
    Sounds.instance.resetForTesting();
  });

  testWidgets('varsayılan olarak açık başlar, dokununca kapanır ve kaydedilir',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(body: SoundSwitch()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ses'), findsOneWidget);
    final tileFinder = find.byType(SwitchListTile);
    expect(tester.widget<SwitchListTile>(tileFinder).value, isTrue);
    expect(tester.getSize(tileFinder).height, greaterThanOrEqualTo(48));

    await tester.tap(tileFinder);
    await tester.pumpAndSettle();

    expect(tester.widget<SwitchListTile>(tileFinder).value, isFalse);
    expect(await Sounds.instance.isOn(), isFalse);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('sound_on'), isFalse);
  });

  testWidgets('kayıtlı kapalı tercihi yükler ve koyu temada da çalışır',
      (tester) async {
    SharedPreferences.setMockInitialValues({'sound_on': false});

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          theme: AppTheme.dark(),
          home: const Scaffold(body: SoundSwitch()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final tileFinder = find.byType(SwitchListTile);
    expect(tester.widget<SwitchListTile>(tileFinder).value, isFalse);

    await tester.tap(tileFinder);
    await tester.pumpAndSettle();

    expect(tester.widget<SwitchListTile>(tileFinder).value, isTrue);
    expect(await Sounds.instance.isOn(), isTrue);
  });
}
