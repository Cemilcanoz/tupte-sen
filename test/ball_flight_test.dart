// Issue #14: Top taşıma animasyonu birim ve widget testleri.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tupte_sen/core/ball_skin.dart';
import 'package:tupte_sen/game/ball_flight.dart';

void main() {
  group('flightPoint', () {
    test('t=0 kaynak noktayı, t=1 hedef noktayı döner', () {
      const from = Offset(40, 220);
      const to = Offset(260, 180);

      expect(flightPoint(from, to, 0), from);
      expect(flightPoint(from, to, 1), to);
      expect(flightPoint(from, to, -0.2), from);
      expect(flightPoint(from, to, 1.2), to);
    });

    test('t=0.5 noktasında her iki noktanın da üstündedir (y daha küçük)', () {
      const pairs = <(Offset, Offset)>[
        (Offset(40, 220), Offset(240, 220)),
        (Offset(50, 320), Offset(220, 120)),
        (Offset(50, 120), Offset(220, 320)),
        (Offset(100, 200), Offset(100, 200)),
      ];

      for (final (from, to) in pairs) {
        final mid = flightPoint(from, to, 0.5);
        expect(mid.dy, lessThan(math.min(from.dy, to.dy)));
      }
    });

    test(
        'mesafe arttıkça yayın yüksekliği artar ve başta kalkış / sonda sekme yapar',
        () {
      const from = Offset(40, 240);
      const nearTo = Offset(100, 240);
      const farTo = Offset(320, 240);

      final nearMid = flightPoint(from, nearTo, 0.5);
      final farMid = flightPoint(from, farTo, 0.5);
      expect(farMid.dy, lessThan(nearMid.dy));

      // İlk dilimde dikey kalkış.
      final lifting = flightPoint(from, farTo, 0.1);
      expect(lifting.dx, closeTo(from.dx, 0.001));
      expect(lifting.dy, lessThan(from.dy));

      // Son %15'te hedefte hafif dikey sekme.
      final bouncing = flightPoint(from, farTo, 0.925);
      expect(bouncing.dx, closeTo(farTo.dx, 0.001));
      expect(bouncing.dy, lessThan(farTo.dy));
    });
  });

  group('BallFlight widget', () {
    const ballKey = Key('flying-ball');
    const skin = ColorSkin();

    Widget buildHarness({
      required Offset from,
      required Offset to,
      required VoidCallback onDone,
      Duration duration = const Duration(milliseconds: 280),
      bool disableAnimations = false,
    }) {
      return MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: disableAnimations),
          child: Stack(
            children: [
              BallFlight(
                from: from,
                to: to,
                duration: duration,
                onDone: onDone,
                child: KeyedSubtree(
                  key: ballKey,
                  child: skin.buildBall(0, 36),
                ),
              ),
            ],
          ),
        ),
      );
    }

    testWidgets('süre sonunda onDone tam bir kez çağrılır ve top hedefe varır',
        (tester) async {
      const from = Offset(30, 220);
      const to = Offset(230, 220);
      var doneCount = 0;

      await tester.pumpWidget(
        buildHarness(
          from: from,
          to: to,
          onDone: () => doneCount++,
        ),
      );

      expect(doneCount, 0);
      expect(tester.getTopLeft(find.byKey(ballKey)), from);

      // Yarı yolda top iki noktanın üstünde olmalı.
      await tester.pump(const Duration(milliseconds: 140));
      expect(doneCount, 0);
      expect(tester.getTopLeft(find.byKey(ballKey)).dy, lessThan(from.dy));

      // Süre tamamlandığında hedefe oturmalı ve onDone yalnız bir kez çağrılmalı.
      // (Ticker ilk karede başladığı için tam süre yerine animasyon bitene kadar bekle.)
      await tester.pumpAndSettle();
      expect(doneCount, 1);
      expect(tester.getTopLeft(find.byKey(ballKey)), to);

      // Ek karelerde tekrar çağrılmamalı.
      await tester.pump(const Duration(milliseconds: 300));
      expect(doneCount, 1);
    });

    testWidgets(
        'disableAnimations açıkken animasyonsuz ilk karede onDone çağırır',
        (tester) async {
      const from = Offset(30, 220);
      const to = Offset(230, 180);
      var doneCount = 0;

      await tester.pumpWidget(
        buildHarness(
          from: from,
          to: to,
          disableAnimations: true,
          onDone: () => doneCount++,
        ),
      );

      // İlk kare sonunda süre ilerlemeden hedef konumda ve onDone çağrılmış olmalı.
      expect(tester.getTopLeft(find.byKey(ballKey)), to);
      expect(doneCount, 1);

      await tester.pump(const Duration(milliseconds: 300));
      expect(doneCount, 1);
    });

    testWidgets(
        'uçuş sırasında dispose edildiğinde hata vermez ve onDone çağırmaz',
        (tester) async {
      var doneCount = 0;

      await tester.pumpWidget(
        buildHarness(
          from: const Offset(40, 200),
          to: const Offset(240, 200),
          onDone: () => doneCount++,
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));
      expect(doneCount, 0);

      // Animasyon devam ederken ağacı kaldır.
      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.takeException(), isNull);
      expect(doneCount, 0);
    });

    testWidgets('onDone içinde Stack üzerinden kaldırıldığında hata oluşmaz',
        (tester) async {
      for (final disable in [false, true]) {
        var active = true;
        var doneCount = 0;

        await tester.pumpWidget(
          StatefulBuilder(
            builder: (context, setState) {
              return MaterialApp(
                home: MediaQuery(
                  data: MediaQueryData(disableAnimations: disable),
                  child: Stack(
                    children: [
                      if (active)
                        BallFlight(
                          from: const Offset(20, 180),
                          to: const Offset(180, 180),
                          onDone: () {
                            doneCount++;
                            setState(() => active = false);
                          },
                          child: skin.buildBall(1, 36),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        );

        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(doneCount, 1);
        expect(find.byType(BallFlight), findsNothing);
      }
    });
  });
}
