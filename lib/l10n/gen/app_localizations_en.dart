// coverage:ignore-file

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Tüpte Sen';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingStart => 'Start';

  @override
  String onboardingPageIndicator(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get onboardingCard1Title => 'Tap to pick';

  @override
  String get onboardingCard1Subtitle => 'Tap a tube to pick up its top ball.';

  @override
  String get onboardingCard2Title => 'Drop into another tube';

  @override
  String get onboardingCard2Subtitle =>
      'Place it on a matching ball or into an empty tube.';

  @override
  String get onboardingCard3Title => 'Play with your own photos';

  @override
  String get onboardingCard3Subtitle =>
      'Use your own photos instead of colored balls; your photos stay strictly on your device.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get photoModeTitle => '📸 Play with your own photos';

  @override
  String get photoModeSubtitle => 'Use your own photos as balls';

  @override
  String levelLabel(int number) {
    return 'Level $number';
  }

  @override
  String lockedLevelLabel(int number) {
    return 'Locked level $number';
  }

  @override
  String get undoTooltip => 'Undo';

  @override
  String get restartTooltip => 'Restart';

  @override
  String get stuckMessage => 'No moves left — undo or restart';

  @override
  String get stuckUndo => 'Undo';

  @override
  String get stuckRestart => 'Restart';

  @override
  String get winTitle => 'Great!';

  @override
  String winStarsSemantics(int stars) {
    return '$stars of 3 stars';
  }

  @override
  String winMoves(int count) {
    return '$count moves';
  }

  @override
  String get winNextLevel => 'Next level';

  @override
  String get winReplay => 'Play again';

  @override
  String get settingsPhotoSlot => 'Photo mode';

  @override
  String get settingsComingSoon => 'coming soon';

  @override
  String get themeTitle => 'Theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get soundTitle => 'Sound';

  @override
  String get soundSubtitle => 'Move sound effects';

  @override
  String get hapticsTitle => 'Haptics';

  @override
  String get hapticsSubtitle => 'Subtle tactile feedback on taps';

  @override
  String get aboutTitle => 'Privacy & about';

  @override
  String get aboutSubtitle => 'Privacy summary and open-source licenses';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutPrivacyBullets =>
      '• We collect no data; no personal information or usage statistics are stored or shared.\n• No internet, no ads, no analytics, no accounts; your game progress stays on your device only.\n• Photos never leave your device; they are picked via the system picker, stored only in app storage, and can be deleted anytime in settings.';

  @override
  String get aboutPrivacyPolicyLabel => 'Privacy policy';

  @override
  String get aboutCopyLink => 'Copy link';

  @override
  String get aboutLinkCopied => 'Privacy link copied to clipboard.';

  @override
  String get aboutLicenses => 'Open-source licenses';

  @override
  String get aboutSoundLicense =>
      'Sounds: Synthesized in code (ffmpeg aevalsrc) — no external assets, license CC0 / team-owned.';

  @override
  String get closeButton => 'Close';
}
