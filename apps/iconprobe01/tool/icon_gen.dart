import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;
const double _center = _size / 2;

void main(List<String> args) {
  final String name = args.isNotEmpty ? args[0] : 'Icon Probe';
  final String style = args.length > 1 ? args[1] : 'signature';

  final int accentSeed = _stableHash(style) % _accents.length;
  final img.Color accent = _accents[accentSeed];

  stdout.writeln('Generating icon for "$name" in "$style" style.');

  final img.Image opaque = _renderIcon(
    opaque: true,
    symbolScale: 1.0,
    accent: accent,
  );
  final img.Image foreground = _renderIcon(
    opaque: false,
    symbolScale: 0.9,
    accent: accent,
  );

  final Directory outDir = Directory('assets/icon');
  outDir.createSync(recursive: true);

  File('${outDir.path}/app_icon.png').writeAsBytesSync(img.encodePng(opaque));
  File('${outDir.path}/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  stdout.writeln('Wrote ${outDir.path}/app_icon.png');
  stdout.writeln('Wrote ${outDir.path}/app_icon_foreground.png');
}

final List<img.Color> _accents = <img.Color>[
  img.ColorRgba8(191, 122, 47, 255),
  img.ColorRgba8(170, 82, 58, 255),
  img.ColorRgba8(98, 126, 70, 255),
];

int _stableHash(String value) {
  int hash = 7;
  for (final int code in value.codeUnits) {
    hash = (hash * 31 + code) & 0x7fffffff;
  }
  return hash;
}

img.Image _renderIcon({
  required bool opaque,
  required double symbolScale,
  required img.Color accent,
}) {
  final img.Image image =
      img.Image(width: _size, height: _size, numChannels: 4);

  if (opaque) {
    _paintGradient(
      image,
      img.ColorRgba8(27, 58, 49, 255),
      img.ColorRgba8(11, 26, 22, 255),
    );
    _paintGlow(
      image,
      centerX: 600,
      centerY: 400,
      radius: 700,
      color: img.ColorRgba8(191, 122, 47, 255),
      opacity: 0.18,
    );
  } else {
    _fill(image, img.ColorRgba8(0, 0, 0, 0));
  }

  double sx(double x) => _center + (x - _center) * symbolScale;
  double sy(double y) => _center + (y - _center) * symbolScale;
  double sr(double value) => value * symbolScale;

  const double pageX0 = 252;
  const double pageY0 = 210;
  const double pageX1 = 772;
  const double pageY1 = 814;

  if (opaque) {
    _roundedRect(
      image,
      sx(pageX0) - 6,
      sy(pageY0) + 6,
      sx(pageX1) + 6,
      sy(pageY1) + 18,
      sr(92),
      img.ColorRgba8(0, 0, 0, 255),
      opacity: 0.10,
    );
    _roundedRect(
      image,
      sx(pageX0),
      sy(pageY0) + 10,
      sx(pageX1),
      sy(pageY1) + 16,
      sr(88),
      img.ColorRgba8(0, 0, 0, 255),
      opacity: 0.14,
    );
  }

  _roundedRect(
    image,
    sx(pageX0),
    sy(pageY0),
    sx(pageX1),
    sy(pageY1),
    sr(84),
    img.ColorRgba8(248, 244, 234, 255),
  );

  _roundedRect(
    image,
    sx(276),
    sy(286),
    sx(316),
    sy(738),
    sr(20),
    accent,
  );

  final img.Color ink = img.ColorRgba8(28, 79, 64, 255);
  _roundedRect(image, sx(352), sy(348), sx(612), sy(376), sr(14), ink);
  _roundedRect(image, sx(352), sy(424), sx(580), sy(452), sr(14), ink);
  _roundedRect(image, sx(352), sy(500), sx(548), sy(528), sr(14), ink);
  _roundedRect(
    image,
    sx(352),
    sy(592),
    sx(500),
    sy(614),
    sr(11),
    img.ColorRgba8(28, 79, 64, 120),
  );

  _polygon(
    image,
    <_Point>[
      _Point(sx(640), sy(250)),
      _Point(sx(724), sy(250)),
      _Point(sx(724), sy(430)),
      _Point(sx(682), sy(384)),
      _Point(sx(640), sy(430)),
    ],
    accent,
  );

  return image;
}

class _Point {
  const _Point(this.x, this.y);
  final double x;
  final double y;
}

void _fill(img.Image image, img.Color color) {
  for (int y = 0; y < image.height; y++) {
    for (int x = 0; x < image.width; x++) {
      image.setPixelRgba(x, y, color.r, color.g, color.b, color.a);
    }
  }
}

void _paintGradient(img.Image image, img.Color top, img.Color bottom) {
  for (int y = 0; y < image.height; y++) {
    final double t = y / (image.height - 1);
    final int r = _lerp(top.r, bottom.r, t);
    final int g = _lerp(top.g, bottom.g, t);
    final int b = _lerp(top.b, bottom.b, t);
    for (int x = 0; x < image.width; x++) {
      image.setPixelRgba(x, y, r, g, b, 255);
    }
  }
}

int _lerp(num a, num b, double t) => (a + (b - a) * t).round();

void _paintGlow(
  img.Image image, {
  required double centerX,
  required double centerY,
  required double radius,
  required img.Color color,
  required double opacity,
}) {
  final int minX = math.max(0, (centerX - radius).floor());
  final int maxX = math.min(image.width - 1, (centerX + radius).ceil());
  final int minY = math.max(0, (centerY - radius).floor());
  final int maxY = math.min(image.height - 1, (centerY + radius).ceil());

  for (int y = minY; y <= maxY; y++) {
    for (int x = minX; x <= maxX; x++) {
      final double dx = x + 0.5 - centerX;
      final double dy = y + 0.5 - centerY;
      final double distance = math.sqrt(dx * dx + dy * dy);
      if (distance >= radius) {
        continue;
      }
      final double falloff = 1 - distance / radius;
      _blend(image, x, y, color, opacity * falloff * falloff);
    }
  }
}

void _roundedRect(
  img.Image image,
  double x0,
  double y0,
  double x1,
  double y1,
  double radius,
  img.Color color, {
  double opacity = 1,
}) {
  final double cx = (x0 + x1) / 2;
  final double cy = (y0 + y1) / 2;
  final double halfWidth = (x1 - x0) / 2 - radius;
  final double halfHeight = (y1 - y0) / 2 - radius;

  final int minX = math.max(0, (x0 - 1).floor());
  final int maxX = math.min(image.width - 1, (x1 + 1).ceil());
  final int minY = math.max(0, (y0 - 1).floor());
  final int maxY = math.min(image.height - 1, (y1 + 1).ceil());

  for (int y = minY; y <= maxY; y++) {
    for (int x = minX; x <= maxX; x++) {
      final double dx =
          math.max((x + 0.5 - cx).abs() - halfWidth, 0).toDouble();
      final double dy =
          math.max((y + 0.5 - cy).abs() - halfHeight, 0).toDouble();
      final double distance = math.sqrt(dx * dx + dy * dy) - radius;
      final double coverage = (0.5 - distance).clamp(0.0, 1.0);
      if (coverage <= 0) {
        continue;
      }
      _blend(image, x, y, color, coverage * opacity);
    }
  }
}

void _polygon(img.Image image, List<_Point> points, img.Color color) {
  double minX = points.first.x;
  double maxX = points.first.x;
  double minY = points.first.y;
  double maxY = points.first.y;
  for (final _Point point in points) {
    minX = math.min(minX, point.x);
    maxX = math.max(maxX, point.x);
    minY = math.min(minY, point.y);
    maxY = math.max(maxY, point.y);
  }

  final int startX = math.max(0, minX.floor());
  final int endX = math.min(image.width - 1, maxX.ceil());
  final int startY = math.max(0, minY.floor());
  final int endY = math.min(image.height - 1, maxY.ceil());

  const int samples = 3;
  for (int y = startY; y <= endY; y++) {
    for (int x = startX; x <= endX; x++) {
      int inside = 0;
      for (int sy = 0; sy < samples; sy++) {
        for (int sx = 0; sx < samples; sx++) {
          final double px = x + (sx + 0.5) / samples;
          final double py = y + (sy + 0.5) / samples;
          if (_contains(points, px, py)) {
            inside++;
          }
        }
      }
      if (inside == 0) {
        continue;
      }
      _blend(image, x, y, color, inside / (samples * samples));
    }
  }
}

bool _contains(List<_Point> points, double x, double y) {
  bool inside = false;
  for (int i = 0, j = points.length - 1; i < points.length; j = i++) {
    final _Point a = points[i];
    final _Point b = points[j];
    if ((a.y > y) != (b.y > y) &&
        x < (b.x - a.x) * (y - a.y) / (b.y - a.y) + a.x) {
      inside = !inside;
    }
  }
  return inside;
}

void _blend(img.Image image, int x, int y, img.Color color, double alpha) {
  if (alpha <= 0 || x < 0 || y < 0 || x >= image.width || y >= image.height) {
    return;
  }
  final double clamped = alpha > 1 ? 1 : alpha;
  final img.Pixel pixel = image.getPixel(x, y);
  final double destinationAlpha = pixel.a / 255.0;
  final double outAlpha = clamped + destinationAlpha * (1 - clamped);
  if (outAlpha <= 0) {
    image.setPixelRgba(x, y, 0, 0, 0, 0);
    return;
  }
  final int outR = ((color.r * clamped +
              pixel.r * destinationAlpha * (1 - clamped)) /
          outAlpha)
      .round();
  final int outG = ((color.g * clamped +
              pixel.g * destinationAlpha * (1 - clamped)) /
          outAlpha)
      .round();
  final int outB = ((color.b * clamped +
              pixel.b * destinationAlpha * (1 - clamped)) /
          outAlpha)
      .round();
  image.setPixelRgba(x, y, outR, outG, outB, (outAlpha * 255).round());
}
