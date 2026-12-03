// Sahibi: Samet. Ana ekran: foto modu kartı, seviye ızgarası, kilitli/açık durumları ve ayarlar.
import 'package:flutter/material.dart';

import '../game/game_screen.dart';
import '../photos/photo_service.dart';
import '../photos/settings_screen.dart';
import 'level_generator.dart';
import 'level_progress.dart';

class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({super.key});

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  static const int _lockedPreviewCount = 30;

  final _generator = LevelGenerator();
  final _progress = LevelProgress();
  final _photoService = PhotoService();

  int _highestUnlocked = 1;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final highest = await _progress.highestUnlocked();
    if (!mounted) return;
    setState(() => _highestUnlocked = highest);
  }

  Future<void> _openSettings() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
  }

  /// Seviyeyi açar; kazanma ekranında "Sonraki seviye" seçilirse (#40) bir sonrakini açar.
  Future<void> _openLevel(int n) async {
    if (_busy) return;
    _busy = true;
    try {
      var current = n;
      while (true) {
        final number = current;
        Future<void>? solvedWrite;
        final lvl = _generator.generate(number);
        final skin = await _photoService.activeSkin();
        if (!mounted) return;
        final won = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (_) => GameScreen(
              level: lvl,
              skin: skin,
              // Çözülünce hemen kaydet: oyuncu geri tuşuyla çıksa da kilit açılır.
              onSolved: () => solvedWrite = _progress.markCompleted(number),
            ),
          ),
        );
        // Kazanınca başlayan kaydın bitmesini bekle (geri tuşuyla çıkılsa da).
        if (solvedWrite != null) await solvedWrite;
        if (won == true) await _progress.markCompleted(number);
        final highest = await _progress.highestUnlocked();
        if (!mounted) return;
        setState(() => _highestUnlocked = highest);
        if (won != true) break;
        current = number + 1;
      }
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final totalShown = _highestUnlocked + _lockedPreviewCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tüpte Sen'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Ayarlar',
            onPressed: _openSettings,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: _PhotoModeCard(onTap: _openSettings),
            ),
            // En yüksek açık seviyeden devam düğmesi (#39).
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const ValueKey('continue-button'),
                  style: FilledButton.styleFrom(
                    backgroundColor: scheme.primary,
                    foregroundColor: scheme.onPrimary,
                    minimumSize: const Size.fromHeight(52),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    textStyle: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onPressed: () => _openLevel(_highestUnlocked),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.play_arrow),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Devam: Seviye $_highestUnlocked',
                          semanticsLabel:
                              'Devam: Seviye $_highestUnlocked, kaldığın yerden oyna',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 76,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                ),
                itemCount: totalShown,
                itemBuilder: (context, index) {
                  final levelNumber = index + 1;
                  final isUnlocked = levelNumber <= _highestUnlocked;
                  final isCurrent = levelNumber == _highestUnlocked;
                  return _LevelTile(
                    key: ValueKey('level-$levelNumber'),
                    levelNumber: levelNumber,
                    isUnlocked: isUnlocked,
                    isCurrent: isCurrent,
                    onTap: isUnlocked ? () => _openLevel(levelNumber) : null,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoModeCard extends StatelessWidget {
  const _PhotoModeCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Material(
      color: scheme.primaryContainer,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '📸 Kendi fotoğraflarınla oyna',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Toplar senin fotoğrafların olsun',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color:
                              scheme.onPrimaryContainer.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.chevron_right, color: scheme.onPrimaryContainer),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LevelTile extends StatelessWidget {
  const _LevelTile({
    super.key,
    required this.levelNumber,
    required this.isUnlocked,
    required this.isCurrent,
    required this.onTap,
  });

  final int levelNumber;
  final bool isUnlocked;
  final bool isCurrent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final Color bgColor;
    final Color fgColor;
    if (!isUnlocked) {
      bgColor = scheme.onSurface.withValues(alpha: 0.06);
      fgColor = scheme.onSurface.withValues(alpha: 0.38);
    } else if (isCurrent) {
      bgColor = scheme.primaryContainer;
      fgColor = scheme.onPrimaryContainer;
    } else {
      bgColor = scheme.secondaryContainer;
      fgColor = scheme.onSecondaryContainer;
    }

    return Semantics(
      button: isUnlocked,
      enabled: isUnlocked,
      label: !isUnlocked
          ? 'Kilitli seviye $levelNumber'
          : isCurrent
              ? 'Seviye $levelNumber, sıradaki'
              : 'Seviye $levelNumber',
      child: Material(
        color: bgColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: isCurrent
              ? BorderSide(color: scheme.primary, width: 2)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            child: ExcludeSemantics(
              child: Center(
                child: isUnlocked
                    ? Text(
                        '$levelNumber',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: fgColor,
                          fontWeight:
                              isCurrent ? FontWeight.w700 : FontWeight.w500,
                        ),
                      )
                    : Icon(Icons.lock_outline, size: 20, color: fgColor),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
