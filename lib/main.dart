import 'package:flutter/material.dart';
import 'app.dart';
import 'core/app_theme.dart';
import 'core/haptics.dart';
import 'core/sounds.dart';
import 'core/system_ui.dart';
import 'settings/about_tile.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // #38: yalnız dikey + Android 15 kenardan kenara.
  await SystemUi.init();
  await AppTheme.load();
  // #40: ses/titreşim tercihi Ayarlar açılmadan da geçerli olsun; ses lisansı lisans sayfasına.
  // Tercih okunamazsa varsayılanla (açık) devam: açılış asla takılmasın.
  try {
    await Sounds.instance.load();
    await Haptics.instance.load();
  } catch (_) {
    // Varsayılanlar (ses ve titreşim açık) geçerli kalır.
  }
  registerExtraLicenses();
  runApp(const TupteSenApp());
}
