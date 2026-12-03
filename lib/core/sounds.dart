// Ortak sözleşme. Uygulama: Issue #10 sahibi. Sesler: assets/sounds/README.md
// Ayarlardaki ses aç/kapa (shared_preferences: sound_on, varsayılan true) burada okunur.
import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum GameSound {
  secim('secim'),
  birak('birak'),
  hata('hata'),
  geriAl('geri_al'),
  tupTamam('tup_tamam'),
  kazan('kazan');

  const GameSound(this.file);
  final String file;

  /// audioplayers AssetSource/AudioPool yola kendisi 'assets/' ekler → 'sounds/x.ogg' ver, 'assets/sounds/...' DEĞİL.
  String get assetPath => 'sounds/$file.ogg';
}

class Sounds {
  Sounds._() {
    AudioLogger.logLevel = AudioLogLevel.none;
  }

  static final instance = Sounds._();

  /// Kalıcı tercih anahtarı (varsayılan: true).
  static const prefKey = 'sound_on';

  static final _audioContext = AudioContext(
    android: const AudioContextAndroid(
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.game,
      audioFocus: AndroidAudioFocus.none,
    ),
  );

  /// Arayüzün dinlediği anlık ses açık/kapalı durumu.
  final ValueNotifier<bool> enabled = ValueNotifier<bool>(true);

  final Map<GameSound, AudioPlayer> _players = {};
  final Map<GameSound, Future<AudioPlayer>> _initializing = {};
  Future<void>? _pendingSave;
  Future<void> Function(String assetPath)? _playerOverride;

  /// Testlerde gerçek AudioPlayer yerine çalıcı enjekte etmek için kullanılır.
  @visibleForTesting
  set player(Future<void> Function(String assetPath)? value) {
    _playerOverride = value;
  }

  /// Kayıtlı ses tercihini okur; eklenti yoksa mevcut değer korunur.
  Future<void> load() async {
    final pending = _pendingSave;
    if (pending != null) await pending;
    try {
      final prefs = await SharedPreferences.getInstance();
      enabled.value = prefs.getBool(prefKey) ?? true;
    } on MissingPluginException {
      // Test veya eklentisiz ortamda sessizce geç.
    } on PlatformException {
      // Sessizce geç.
    }
  }

  Future<bool> isOn() async {
    await load();
    return enabled.value;
  }

  Future<void> setOn(bool on) async {
    enabled.value = on;
    final op = _savePref(on);
    _pendingSave = op;
    await op;
    if (identical(_pendingSave, op)) _pendingSave = null;
  }

  Future<void> _savePref(bool on) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(prefKey, on);
    } on MissingPluginException {
      // Test veya eklentisiz ortamda sessizce geç.
    } on PlatformException {
      // Sessizce geç.
    }
  }

  /// Ses kapalıysa hiçbir şey yapmaz. GameScreen yalnız bunu çağırır.
  Future<void> play(GameSound s) async {
    if (!await isOn()) return;
    try {
      final override = _playerOverride;
      if (override != null) {
        await override(s.assetPath);
        return;
      }
      final audioPlayer = await _getOrCreatePlayer(s);
      await audioPlayer.play(
        AssetSource(s.assetPath),
        mode: PlayerMode.lowLatency,
      );
    } catch (_) {
      // Eklenti yoksa veya ses hatası oluşursa oyunu kesmeden sessizce geç.
      _players.remove(s);
    }
  }

  Future<AudioPlayer> _getOrCreatePlayer(GameSound s) async {
    final existing = _players[s];
    if (existing != null) {
      await existing.stop();
      return existing;
    }
    final pending = _initializing[s];
    if (pending != null) {
      final player = await pending;
      await player.stop();
      return player;
    }
    final future = _createPlayer();
    _initializing[s] = future;
    try {
      final created = await future;
      _players[s] = created;
      return created;
    } finally {
      _initializing.remove(s);
    }
  }

  Future<AudioPlayer> _createPlayer() async {
    final player = AudioPlayer()..positionUpdater = null;
    await player.setPlayerMode(PlayerMode.lowLatency);
    await player.setReleaseMode(ReleaseMode.stop);
    await player.setAudioContext(_audioContext);
    return player;
  }

  /// Testler arasında tekil durumu sıfırlar.
  @visibleForTesting
  void resetForTesting() {
    _players.clear();
    _initializing.clear();
    _pendingSave = null;
    enabled.value = true;
    _playerOverride = null;
  }
}
