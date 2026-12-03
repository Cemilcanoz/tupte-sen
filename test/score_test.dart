// Issue #15: Hedef hamle (parFor) ve 1–3 yıldız (starsFor) birim testleri.
import 'package:flutter_test/flutter_test.dart';
import 'package:tupte_sen/game/score.dart';

void main() {
  group('parFor', () {
    test('3 ve 12 renk için pozitif ve artan hedef döner', () {
      expect(parFor(3), 11);
      expect(parFor(12), 47);
      expect(parFor(12), greaterThan(parFor(3)));
    });

    test('renk sayısı arttıkça hedef monoton artar', () {
      for (var c = 1; c < 12; c++) {
        expect(parFor(c), greaterThan(0));
        expect(parFor(c + 1), greaterThan(parFor(c)));
      }
    });

    test('0 ve negatif renk sayısında ArgumentError atar', () {
      expect(() => parFor(0), throwsArgumentError);
      expect(() => parFor(-1), throwsArgumentError);
      expect(() => parFor(-12), throwsArgumentError);
    });
  });

  group('starsFor — sınır değerleri', () {
    test('3 renk için par, par+1 ve par*1.5 (yukarı yuvarlama) sınırları', () {
      final par = parFor(3); // 11
      final twoStarMax = (par * 1.5).ceil(); // (16.5).ceil() = 17

      expect(starsFor(1, 3), 3);
      expect(starsFor(par - 1, 3), 3);
      expect(starsFor(par, 3), 3);

      expect(starsFor(par + 1, 3), 2);
      expect(starsFor((par * 1.5).floor(), 3), 2); // 16 -> 2 yıldız
      expect(starsFor(twoStarMax, 3), 2); // 17 -> yukarı yuvarlama sınırı

      expect(starsFor(twoStarMax + 1, 3), 1); // 18 -> 1 yıldız
      expect(starsFor(100, 3), 1);
    });

    test('12 renk için par, par+1 ve par*1.5 (yukarı yuvarlama) sınırları', () {
      final par = parFor(12); // 47
      final twoStarMax = (par * 1.5).ceil(); // (70.5).ceil() = 71

      expect(starsFor(1, 12), 3);
      expect(starsFor(par - 1, 12), 3);
      expect(starsFor(par, 12), 3);

      expect(starsFor(par + 1, 12), 2);
      expect(starsFor((par * 1.5).floor(), 12), 2); // 70 -> 2 yıldız
      expect(starsFor(twoStarMax, 12), 2); // 71 -> yukarı yuvarlama sınırı

      expect(starsFor(twoStarMax + 1, 12), 1); // 72 -> 1 yıldız
      expect(starsFor(250, 12), 1);
    });

    test('tüm renk sayılarında sonuç 1..3 aralığındadır', () {
      for (var c = 1; c <= 12; c++) {
        final par = parFor(c);
        final limit = (par * 1.5).ceil();
        expect(starsFor(1, c), 3);
        expect(starsFor(par, c), 3);
        expect(starsFor(par + 1, c), 2);
        expect(starsFor(limit, c), 2);
        expect(starsFor(limit + 1, c), 1);
      }
    });
  });

  group('starsFor — geçersiz girdiler', () {
    test('0 ve negatif hamlede ArgumentError atar', () {
      expect(() => starsFor(0, 3), throwsArgumentError);
      expect(() => starsFor(-1, 3), throwsArgumentError);
      expect(() => starsFor(-20, 12), throwsArgumentError);
    });

    test('0 ve negatif renk sayısında ArgumentError atar', () {
      expect(() => starsFor(1, 0), throwsArgumentError);
      expect(() => starsFor(10, -1), throwsArgumentError);
      expect(() => starsFor(0, 0), throwsArgumentError);
    });
  });
}
