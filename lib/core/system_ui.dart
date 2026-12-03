// Sahibi: Serdar (Issue #38). Android 15+ (targetSdk 35+) kenardan kenara çizer:
// durum ve gezinme çubukları şeffaf, ikonları temaya göre açık/koyu.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SystemUi {
  SystemUi._();

  /// main.dart'ta runApp'ten önce: yalnız dikey ekran + kenardan kenara.
  static Future<void> init() async {
    await SystemChrome.setPreferredOrientations(const [DeviceOrientation.portraitUp]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }

  /// Temanın parlaklığına göre çubuk stili. AppBar olan ekranlarda AppBar kendi stilini verir;
  /// bu, AppBar'sız ekranlar (açılış rehberi, kazanma katmanı) için tabandır.
  static SystemUiOverlayStyle styleFor(Brightness b) {
    final dark = b == Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      statusBarBrightness: b, // iOS; Android'de etkisiz
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: dark ? Brightness.light : Brightness.dark,
      systemNavigationBarContrastEnforced: false,
    );
  }

  /// MaterialApp.builder için: tüm uygulamayı temaya uygun çubuk stiliyle sarar.
  static Widget wrap(BuildContext context, Widget? child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: styleFor(Theme.of(context).brightness),
        child: child ?? const SizedBox.shrink(),
      );
}
