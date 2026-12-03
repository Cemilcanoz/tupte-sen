// Issue #36. Geçerli hamle kalmayınca tahtanın altında çıkan nazik uyarı şeridi.
// GameScreen yalnız `bottomNavigationBar: StuckBanner(...)` ile yerleştirir.
import 'package:flutter/material.dart';

class StuckBanner extends StatelessWidget {
  const StuckBanner({
    super.key,
    required this.visible,
    required this.onRestart,
    this.onUndo,
  });

  /// Şerit görünsün mü (ör. `!engine.hasAnyMove && !won`).
  final bool visible;

  /// null ise "Geri al" kapalı görünür (geçmiş yok).
  final VoidCallback? onUndo;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return AnimatedSize(
      duration:
          disableAnimations ? Duration.zero : const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      child: !visible
          ? const SizedBox(width: double.infinity)
          : Material(
              key: const ValueKey('stuck-banner'),
              color: scheme.secondaryContainer,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: scheme.onSecondaryContainer,
                          ),
                          const SizedBox(width: 12),
                          Flexible(
                            child: Text(
                              'Hamle kalmadı — geri al ya da yeniden başla',
                              style:
                                  TextStyle(color: scheme.onSecondaryContainer),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextButton(
                            style: TextButton.styleFrom(
                              minimumSize: const Size(48, 48),
                            ),
                            onPressed: onUndo,
                            child: const Text('Geri al'),
                          ),
                          TextButton(
                            style: TextButton.styleFrom(
                              minimumSize: const Size(48, 48),
                            ),
                            onPressed: onRestart,
                            child: const Text('Baştan'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
