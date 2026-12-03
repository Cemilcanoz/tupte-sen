// Issue #16. İlk açılış (onboarding) ekranı ve yönlendirme kapısı testleri.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tupte_sen/app.dart';
import 'package:tupte_sen/core/app_theme.dart';
import 'package:tupte_sen/levels/level_select_screen.dart';
import 'package:tupte_sen/onboarding/onboarding_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppTheme.mode.value = ThemeMode.system;
  });

  void useTurkishLocale(WidgetTester tester) {
    tester.platformDispatcher.localesTestValue = const [Locale('tr', 'TR')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  }

  testWidgets('ilk açılışta yüklenirken boş Scaffold, sonra onboarding görünür',
      (tester) async {
    useTurkishLocale(tester);
    await tester.pumpWidget(const TupteSenApp());
    // Tercih okunana kadar boş Scaffold gösterilir.
    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.byType(OnboardingScreen), findsNothing);
    expect(find.byType(LevelSelectScreen), findsNothing);

    await tester.pumpAndSettle();
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('Dokun, seç'), findsOneWidget);
    expect(find.text('Atla'), findsOneWidget);
  });

  testWidgets('Atla ana ekrana yönlendirir ve onboarding_done = true yazar',
      (tester) async {
    useTurkishLocale(tester);
    await tester.pumpWidget(const TupteSenApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Atla'));
    await tester.pumpAndSettle();

    expect(find.byType(LevelSelectScreen), findsOneWidget);
    expect(find.byType(OnboardingScreen), findsNothing);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('onboarding_done'), isTrue);
  });

  testWidgets('ikinci açılışta doğrudan ana ekran açılır', (tester) async {
    useTurkishLocale(tester);
    // İlk açılışta Atla ile tamamla.
    await tester.pumpWidget(const TupteSenApp(key: ValueKey('launch-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Atla'));
    await tester.pumpAndSettle();

    // Uygulamayı yeniden başlat (ikinci açılış).
    await tester.pumpWidget(const TupteSenApp(key: ValueKey('launch-2')));
    await tester.pumpAndSettle();

    expect(find.byType(LevelSelectScreen), findsOneWidget);
    expect(find.byType(OnboardingScreen), findsNothing);
  });

  testWidgets('3 sayfa kaydırılabilir ve son sayfada Başla ile tamamlanır',
      (tester) async {
    useTurkishLocale(tester);
    await tester.pumpWidget(const TupteSenApp());
    await tester.pumpAndSettle();

    // 1. kart
    expect(find.text('Dokun, seç'), findsOneWidget);
    expect(find.text('Atla'), findsOneWidget);
    expect(find.text('Başla'), findsNothing);

    // 2. karta kaydır
    await tester.drag(find.byType(PageView), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(find.text('Başka tüpe bırak'), findsOneWidget);
    expect(find.text('Atla'), findsOneWidget);
    expect(find.text('Başla'), findsNothing);

    // 3. karta kaydır
    await tester.drag(find.byType(PageView), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(find.text('Kendi fotoğraflarınla oyna'), findsOneWidget);
    expect(find.textContaining('telefondan çıkmaz'), findsOneWidget);
    expect(find.text('Atla'), findsOneWidget);
    expect(find.text('Başla'), findsOneWidget);

    // Başla → pushReplacement ile LevelSelectScreen ve tercih kaydı
    await tester.tap(find.text('Başla'));
    await tester.pumpAndSettle();

    expect(find.byType(LevelSelectScreen), findsOneWidget);
    expect(find.byType(OnboardingScreen), findsNothing);
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    expect(nav.canPop(), isFalse);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(onboardingDonePrefKey), isTrue);
  });

  testWidgets(
      'koyu temada, animasyon kapalıyken ve dokunma alanları >= 48 dp çalışır',
      (tester) async {
    useTurkishLocale(tester);
    AppTheme.mode.value = ThemeMode.dark;
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: TupteSenApp(),
      ),
    );
    await tester.pump();
    await tester.pump();

    final skipSize =
        tester.getSize(find.byKey(const ValueKey('onboarding-skip')));
    expect(skipSize.width, greaterThanOrEqualTo(48));
    expect(skipSize.height, greaterThanOrEqualTo(48));

    final nextSize =
        tester.getSize(find.byKey(const ValueKey('onboarding-next')));
    expect(nextSize.width, greaterThanOrEqualTo(48));
    expect(nextSize.height, greaterThanOrEqualTo(48));

    // Animasyonsuz modda İleri ile son sayfaya geçiş
    await tester.tap(find.text('İleri'));
    await tester.pump();
    expect(find.text('Başka tüpe bırak'), findsOneWidget);

    await tester.tap(find.text('İleri'));
    await tester.pump();
    expect(find.text('Kendi fotoğraflarınla oyna'), findsOneWidget);

    final startSize =
        tester.getSize(find.byKey(const ValueKey('onboarding-start')));
    expect(startSize.width, greaterThanOrEqualTo(48));
    expect(startSize.height, greaterThanOrEqualTo(48));
  });
}
