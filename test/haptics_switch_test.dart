// Issue #17. HapticsSwitch widget testleri: anahtar etkileşimi, kalıcılık ve tema uyumu.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tupte_sen/core/app_theme.dart';
import 'package:tupte_sen/core/haptics.dart';
import 'package:tupte_sen/settings/haptics_switch.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final List<MethodCall> vibrateCalls = <MethodCall>[];

  setUp(() async {
    vibrateCalls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform,
            (MethodCall call) async {
      if (call.method == 'HapticFeedback.vibrate') {
        vibrateCalls.add(call);
      }
      return null;
    });
    SharedPreferences.setMockInitialValues({});
    await Haptics.instance.load();
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  testWidgets(
      'Titreşim anahtarı varsayılan açık gelir ve dokununca kapanıp kaydedilir',
      (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(body: HapticsSwitch()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Titreşim'), findsOneWidget);
    expect(tester.getSize(find.byType(SwitchListTile)).height,
        greaterThanOrEqualTo(48));

    SwitchListTile tile =
        tester.widget<SwitchListTile>(find.byType(SwitchListTile));
    expect(tile.value, isTrue);

    await tester.tap(find.text('Titreşim'));
    await tester.pumpAndSettle();

    tile = tester.widget<SwitchListTile>(find.byType(SwitchListTile));
    expect(tile.value, isFalse);
    expect(Haptics.instance.isOn, isFalse);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('haptics_on'), isFalse);

    await Haptics.instance.select();
    expect(vibrateCalls, isEmpty);

    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();

    expect(Haptics.instance.isOn, isTrue);
    expect(prefs.getBool('haptics_on'), isTrue);

    await Haptics.instance.win();
    expect(vibrateCalls, hasLength(1));
  });

  testWidgets('Kayıtlı kapalı tercihi koyu temada da doğru yükler',
      (tester) async {
    SharedPreferences.setMockInitialValues({'haptics_on': false});

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: const Scaffold(body: HapticsSwitch()),
      ),
    );
    await tester.pumpAndSettle();

    final tile = tester.widget<SwitchListTile>(find.byType(SwitchListTile));
    expect(tile.value, isFalse);
    expect(Haptics.instance.isOn, isFalse);
  });
}
