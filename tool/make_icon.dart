// Draws the app icon and splash images into assets/icon/.
// Run with: dart run tool/make_icon.dart
import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

typedef Rgb = (int, int, int);

const ink = (0x37, 0x35, 0x2F); // Notion text colour
const white = (0xFF, 0xFF, 0xFF);
const darkBg = (0x19, 0x19, 0x19);
const darkBadge = (0x2F, 0x2F, 0x2F);

/// Signed distance from (px, py) to a rounded square centred at (cx, cy).
double roundedSquare(double px, double py, double cx, double cy, double half, double r) {
  final qx = (px - cx).abs() - half + r;
  final qy = (py - cy).abs() - half + r;
  final outside = math.sqrt(math.pow(math.max(qx, 0), 2) + math.pow(math.max(qy, 0), 2));
  return outside + math.min(math.max(qx, qy), 0) - r;
}

double segment(double px, double py, double ax, double ay, double bx, double by) {
  final dx = bx - ax, dy = by - ay;
  final t = (((px - ax) * dx + (py - ay) * dy) / (dx * dx + dy * dy)).clamp(0.0, 1.0);
  final x = ax + t * dx - px, y = ay + t * dy - py;
  return math.sqrt(x * x + y * y);
}

/// The staircase from the Material "stairs" icon, centre line on its 24-unit grid.
const stairs = [(7.0, 17.0), (9.42, 17.0), (9.42, 13.67), (12.0, 13.67), (12.0, 10.33), (14.58, 10.33), (14.58, 7.0), (17.0, 7.0)];
const stairsStroke = 1.7;

/// Whether (px, py) is on the staircase drawn [box] wide, centred at (cx, cy).
bool glyph(double px, double py, double cx, double cy, double box) {
  final unit = box / (10 + stairsStroke);
  final x = (px - cx) / unit + 12, y = (py - cy) / unit + 12;
  for (var i = 1; i < stairs.length; i++) {
    final (ax, ay) = stairs[i - 1];
    final (bx, by) = stairs[i];
    if (segment(x, y, ax, ay, bx, by) <= stairsStroke / 2) return true;
  }
  return false;
}

/// Renders [size]x[size] with 4x4 supersampling. [paint] returns the colour at a point.
img.Image render(int size, Rgb Function(double x, double y) paint) {
  final out = img.Image(width: size, height: size);
  const n = 4;
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      var r = 0, g = 0, b = 0;
      for (var sy = 0; sy < n; sy++) {
        for (var sx = 0; sx < n; sx++) {
          final c = paint(x + (sx + 0.5) / n, y + (sy + 0.5) / n);
          r += c.$1;
          g += c.$2;
          b += c.$3;
        }
      }
      out.setPixelRgb(x, y, r ~/ (n * n), g ~/ (n * n), b ~/ (n * n));
    }
  }
  return out;
}

/// Full-bleed icon: [bg] everywhere with the glyph [scale] of the width.
img.Image icon(int size, double scale, Rgb bg) =>
    render(size, (x, y) => glyph(x, y, size / 2, size / 2, size * scale) ? white : bg);

/// A rounded badge [scale] of the width on [bg], used for the splash screen.
img.Image badge(int size, double scale, Rgb bg, Rgb fill) {
  final box = size * scale;
  return render(size, (x, y) {
    if (roundedSquare(x, y, size / 2, size / 2, box / 2, box * 0.22) > 0) return bg;
    return glyph(x, y, size / 2, size / 2, box * 0.56) ? white : fill;
  });
}

void save(String name, img.Image image) {
  File('assets/icon/$name').writeAsBytesSync(img.encodePng(image));
  stdout.writeln('wrote assets/icon/$name');
}

void main() {
  save('icon.png', icon(1024, 0.54, ink));
  save('splash.png', badge(768, 0.6, white, ink));
  save('splash_dark.png', badge(768, 0.6, darkBg, darkBadge));
  save('splash_android12.png', badge(1152, 0.47, white, ink));
  save('splash_android12_dark.png', badge(1152, 0.47, darkBg, darkBadge));
}
