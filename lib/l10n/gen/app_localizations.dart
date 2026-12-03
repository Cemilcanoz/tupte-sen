// coverage:ignore-file
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr')
  ];

  /// No description provided for @appTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tüpte Sen'**
  String get appTitle;

  /// No description provided for @onboardingSkip.
  ///
  /// In tr, this message translates to:
  /// **'Atla'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In tr, this message translates to:
  /// **'İleri'**
  String get onboardingNext;

  /// No description provided for @onboardingStart.
  ///
  /// In tr, this message translates to:
  /// **'Başla'**
  String get onboardingStart;

  /// No description provided for @onboardingPageIndicator.
  ///
  /// In tr, this message translates to:
  /// **'Sayfa {current} / {total}'**
  String onboardingPageIndicator(int current, int total);

  /// No description provided for @onboardingCard1Title.
  ///
  /// In tr, this message translates to:
  /// **'Dokun, seç'**
  String get onboardingCard1Title;

  /// No description provided for @onboardingCard1Subtitle.
  ///
  /// In tr, this message translates to:
  /// **'Bir tüpe dokunup en üstteki topu seç.'**
  String get onboardingCard1Subtitle;

  /// No description provided for @onboardingCard2Title.
  ///
  /// In tr, this message translates to:
  /// **'Başka tüpe bırak'**
  String get onboardingCard2Title;

  /// No description provided for @onboardingCard2Subtitle.
  ///
  /// In tr, this message translates to:
  /// **'Aynı renkli topun üstüne ya da boş tüpe bırak.'**
  String get onboardingCard2Subtitle;

  /// No description provided for @onboardingCard3Title.
  ///
  /// In tr, this message translates to:
  /// **'Kendi fotoğraflarınla oyna'**
  String get onboardingCard3Title;

  /// No description provided for @onboardingCard3Subtitle.
  ///
  /// In tr, this message translates to:
  /// **'Toplar senin fotoğrafların olabilir; fotoğraflar yalnızca cihazında kalır, telefondan çıkmaz.'**
  String get onboardingCard3Subtitle;

  /// No description provided for @settingsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get settingsTitle;

  /// No description provided for @photoModeTitle.
  ///
  /// In tr, this message translates to:
  /// **'📸 Kendi fotoğraflarınla oyna'**
  String get photoModeTitle;

  /// No description provided for @photoModeSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Toplar senin fotoğrafların olsun'**
  String get photoModeSubtitle;

  /// No description provided for @levelLabel.
  ///
  /// In tr, this message translates to:
  /// **'Seviye {number}'**
  String levelLabel(int number);

  /// No description provided for @lockedLevelLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kilitli seviye {number}'**
  String lockedLevelLabel(int number);

  /// No description provided for @undoTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Geri al'**
  String get undoTooltip;

  /// No description provided for @restartTooltip.
  ///
  /// In tr, this message translates to:
  /// **'Yeniden başlat'**
  String get restartTooltip;

  /// No description provided for @stuckMessage.
  ///
  /// In tr, this message translates to:
  /// **'Hamle kalmadı — geri al ya da yeniden başla'**
  String get stuckMessage;

  /// No description provided for @stuckUndo.
  ///
  /// In tr, this message translates to:
  /// **'Geri al'**
  String get stuckUndo;

  /// No description provided for @stuckRestart.
  ///
  /// In tr, this message translates to:
  /// **'Baştan'**
  String get stuckRestart;

  /// No description provided for @winTitle.
  ///
  /// In tr, this message translates to:
  /// **'Harika!'**
  String get winTitle;

  /// No description provided for @winStarsSemantics.
  ///
  /// In tr, this message translates to:
  /// **'{stars} / 3 yıldız'**
  String winStarsSemantics(int stars);

  /// No description provided for @winMoves.
  ///
  /// In tr, this message translates to:
  /// **'{count} hamle'**
  String winMoves(int count);

  /// No description provided for @winNextLevel.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki seviye'**
  String get winNextLevel;

  /// No description provided for @winReplay.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar oyna'**
  String get winReplay;

  /// No description provided for @settingsPhotoSlot.
  ///
  /// In tr, this message translates to:
  /// **'Foto modu'**
  String get settingsPhotoSlot;

  /// No description provided for @settingsComingSoon.
  ///
  /// In tr, this message translates to:
  /// **'yakında'**
  String get settingsComingSoon;

  /// No description provided for @themeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tema'**
  String get themeTitle;

  /// No description provided for @themeLight.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In tr, this message translates to:
  /// **'Koyu'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In tr, this message translates to:
  /// **'Sistem'**
  String get themeSystem;

  /// No description provided for @soundTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ses'**
  String get soundTitle;

  /// No description provided for @soundSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Hamle sesleri'**
  String get soundSubtitle;

  /// No description provided for @hapticsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Titreşim'**
  String get hapticsTitle;

  /// No description provided for @hapticsSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Dokunuşlarda hafif geri bildirim'**
  String get hapticsSubtitle;

  /// No description provided for @aboutTitle.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik ve hakkında'**
  String get aboutTitle;

  /// No description provided for @aboutSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik özeti ve açık kaynak lisansları'**
  String get aboutSubtitle;

  /// No description provided for @aboutVersion.
  ///
  /// In tr, this message translates to:
  /// **'Sürüm {version}'**
  String aboutVersion(String version);

  /// No description provided for @aboutPrivacyBullets.
  ///
  /// In tr, this message translates to:
  /// **'• Veri toplamıyoruz; kişisel bilgi veya kullanım istatistiği saklanmaz ve paylaşılmaz.\n• İnternet, reklam, analitik ve hesap yoktur; oyun ilerlemeniz yalnız cihazınızda kalır.\n• Fotoğraflar cihazdan çıkmaz; sistem seçicisiyle alınır, yalnız uygulama klasöründe tutulur ve ayarlardan silinebilir.'**
  String get aboutPrivacyBullets;

  /// No description provided for @aboutPrivacyPolicyLabel.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik politikası'**
  String get aboutPrivacyPolicyLabel;

  /// No description provided for @aboutCopyLink.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantıyı kopyala'**
  String get aboutCopyLink;

  /// No description provided for @aboutLinkCopied.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik bağlantısı panoya kopyalandı.'**
  String get aboutLinkCopied;

  /// No description provided for @aboutLicenses.
  ///
  /// In tr, this message translates to:
  /// **'Açık kaynak lisansları'**
  String get aboutLicenses;

  /// No description provided for @aboutSoundLicense.
  ///
  /// In tr, this message translates to:
  /// **'Sesler: Kod ile sentezlendi (ffmpeg aevalsrc) — dış kaynak yok, lisans CC0 / ekip malı.'**
  String get aboutSoundLicense;

  /// No description provided for @closeButton.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get closeButton;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
