// Issue #10. Ayarlar'daki "Ses" yuvası; ekrana yerleşimi #40'ta bağlanır.
import 'package:flutter/material.dart';
import '../core/sounds.dart';
import '../l10n/l10n.dart';

class SoundSwitch extends StatefulWidget {
  const SoundSwitch({super.key});

  @override
  State<SoundSwitch> createState() => _SoundSwitchState();
}

class _SoundSwitchState extends State<SoundSwitch> {
  @override
  void initState() {
    super.initState();
    Sounds.instance.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ValueListenableBuilder<bool>(
      valueListenable: Sounds.instance.enabled,
      builder: (context, isOn, _) => SwitchListTile(
        title: Text(l10n.soundTitle),
        subtitle: Text(l10n.soundSubtitle),
        value: isOn,
        onChanged: Sounds.instance.setOn,
      ),
    );
  }
}
