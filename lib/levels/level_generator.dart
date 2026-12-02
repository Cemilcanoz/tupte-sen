// Sahibi: Samet. Saf Dart. Aynı levelNumber her zaman aynı seviyeyi üretmeli (Random(seed)).
import '../core/models.dart';

class LevelGenerator {
  /// Zorluk eğrisi önerisi: 1–10 → 3 renk, 11–30 → 4–5, 31–80 → 6–8, 80+ → 9–12; her zaman +2 boş tüp.
  Level generate(int levelNumber) => throw UnimplementedError('Samet');

  /// Üretilen seviyenin çözülebilir olduğunu BFS/DFS ile doğrular. generate() yalnız çözülebilir döndürür.
  bool isSolvable(Level level) => throw UnimplementedError('Samet');
}
