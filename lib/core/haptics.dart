// Issue #17. Oyun içi dokunsal geri bildirim (haptik) servisi.
// Flutter HapticFeedback kullanır; Android VIBRATE izni gerektirmez.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Haptics {
  Haptics._();

  static final Haptics instance = Haptics._();

  /// Kalıcı tercih anahtarı (varsayılan: true).
  static const String prefKey = 'haptics_on';

  final ValueNotifier<bool> _enabled = ValueNotifier<bool>(true);
  int _version = 0;

  /// Ayar anahtarının durumu anlık dinleyebilmesi için.
  ValueListenable<bool> get listenable => _enabled;

  /// Titreşimin açık olup olmadığı (varsayılan true).
  bool get isOn => _enabled.value;

  /// Kayıtlı tercihi cihazdan yükler.
  Future<void> load() async {
    final v = _version;
    final prefs = await SharedPreferences.getInstance();
    if (v != _version) return;
    _enabled.value = prefs.getBool(prefKey) ?? true;
  }

  /// Titreşim tercihini günceller ve cihazda kalıcı olarak saklar.
  Future<void> setOn(bool on) async {
    final v = ++_version;
    _enabled.value = on;
    final prefs = await SharedPreferences.getInstance();
    if (v != _version) return;
    await prefs.setBool(prefKey, on);
  }

  /// Tüp/top seçiminde hafif seçim tıkı.
  Future<void> select() async {
    if (!isOn) return;
    await HapticFeedback.selectionClick();
  }

  /// Geçersiz hamlede hafif uyarı darbesi.
  Future<void> error() async {
    if (!isOn) return;
    await HapticFeedback.lightImpact();
  }

  /// Seviye tamamlandığında orta şiddette kutlama darbesi.
  Future<void> win() async {
    if (!isOn) return;
    await HapticFeedback.mediumImpact();
  }
}
