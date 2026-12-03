// Issue #33. Ayarlar'daki "Gizlilik ve hakkında" yuvası ve ses lisansı kaydı.
// #40 entegrasyon notu:
// - `lib/photos/settings_screen.dart` içindeki `_Slot('Gizlilik ve hakkında')`
//   yerine `const AboutTile()` konacak.
// - `lib/main.dart` içinde `runApp` öncesinde `registerExtraLicenses()` çağrılacak.
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

bool _extraLicensesRegistered = false;

/// Oyun seslerinin (`assets/sounds/*.ogg`) CC0 lisansını [LicenseRegistry]'ye ekler.
/// Birden çok kez çağrılırsa yinelenmez; #40'ta `main.dart` içinde çağrılacak.
void registerExtraLicenses() {
  if (_extraLicensesRegistered) return;
  _extraLicensesRegistered = true;
  LicenseRegistry.addLicense(() async* {
    yield const LicenseEntryWithLineBreaks(
      <String>['tupte_sen (oyun sesleri)'],
      'Oyun ses efektleri (assets/sounds/*.ogg) kod ile sentezlenmiştir '
      '(ffmpeg aevalsrc, 2 Aralık 2026) — dış kaynak yok, telif yok.\n\n'
      'Lisans: CC0 / ekip malı.',
    );
  });
}

/// Ayarlar ekranındaki "Gizlilik ve hakkında" satırı.
class AboutTile extends StatelessWidget {
  const AboutTile({super.key});

  static const String appName = 'Tüpte Sen';
  static const String appVersion = '1.0.0';
  static const String privacyPolicyUrl =
      'https://cemilcanoz.github.io/tupte-sen/';

  @override
  Widget build(BuildContext context) {
    return ListTile(
      minTileHeight: 56,
      leading: const Icon(Icons.shield_outlined),
      title: const Text('Gizlilik ve hakkında'),
      subtitle: const Text('Gizlilik özeti ve açık kaynak lisansları'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _showAboutDialog(context),
    );
  }

  Future<void> _showAboutDialog(BuildContext context) {
    registerExtraLicenses();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final scrimColor = Theme.of(
      context,
    ).colorScheme.scrim.withValues(alpha: 0.54);
    final capturedThemes = InheritedTheme.capture(
      from: context,
      to: Navigator.of(context, rootNavigator: true).context,
    );

    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: scrimColor,
      transitionDuration:
          disableAnimations ? Duration.zero : const Duration(milliseconds: 220),
      pageBuilder: (dialogContext, _, __) => capturedThemes.wrap(
        _AboutPrivacyDialog(
          messenger: messenger,
          disableAnimations: disableAnimations,
        ),
      ),
      transitionBuilder: (dialogContext, animation, _, child) {
        if (disableAnimations) return child;
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(opacity: curved, child: child);
      },
    );
  }
}

class _AboutPrivacyDialog extends StatelessWidget {
  const _AboutPrivacyDialog({
    required this.messenger,
    required this.disableAnimations,
  });

  final ScaffoldMessengerState? messenger;
  final bool disableAnimations;

  Future<void> _copyPrivacyUrl() async {
    await Clipboard.setData(
      const ClipboardData(text: AboutTile.privacyPolicyUrl),
    );
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Gizlilik bağlantısı panoya kopyalandı.'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 3),
        ),
        snackBarAnimationStyle: disableAnimations
            ? AnimationStyle.noAnimation
            : const AnimationStyle(
                duration: Duration(milliseconds: 220),
                reverseDuration: Duration(milliseconds: 180),
              ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      title: Row(
        children: [
          Icon(Icons.shield_outlined, color: colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(AboutTile.appName, style: textTheme.titleLarge),
                Text(
                  'Sürüm ${AboutTile.appVersion}',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '• Veri toplamıyoruz; kişisel bilgi veya kullanım istatistiği saklanmaz ve paylaşılmaz.\n'
              '• İnternet, reklam, analitik ve hesap yoktur; oyun ilerlemeniz yalnız cihazınızda kalır.\n'
              '• Fotoğraflar cihazdan çıkmaz; sistem seçicisiyle alınır, yalnız uygulama klasöründe tutulur ve ayarlardan silinebilir.',
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.55,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Gizlilik politikası',
                    style: textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  SelectableText(
                    AboutTile.privacyPolicyUrl,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            FilledButton.tonalIcon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: _copyPrivacyUrl,
              icon: const Icon(Icons.copy_outlined, size: 18),
              label: const Text('Bağlantıyı kopyala'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () {
                registerExtraLicenses();
                showLicensePage(
                  context: context,
                  applicationName: AboutTile.appName,
                  applicationVersion: AboutTile.appVersion,
                );
              },
              icon: const Icon(Icons.description_outlined, size: 18),
              label: const Text('Açık kaynak lisansları'),
            ),
            const SizedBox(height: 10),
            Text(
              'Sesler: Kod ile sentezlendi (ffmpeg aevalsrc) — dış kaynak yok, lisans CC0 / ekip malı.',
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(
            minimumSize: const Size(64, 48),
            tapTargetSize: MaterialTapTargetSize.padded,
          ),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Kapat'),
        ),
      ],
    );
  }
}
