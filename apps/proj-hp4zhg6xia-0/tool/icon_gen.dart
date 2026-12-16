import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

class _Palette {
  const _Palette({
    required this.backgroundStart,
    required this.backgroundMid,
    required this.backgroundEnd,
    required this.backgroundGlowA,
    required this.backgroundGlowB,
    required this.plate,
    required this.ink,
    required this.primary,
    required this.teal,
    required this.accent,
    required this.live,
  });

  final int backgroundStart;
  final int backgroundMid;
  final int backgroundEnd;
  final int backgroundGlowA;
  final int backgroundGlowB;
  final int plate;
  final int ink;
  final int primary;
  final int teal;
  final int accent;
  final int live;
}

const _modern = _Palette(
  backgroundStart: 0x0A2A6B,
  backgroundMid: 0x0B4E9C,
  backgroundEnd: 0x0B7C78,
  backgroundGlowA: 0x12488E,
  backgroundGlowB: 0x0C6F73,
  plate: 0xF7FAFF,
  ink: 0x0B2B6B,
  primary: 0x0B5FD1,
  teal: 0x0D8A74,
  accent: 0xFF8A3D,
  live: 0xFF4D5A,
);

const _warm = _Palette(
  backgroundStart: 0x4A1D0F,
  backgroundMid: 0xB23A0B,
  backgroundEnd: 0xE08A00,
  backgroundGlowA: 0x802A0C,
  backgroundGlowB: 0xC96F00,
  plate: 0xFFF9F2,
  ink: 0x3A1608,
  primary: 0xC2410C,
  teal: 0x0F766E,
  accent: 0xFFD166,
  live: 0xFF4D5A,
);

const _dark = _Palette(
  backgroundStart: 0x070B14,
  backgroundMid: 0x101B3A,
  backgroundEnd: 0x0B3B5C,
  backgroundGlowA: 0x14244C,
  backgroundGlowB: 0x0C4868,
  plate: 0xF2F7FF,
  ink: 0x0A1633,
  primary: 0x4D8DFF,
  teal: 0x2DD4BF,
  accent: 0xFFB454,
  live: 0xFF5A6A,
);

_Palette _paletteFor(String name, String style) {
  final normalized = style.toLowerCase();
  if (normalized.contains('warm') ||
      normalized.contains('sunset') ||
      normalized.contains('expressive')) {
    return _warm;
  }
  if (normalized.contains('dark') ||
      normalized.contains('night') ||
      normalized.contains('neon')) {
    return _dark;
  }
  if (normalized.contains('modern') ||
      normalized.contains('material') ||
      normalized.contains('minimal')) {
    return _modern;
  }
  const choices = [_modern, _warm, _dark];
  return choices[name.hashCode.abs() % choices.length];
}

img.ColorRgba8 _c(int rgb) => img.ColorRgba8(
      (rgb >> 16) & 0xFF,
      (rgb >> 8) & 0xFF,
      rgb & 0xFF,
      255,
    );

int _mixRgb(int a, int b, double t) {
  final clamped = t.clamp(0.0, 1.0);
  final ar = (a >> 16) & 0xFF;
  final ag = (a >> 8) & 0xFF;
  final ab = a & 0xFF;
  final br = (b >> 16) & 0xFF;
  final bg = (b >> 8) & 0xFF;
  final bb = b & 0xFF;
  final r = (ar + (br - ar) * clamped).round();
  final g = (ag + (bg - ag) * clamped).round();
  final bl = (ab + (bb - ab) * clamped).round();
  return (r << 16) | (g << 8) | bl;
}

img.Image _renderBackground(_Palette palette) {
  final image = img.Image(width: _size, height: _size, numChannels: 4);
  for (var y = 0; y < _size; y++) {
    for (var x = 0; x < _size; x++) {
      final t = (x + y) / (_size * 2 - 2);
      final rgb = t < 0.5
          ? _mixRgb(palette.backgroundStart, palette.backgroundMid, t * 2)
          : _mixRgb(palette.backgroundMid, palette.backgroundEnd, (t - 0.5) * 2);
      image.setPixelRgba(
        x,
        y,
        (rgb >> 16) & 0xFF,
        (rgb >> 8) & 0xFF,
        rgb & 0xFF,
        255,
      );
    }
  }

  img.fillCircle(
    image,
    x: 900,
    y: 118,
    radius: 348,
    color: _c(palette.backgroundGlowA),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 70,
    y: 980,
    radius: 326,
    color: _c(palette.backgroundGlowB),
    antialias: true,
  );

  img.fillCircle(
    image,
    x: 824,
    y: 208,
    radius: 44,
    color: _c(palette.plate),
    antialias: true,
  );
  img.fillCircle(
    image,
    x: 824,
    y: 208,
    radius: 27,
    color: _c(palette.live),
    antialias: true,
  );

  return image;
}

void _drawSymbol(img.Image canvas, _Palette palette) {
  img.fillRect(
    canvas,
    x1: 262,
    y1: 302,
    x2: 762,
    y2: 722,
    radius: 96,
    color: _c(palette.plate),
  );

  img.fillCircle(
    canvas,
    x: 392,
    y: 430,
    radius: 58,
    color: _c(palette.primary),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 632,
    y: 430,
    radius: 58,
    color: _c(palette.teal),
    antialias: true,
  );

  final liveHalo = _mixRgb(palette.plate, palette.live, 0.24);
  img.fillCircle(
    canvas,
    x: 512,
    y: 430,
    radius: 31,
    color: _c(liveHalo),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: 512,
    y: 430,
    radius: 17,
    color: _c(palette.live),
    antialias: true,
  );

  img.fillRect(
    canvas,
    x1: 328,
    y1: 544,
    x2: 696,
    y2: 580,
    radius: 18,
    color: _c(palette.ink),
  );
  img.fillRect(
    canvas,
    x1: 328,
    y1: 604,
    x2: 620,
    y2: 640,
    radius: 18,
    color: _c(palette.primary),
  );
  img.fillRect(
    canvas,
    x1: 328,
    y1: 664,
    x2: 548,
    y2: 700,
    radius: 18,
    color: _c(palette.teal),
  );
  img.fillCircle(
    canvas,
    x: 668,
    y: 622,
    radius: 18,
    color: _c(palette.accent),
    antialias: true,
  );

  const ballX = 512;
  const ballY = 306;
  img.fillCircle(
    canvas,
    x: ballX,
    y: ballY,
    radius: 84,
    color: _c(palette.ink),
    antialias: true,
  );
  img.fillCircle(
    canvas,
    x: ballX,
    y: ballY,
    radius: 75,
    color: _c(palette.accent),
    antialias: true,
  );

  final pentagon = <img.Point>[];
  for (var i = 0; i < 5; i++) {
    final angle = -math.pi / 2 + i * 2 * math.pi / 5;
    pentagon.add(
      img.Point(
        (ballX + math.cos(angle) * 28).round(),
        (ballY + math.sin(angle) * 28).round(),
      ),
    );
  }
  img.fillPolygon(canvas, vertices: pentagon, color: _c(palette.ink));

  for (var i = 0; i < 5; i++) {
    final angle = -math.pi / 2 + i * 2 * math.pi / 5;
    img.drawLine(
      canvas,
      x1: (ballX + math.cos(angle) * 28).round(),
      y1: (ballY + math.sin(angle) * 28).round(),
      x2: (ballX + math.cos(angle) * 72).round(),
      y2: (ballY + math.sin(angle) * 72).round(),
      color: _c(palette.ink),
      thickness: 8,
      antialias: true,
    );
  }
}

void main(List<String> args) {
  final name = args.isNotEmpty ? args[0] : 'Matches';
  final style = args.length > 1 ? args[1] : 'Modern (Material 3)';
  final palette = _paletteFor(name, style);

  final background = _renderBackground(palette);
  _drawSymbol(background, palette);

  final foreground = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _drawSymbol(foreground, palette);

  final iconDir = Directory('assets/icon');
  iconDir.createSync(recursive: true);

  final iconFile = File('${iconDir.path}/app_icon.png');
  iconFile.writeAsBytesSync(img.encodePng(background));

  final foregroundFile = File('${iconDir.path}/app_icon_foreground.png');
  foregroundFile.writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Generated ${iconFile.path} (1024x1024, opaque)');
  stdout.writeln('Generated ${foregroundFile.path} (1024x1024, transparent)');
}
