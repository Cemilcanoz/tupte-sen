// Issue #33. AboutTile: görünüm, gizlilik diyaloğu, pano kopyalama ve lisans sayfası testleri.
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tupte_sen/core/app_theme.dart';
import 'package:tupte_sen/settings/about_tile.dart';

void main() {
  String? copiedText;

  setUp(() {
    copiedText = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        final args = call.arguments as Map<dynamic, dynamic>;
        copiedText = args['text'] as String?;
        return null;
      }
      if (call.method == 'Clipboard.getData') {
        return <String, dynamic>{'text': copiedText};
      }
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  Widget buildTestApp({
    ThemeMode themeMode = ThemeMode.light,
    bool disableAnimations = false,
  }) {
    return MaterialApp(
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(disableAnimations: disableAnimations),
        child: child!,
      ),
      home: const Scaffold(body: AboutTile()),
    );
  }

  testWidgets('AboutTile render edilir ve dokunma alanı en az 48 dp olur', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());

    expect(find.text('Gizlilik ve hakkında'), findsOneWidget);
    expect(
      find.text('Gizlilik özeti ve açık kaynak lisansları'),
      findsOneWidget,
    );
    expect(find.text('Sürüm 1.0.0'), findsNothing);

    final size = tester.getSize(find.byType(AboutTile));
    expect(size.height, greaterThanOrEqualTo(48));
  });

  testWidgets(
    'dokununca sürüm, gizlilik metni, URL ve ses lisansı görünür; Kapat ile kapanır',
    (tester) async {
      await tester.pumpWidget(buildTestApp(themeMode: ThemeMode.dark));

      await tester.tap(find.byType(AboutTile));
      await tester.pumpAndSettle();

      expect(find.text('Tüpte Sen'), findsOneWidget);
      expect(find.text('Sürüm 1.0.0'), findsOneWidget);
      expect(find.textContaining('Veri toplamıyoruz'), findsOneWidget);
      expect(find.textContaining('İnternet, reklam, analitik'), findsOneWidget);
      expect(
          find.textContaining('Fotoğraflar cihazdan çıkmaz'), findsOneWidget);
      expect(
        find.text('https://cemilcanoz.github.io/tupte-sen/'),
        findsOneWidget,
      );
      expect(find.textContaining('CC0'), findsOneWidget);

      expect(
        tester
            .getSize(
              find.widgetWithText(FilledButton, 'Bağlantıyı kopyala'),
            )
            .height,
        greaterThanOrEqualTo(48),
      );
      expect(
        tester
            .getSize(
              find.widgetWithText(OutlinedButton, 'Açık kaynak lisansları'),
            )
            .height,
        greaterThanOrEqualTo(48),
      );
      expect(
        tester.getSize(find.widgetWithText(TextButton, 'Kapat')).height,
        greaterThanOrEqualTo(48),
      );

      await tester.tap(find.text('Kapat'));
      await tester.pumpAndSettle();
      expect(find.text('Sürüm 1.0.0'), findsNothing);
    },
  );

  testWidgets('Bağlantıyı kopyala panoya URL yazar ve SnackBar gösterir', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp());

    await tester.tap(find.byType(AboutTile));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bağlantıyı kopyala'));
    await tester.pumpAndSettle();

    expect(copiedText, 'https://cemilcanoz.github.io/tupte-sen/');
    final clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
    expect(clipboardData?.text, AboutTile.privacyPolicyUrl);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(
      find.text('Gizlilik bağlantısı panoya kopyalandı.'),
      findsOneWidget,
    );
  });

  testWidgets('Açık kaynak lisansları sayfası açılır ve ses lisansını içerir', (
    tester,
  ) async {
    registerExtraLicenses();
    registerExtraLicenses();

    final entries = await LicenseRegistry.licenses
        .where((e) => e.packages.contains('tupte_sen (oyun sesleri)'))
        .toList();
    expect(entries, hasLength(1));

    await tester.pumpWidget(buildTestApp());
    await tester.tap(find.byType(AboutTile));
    await tester.pumpAndSettle();

    final licenseButton = find.widgetWithText(
      OutlinedButton,
      'Açık kaynak lisansları',
    );
    await tester.ensureVisible(licenseButton);
    await tester.pumpAndSettle();

    await tester.tap(licenseButton);
    await tester.pumpAndSettle();

    expect(find.byType(LicensePage), findsOneWidget);
    expect(find.text('Tüpte Sen'), findsOneWidget);
    expect(find.text('1.0.0'), findsOneWidget);
    expect(find.text('tupte_sen (oyun sesleri)'), findsOneWidget);
  });

  testWidgets('disableAnimations açıkken diyalog animasyonsuz açılır', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp(disableAnimations: true));

    await tester.tap(find.byType(AboutTile));
    await tester.pump();

    expect(find.text('Sürüm 1.0.0'), findsOneWidget);
  });
}
