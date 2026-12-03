// LevelProgress kalıcılık testleri.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tupte_sen/levels/level_progress.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('varsayılan açık seviye 1 döner', () async {
    final progress = LevelProgress();
    expect(await progress.highestUnlocked(), 1);
  });

  test('markCompleted(3) en yüksek açık seviyeyi 4 yapar', () async {
    final progress = LevelProgress();
    await progress.markCompleted(3);
    expect(await progress.highestUnlocked(), 4);
  });

  test('daha küçük markCompleted mevcut ilerlemeyi düşürmez', () async {
    final progress = LevelProgress();
    await progress.markCompleted(3);
    await progress.markCompleted(1);
    await progress.markCompleted(2);
    expect(await progress.highestUnlocked(), 4);

    await progress.markCompleted(4);
    expect(await progress.highestUnlocked(), 5);
  });
}
