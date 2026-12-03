// Issue #36. Geçerli hamle kalmayınca tahtanın altında çıkan nazik uyarı şeridi.
// GameScreen yalnız `bottomNavigationBar: StuckBanner(...)` ile yerleştirir.
import 'package:flutter/material.dart';
import '../l10n/l10n.dart';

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
    final l10n = context.l10n;
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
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
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: scheme.onSecondaryContainer),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.stuckMessage,
                          style: TextStyle(color: scheme.onSecondaryContainer),
                        ),
                      ),
                      TextButton(onPressed: onUndo, child: Text(l10n.stuckUndo)),
                      TextButton(onPressed: onRestart, child: Text(l10n.stuckRestart)),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
