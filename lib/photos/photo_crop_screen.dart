// Fotoğraftan yuvarlak top şablonu çıkarma (Cemil'in isteği, 11 Aralık 2026).
// Kullanıcı fotoğrafı sürükleyip yakınlaştırır; dairenin içi kare olarak kırpılıp kaydedilir.
// Kırpma tamamen cihazda yapılır (dart:ui), ek paket ve izin yok.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/ball_skin.dart';
import 'photo_service.dart';

/// [paths] içindeki fotoğrafları sırayla yerleştirtir. Bitince güncel foto yollarını döner.
class PhotoCropScreen extends StatefulWidget {
  const PhotoCropScreen({super.key, required this.paths, required this.photoService});

  final List<String> paths;
  final PhotoService photoService;

  @override
  State<PhotoCropScreen> createState() => _PhotoCropScreenState();
}

class _PhotoCropScreenState extends State<PhotoCropScreen> {
  final _controller = TransformationController();
  int _index = 0;
  ui.Image? _image;
  Size _display = Size.zero;
  double _viewport = 0;
  bool _saving = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    _image?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _image = null;
      _failed = false;
    });
    try {
      final bytes = await File(widget.paths[_index]).readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      if (!mounted) return;
      _image?.dispose();
      setState(() {
        _image = frame.image;
        _resetTransform();
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  /// Fotoğraf daireyi tam kaplasın ve ortadan başlasın.
  void _resetTransform() {
    final img = _image;
    if (img == null || _viewport <= 0) return;
    final cover = _viewport / math.min(img.width, img.height);
    _display = Size(img.width * cover, img.height * cover);
    _controller.value = Matrix4.translationValues(
      -(_display.width - _viewport) / 2,
      -(_display.height - _viewport) / 2,
      0,
    );
  }

  Future<Uint8List> _cropPng() async {
    final img = _image!;
    final m = _controller.value;
    final scale = m.getMaxScaleOnAxis();
    final tx = m.storage[12];
    final ty = m.storage[13];
    final toImage = img.width / _display.width;
    final src = Rect.fromLTWH(
      (-tx / scale) * toImage,
      (-ty / scale) * toImage,
      (_viewport / scale) * toImage,
      (_viewport / scale) * toImage,
    );
    final out = math.min(512, src.width.round()).clamp(64, 512).toDouble();
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawImageRect(
      img,
      src,
      Rect.fromLTWH(0, 0, out, out),
      Paint()..filterQuality = FilterQuality.high,
    );
    final cropped = await recorder.endRecording().toImage(out.toInt(), out.toInt());
    final data = await cropped.toByteData(format: ui.ImageByteFormat.png);
    cropped.dispose();
    return data!.buffer.asUint8List();
  }

  Future<void> _next({required bool save}) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      if (save && _image != null) {
        final png = await _cropPng();
        await widget.photoService.replaceWithCropped(widget.paths[_index], png);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          const SnackBar(content: Text('Fotoğraf kırpılamadı, olduğu gibi bırakıldı.')),
        );
      }
    }
    if (!mounted) return;
    if (_index + 1 >= widget.paths.length) {
      final updated = await widget.photoService.savedPhotos();
      if (mounted) Navigator.pop(context, updated);
      return;
    }
    setState(() {
      _index++;
      _saving = false;
    });
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final total = widget.paths.length;
    final last = _index + 1 >= total;
    final ring = ColorSkin.palette[_index % ColorSkin.palette.length];

    return Scaffold(
      appBar: AppBar(
        title: Text(total > 1 ? 'Topu yerleştir (${_index + 1}/$total)' : 'Topu yerleştir'),
      ),
      body: SafeArea(
        child: LayoutBuilder(builder: (context, c) {
          final size = math.min(c.maxWidth - 48, 340.0);
          if (size != _viewport) {
            _viewport = size;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) setState(_resetTransform);
            });
          }
          final img = _image;
          return Column(
            children: [
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'Fotoğrafı sürükle, iki parmakla yakınlaştır. Dairenin içi top olur.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: size,
                height: size,
                child: _failed
                    ? Center(child: Text('Fotoğraf açılamadı', style: TextStyle(color: scheme.error)))
                    : img == null || _display == Size.zero
                        ? Center(child: Icon(Icons.image_outlined, size: 48, color: scheme.outline))
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Stack(
                              children: [
                                InteractiveViewer(
                                  key: ValueKey('crop-$_index'),
                                  transformationController: _controller,
                                  constrained: false,
                                  minScale: 1,
                                  maxScale: 5,
                                  boundaryMargin: EdgeInsets.zero,
                                  child: SizedBox(
                                    width: _display.width,
                                    height: _display.height,
                                    child: RawImage(image: img, fit: BoxFit.fill),
                                  ),
                                ),
                                IgnorePointer(
                                  child: CustomPaint(
                                    size: Size(size, size),
                                    painter: _CircleMaskPainter(ring),
                                  ),
                                ),
                              ],
                            ),
                          ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(minimumSize: const Size(48, 52)),
                        onPressed: _saving ? null : () => _next(save: false),
                        child: const Text('Ortadan kırp'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(minimumSize: const Size(48, 52)),
                        onPressed: _saving || img == null ? null : () => _next(save: true),
                        child: Text(last ? 'Bitti' : 'Kaydet, sonraki'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

/// Dairenin dışını karartır, daireye top rengiyle ince bir halka çizer.
class _CircleMaskPainter extends CustomPainter {
  const _CircleMaskPainter(this.ring);

  final Color ring;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final circle = Rect.fromCircle(center: rect.center, radius: size.width / 2 - 2);
    canvas.drawPath(
      Path.combine(PathOperation.difference, Path()..addRect(rect), Path()..addOval(circle)),
      Paint()..color = const Color(0x99000000),
    );
    canvas.drawOval(
      circle,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = ring,
    );
  }

  @override
  bool shouldRepaint(_CircleMaskPainter old) => old.ring != ring;
}
