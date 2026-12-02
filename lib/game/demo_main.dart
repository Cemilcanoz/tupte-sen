// Sahibi: Serdar (Issue #2). Yalnız deneme için: seviye üretici (Samet) bitmeden tahtayı telefonda/emülatörde oynatır.
//   flutter run -t lib/game/demo_main.dart
// Uygulamanın asıl giriş noktası lib/main.dart'tır; bu dosya release'e girmez.
import 'package:flutter/material.dart';
import '../core/models.dart';
import 'game_screen.dart';

const _demoLevels = <Level>[
  Level(number: 1, tubes: [[0, 1, 0, 1], [1, 0, 1, 0], [], []]),
  Level(number: 2, tubes: [[0, 1, 2, 0], [2, 0, 1, 1], [1, 2, 0, 2], [], []]),
  Level(number: 3, tubes: [[3, 1, 2, 0], [0, 3, 1, 2], [2, 0, 3, 1], [1, 2, 0, 3], [], []]),
];

void main() => runApp(const MaterialApp(
      title: 'Tüpte Sen · tahta denemesi',
      debugShowCheckedModeBanner: false,
      home: _DemoHome(),
    ));

class _DemoHome extends StatefulWidget {
  const _DemoHome();

  @override
  State<_DemoHome> createState() => _DemoHomeState();
}

class _DemoHomeState extends State<_DemoHome> {
  final _done = <int>{};

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Tahta denemesi')),
        body: ListView(
          children: [
            for (final l in _demoLevels)
              ListTile(
                title: Text('Seviye ${l.number}'),
                trailing: _done.contains(l.number) ? const Icon(Icons.check) : null,
                onTap: () async {
                  final won = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(builder: (_) => GameScreen(level: l)),
                  );
                  if (won == true) setState(() => _done.add(l.number));
                },
              ),
          ],
        ),
      );
}
