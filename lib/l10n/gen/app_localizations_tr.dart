// coverage:ignore-file

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Tüpte Sen';

  @override
  String get onboardingSkip => 'Atla';

  @override
  String get onboardingNext => 'İleri';

  @override
  String get onboardingStart => 'Başla';

  @override
  String onboardingPageIndicator(int current, int total) {
    return 'Sayfa $current / $total';
  }

  @override
  String get onboardingCard1Title => 'Dokun, seç';

  @override
  String get onboardingCard1Subtitle => 'Bir tüpe dokunup en üstteki topu seç.';

  @override
  String get onboardingCard2Title => 'Başka tüpe bırak';

  @override
  String get onboardingCard2Subtitle =>
      'Aynı renkli topun üstüne ya da boş tüpe bırak.';

  @override
  String get onboardingCard3Title => 'Kendi fotoğraflarınla oyna';

  @override
  String get onboardingCard3Subtitle =>
      'Toplar senin fotoğrafların olabilir; fotoğraflar yalnızca cihazında kalır, telefondan çıkmaz.';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get photoModeTitle => '📸 Kendi fotoğraflarınla oyna';

  @override
  String get photoModeSubtitle => 'Toplar senin fotoğrafların olsun';

  @override
  String levelLabel(int number) {
    return 'Seviye $number';
  }

  @override
  String lockedLevelLabel(int number) {
    return 'Kilitli seviye $number';
  }

  @override
  String get undoTooltip => 'Geri al';

  @override
  String get restartTooltip => 'Yeniden başlat';

  @override
  String get stuckMessage => 'Hamle kalmadı — geri al ya da yeniden başla';

  @override
  String get stuckUndo => 'Geri al';

  @override
  String get stuckRestart => 'Baştan';

  @override
  String get winTitle => 'Harika!';

  @override
  String winStarsSemantics(int stars) {
    return '$stars / 3 yıldız';
  }

  @override
  String winMoves(int count) {
    return '$count hamle';
  }

  @override
  String get winNextLevel => 'Sonraki seviye';

  @override
  String get winReplay => 'Tekrar oyna';

  @override
  String get settingsPhotoSlot => 'Foto modu';

  @override
  String get settingsComingSoon => 'yakında';

  @override
  String get themeTitle => 'Tema';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get soundTitle => 'Ses';

  @override
  String get soundSubtitle => 'Hamle sesleri';

  @override
  String get hapticsTitle => 'Titreşim';

  @override
  String get hapticsSubtitle => 'Dokunuşlarda hafif geri bildirim';

  @override
  String get aboutTitle => 'Gizlilik ve hakkında';

  @override
  String get aboutSubtitle => 'Gizlilik özeti ve açık kaynak lisansları';

  @override
  String aboutVersion(String version) {
    return 'Sürüm $version';
  }

  @override
  String get aboutPrivacyBullets =>
      '• Veri toplamıyoruz; kişisel bilgi veya kullanım istatistiği saklanmaz ve paylaşılmaz.\n• İnternet, reklam, analitik ve hesap yoktur; oyun ilerlemeniz yalnız cihazınızda kalır.\n• Fotoğraflar cihazdan çıkmaz; sistem seçicisiyle alınır, yalnız uygulama klasöründe tutulur ve ayarlardan silinebilir.';

  @override
  String get aboutPrivacyPolicyLabel => 'Gizlilik politikası';

  @override
  String get aboutCopyLink => 'Bağlantıyı kopyala';

  @override
  String get aboutLinkCopied => 'Gizlilik bağlantısı panoya kopyalandı.';

  @override
  String get aboutLicenses => 'Açık kaynak lisansları';

  @override
  String get aboutSoundLicense =>
      'Sesler: Kod ile sentezlendi (ffmpeg aevalsrc) — dış kaynak yok, lisans CC0 / ekip malı.';

  @override
  String get closeButton => 'Kapat';
}
