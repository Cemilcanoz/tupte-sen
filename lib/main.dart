import 'package:flutter/material.dart';
import 'app.dart';
import 'core/app_theme.dart';
import 'core/haptics.dart';
import 'core/sounds.dart';
import 'settings/about_tile.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppTheme.load();
  // #40: ses/titreşim tercihi Ayarlar açılmadan da geçerli olsun; ses lisansı lisans sayfasına.
  await Sounds.instance.load();
  await Haptics.instance.load();
  registerExtraLicenses();
  runApp(const TupteSenApp());
}
