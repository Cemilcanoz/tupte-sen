// Issue #17. Ayarlar ekranındaki "Titreşim" anahtarı (#40'ta SettingsScreen'e bağlanır).
import 'package:flutter/material.dart';
import '../core/haptics.dart';

class HapticsSwitch extends StatefulWidget {
  const HapticsSwitch({super.key});

  @override
  State<HapticsSwitch> createState() => _HapticsSwitchState();
}

class _HapticsSwitchState extends State<HapticsSwitch> {
  @override
  void initState() {
    super.initState();
    Haptics.instance.load();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ValueListenableBuilder<bool>(
      valueListenable: Haptics.instance.listenable,
      builder: (context, isOn, _) => SwitchListTile(
        title: Text(
          'Titreşim',
          style: textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface),
        ),
        subtitle: Text(
          'Dokunuşlarda hafif geri bildirim',
          style: textTheme.bodyMedium
              ?.copyWith(color: colorScheme.onSurfaceVariant),
        ),
        value: isOn,
        onChanged: Haptics.instance.setOn,
      ),
    );
  }
}
