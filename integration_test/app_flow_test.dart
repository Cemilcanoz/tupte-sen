// Issue #41: uçtan uca akış — açılış → nasıl oynanır (Atla) → 1–3. seviyeler kazanılır
// → ayarlarda fotoğraf modu görünür, tema Koyu yapılır → ana ekrana dönülür.
// Play Pre-launch robotu da benzer gezer: akışın sonunda açık diyalog kalmamalı.
//
// Çalıştırma (telefon/emülatör bağlıyken): flutter test integration_test/app_flow_test.dart
// Cihazsız (masaüstü test motorunda): flutter test integration_test/app_flow_test.dart -d flutter-tester
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tupte_sen/app.dart';
import 'package:tupte_sen/core/app_theme.dart';
import 'package:tupte_sen/core/game_engine.dart';
import 'package:tupte_sen/core/models.dart';
import 'package:tupte_sen/levels/level_generator.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('açılış → 3 seviye → ayarlarda tema', (tester) async {
    // Temiz kurulum; ses kapalı ki test sessiz ve cihazdan bağımsız olsun.
    SharedPreferences.setMockInitialValues({'sound_on': false});
    await AppTheme.load();
    await tester.pumpWidget(const TupteSenApp());

    // 1) İlk açılış: nasıl oynanır ekranı "Atla" ile geçilir.
    await _pumpUntil(tester, find.text('Atla'));
    await tester.tap(find.text('Atla'));
    await _pumpUntil(tester, find.byKey(const ValueKey('level-1')));

    // 2) Seviye 1'i aç; 1–3. seviyeleri çöz, her birinde "Sonraki seviye" ile ilerle.
    await tester.tap(find.byKey(const ValueKey('level-1')));
    final generator = LevelGenerator();
    for (var n = 1; n <= 3; n++) {
      await _pumpUntil(tester, find.text('Seviye $n'));
      // Sayfa geçişi bitsin: önceki seviyenin tüpleri ekrandan kalksın.
      await _pumpUntil(tester, find.byKey(const ValueKey('tube-0')),
          exactlyOne: true);
      for (final m in _solve(generator.generate(n))) {
        await tester.tap(find.byKey(ValueKey('tube-${m.from}')));
        await tester.pump(const Duration(milliseconds: 50));
        await tester.tap(find.byKey(ValueKey('tube-${m.to}')));
        // Top uçuşu (#55) varsa bitsin.
        await tester.pump(const Duration(milliseconds: 450));
      }
      await _pumpUntil(tester, find.text('Sonraki seviye'));
      await tester.tap(find.text('Sonraki seviye'));
    }

    // 3) Seviye 4 açıldı; hamle yapmadan geri dön (onay diyaloğu çıkmamalı).
    await _pumpUntil(tester, find.text('Seviye 4'));
    await _pumpUntil(tester, find.byKey(const ValueKey('tube-0')),
        exactlyOne: true);
    await tester.pageBack();
    await _pumpUntil(tester, find.byKey(const ValueKey('level-4')));
    expect(find.byType(AlertDialog), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('highest_unlocked'), 4);

    // 4) Ayarlar: fotoğraf modu bölümü görünür, tema Koyu yapılır.
    await tester.tap(find.byTooltip('Ayarlar'));
    await _pumpUntil(tester, find.text('Kendi fotoğraflarınla oyna'));
    final koyu = find.text('Koyu');
    await tester.scrollUntilVisible(koyu, 200,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(koyu);
    await tester.pump(const Duration(milliseconds: 500));
    expect(AppTheme.mode.value, ThemeMode.dark);
    expect(prefs.getString('theme_mode'), 'dark');
    expect(
      Theme.of(tester.element(find.text('Kendi fotoğraflarınla oyna')))
          .brightness,
      Brightness.dark,
    );

    // 5) Ana ekrana dön; açık diyalog kalmasın.
    await tester.pageBack();
    await _pumpUntil(tester, find.byKey(const ValueKey('level-1')));
    expect(find.byType(AlertDialog), findsNothing);
  });
}

/// [finder] görünene kadar kare kare ilerler (sonsuz animasyonlarda pumpAndSettle takılmasın diye).
Future<void> _pumpUntil(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 15),
  bool exactlyOne = false,
}) async {
  const step = Duration(milliseconds: 100);
  for (var i = 0; i * step.inMilliseconds < timeout.inMilliseconds; i++) {
    await tester.pump(step);
    final count = finder.evaluate().length;
    if (exactlyOne ? count == 1 : count > 0) return;
  }
  throw TestFailure('Zaman aşımı: $finder bulunamadı');
}

/// Seviyeyi oyunun kendi motoruyla derinlik öncelikli arayarak çözer; hamle listesini döndürür.
List<Move> _solve(Level level) {
  final engine = GameEngine(level);
  final seen = <String>{};
  final path = <Move>[];

  bool search() {
    if (engine.isSolved) return true;
    if (!seen.add(engine.tubes.map((t) => t.join(',')).join('|'))) return false;
    for (var from = 0; from < engine.tubes.length; from++) {
      for (var to = 0; to < engine.tubes.length; to++) {
        if (from == to || !engine.canMove(from, to)) continue;
        engine.move(from, to);
        path.add(engine.history.last);
        if (search()) return true;
        engine.undo();
        path.removeLast();
      }
    }
    return false;
  }

  if (!search()) throw StateError('Seviye ${level.number} çözülemedi');
  return path;
}
