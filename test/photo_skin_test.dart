import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tupte_sen/core/app_theme.dart';
import 'package:tupte_sen/core/ball_skin.dart';
import 'package:tupte_sen/photos/photo_skin.dart';

const _tinyPngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGP4z8AAAAMBAQDJ/pLvAAAAAElFTkSuQmCC';

void main() {
  late Directory tempDir;
  late File pngFile;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('tupte_photo_skin_');
    pngFile = File('${tempDir.path}${Platform.pathSeparator}p0.png');
    await pngFile.writeAsBytes(base64Decode(_tinyPngBase64), flush: true);
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('PhotoSkin geçerli id için ClipOval + cacheWidth=160 çizer (${mode.name})',
        (tester) async {
      final skin = PhotoSkin([pngFile.path]);

      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: mode,
        home: Scaffold(body: Center(child: skin.buildBall(0, 48))),
      ));
      await tester.pump();

      expect(find.byType(ClipOval), findsOneWidget);
      final image = tester.widget<Image>(find.byType(Image));
      expect(image.fit, BoxFit.cover);
      final provider = image.image as ResizeImage;
      expect(provider.width, 160);
      expect(provider.height, 160);
    });
  }

  testWidgets('PhotoSkin foto yetmezse veya id geçersizse ColorSkin’e düşer',
      (tester) async {
    final skin = PhotoSkin([pngFile.path]);

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Row(
          children: [
            skin.buildBall(1, 40),
            skin.buildBall(-1, 40),
          ],
        ),
      ),
    ));

    expect(find.byType(ClipOval), findsNothing);
    final containers = tester.widgetList<Container>(find.byType(Container)).toList();
    expect(containers, hasLength(2));
    final deco = containers.first.decoration! as BoxDecoration;
    expect(deco.color, ColorSkin.palette[1]);
    expect(deco.shape, BoxShape.circle);
  });
}
