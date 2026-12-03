// Issue #10. Ayarlar'daki "Ses" yuvası; ekrana yerleşimi #40'ta bağlanır.
import 'package:flutter/material.dart';
import '../core/sounds.dart';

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
    return ValueListenableBuilder<bool>(
      valueListenable: Sounds.instance.enabled,
      builder: (context, isOn, _) => SwitchListTile(
        title: const Text('Ses'),
        subtitle: const Text('Hamle sesleri'),
        value: isOn,
        onChanged: Sounds.instance.setOn,
      ),
    );
  }
}
