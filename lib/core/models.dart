// ORTAK SÖZLEŞME — değiştirmeden önce ekip grubuna yaz, orkestratör (Cemil) onaylar.

/// Bir topun kimliği (0..n-1). Ekranda renk mi foto mu görüneceğine BallSkin karar verir.
typedef ColorId = int;

/// Bir seviye. Her tüp alttan üste doğru top listesidir.
class Level {
  final int number;
  final int tubeCapacity; // varsayılan 4
  final List<List<ColorId>> tubes;

  const Level({required this.number, required this.tubes, this.tubeCapacity = 4});

  int get colorCount => tubes.expand((t) => t).toSet().length;
}

/// Bir hamle: [from] tüpünden [to] tüpüne [count] top taşındı (geri alma için).
class Move {
  final int from;
  final int to;
  final int count;
  const Move(this.from, this.to, this.count);
}
