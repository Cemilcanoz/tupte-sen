// Issue #17. Haptics servisi birim testleri: platform kanalı çağrıları ve tercih kalıcılığı.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tupte_sen/core/haptics.dart';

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

  test('Varsayılan olarak açıktır ve üç titreşim türünü doğru tetikler',
      () async {
    expect(Haptics.instance.isOn, isTrue);

    await Haptics.instance.select();
    await Haptics.instance.error();
    await Haptics.instance.win();

    expect(vibrateCalls, hasLength(3));
    expect(vibrateCalls[0].arguments, 'HapticFeedbackType.selectionClick');
    expect(vibrateCalls[1].arguments, 'HapticFeedbackType.lightImpact');
    expect(vibrateCalls[2].arguments, 'HapticFeedbackType.mediumImpact');
  });

  test('Kapalıyken HapticFeedback.vibrate hiç çağrılmaz', () async {
    await Haptics.instance.setOn(false);
    expect(Haptics.instance.isOn, isFalse);

    await Haptics.instance.select();
    await Haptics.instance.error();
    await Haptics.instance.win();

    expect(vibrateCalls, isEmpty);
  });

  test('Tercih haptics_on anahtarıyla kalıcı olarak kaydedilir ve yüklenir',
      () async {
    await Haptics.instance.setOn(false);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('haptics_on'), isFalse);

    SharedPreferences.setMockInitialValues({'haptics_on': true});
    await Haptics.instance.load();
    expect(Haptics.instance.isOn, isTrue);

    SharedPreferences.setMockInitialValues({'haptics_on': false});
    await Haptics.instance.load();
    expect(Haptics.instance.isOn, isFalse);
  });

  test('Kapalıdan açığa alınınca titreşim yeniden çalışır', () async {
    await Haptics.instance.setOn(false);
    await Haptics.instance.select();
    expect(vibrateCalls, isEmpty);

    await Haptics.instance.setOn(true);
    await Haptics.instance.select();
    expect(vibrateCalls, hasLength(1));
    expect(vibrateCalls.single.arguments, 'HapticFeedbackType.selectionClick');
  });
}
