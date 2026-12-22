// Generates every brand image in the repository from BrandMarkPainter:
//
//   flutter test tool/brand/render_icons_test.dart
//
// This is a generator, not a test. It lives outside test/ so the normal suite
// does not run it. Running it twice writes identical files.
//
// To also write contact sheets for checking the result by eye:
//
//   BRAND_PREVIEW_DIR=/some/dir flutter test tool/brand/render_icons_test.dart
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/brand/brand_mark.dart';

const _light = BrandMarkPainter.forBrightness(Brightness.light);
const _dark = BrandMarkPainter.forBrightness(Brightness.dark);

/// iOS colours a tinted icon by its luminance, so the hand is the brightest
/// part and the dial sits below it.
const _tinted = BrandMarkPainter(
  ink: Color(0xFF9C9C9C),
  signal: Color(0xFFFFFFFF),
);

/// The icons a person can choose in Settings on Android. Their colours are
/// fixed, where the default icon takes the system's day or night colours.
const _chosenIcons = [
  (name: 'light', painter: _light, background: BrandMarkColors.paper),
  (name: 'dark', painter: _dark, background: BrandMarkColors.darkCanvas),
];

/// Diameter of the mark on every splash screen, in dp/pt.
const _splashMark = 96.0;

const _android = 'android/app/src/main/res';
const _iosAssets = 'ios/Runner/Assets.xcassets';

void main() {
  test('Android launcher icons', () async {
    const densities = {
      'mdpi': 1.0,
      'hdpi': 1.5,
      'xhdpi': 2.0,
      'xxhdpi': 3.0,
      'xxxhdpi': 4.0,
    };
    for (final MapEntry(key: density, value: scale) in densities.entries) {
      final folder = '$_android/mipmap-$density';
      await _legacyIcons(
        '$folder/ic_launcher',
        scale,
        _light,
        BrandMarkColors.paper,
      );
      for (final icon in _chosenIcons) {
        await _legacyIcons(
          '$folder/ic_launcher_${icon.name}',
          scale,
          icon.painter,
          icon.background,
        );
      }
    }
  });

  test('Android vectors', () {
    // The adaptive icon shows a 72 dp window of its 108 dp canvas and only
    // promises the central 66 dp circle.
    _writeText(
      '$_android/drawable/ic_launcher_foreground.xml',
      // By name, so that a launcher in dark mode draws the night colours.
      _vector(
        canvas: 108,
        mark: 46,
        ink: '@color/brand_ink',
        signal: '@color/brand_signal',
      ),
    );
    for (final icon in _chosenIcons) {
      _writeText(
        '$_android/drawable/ic_launcher_foreground_${icon.name}.xml',
        _vector(
          canvas: 108,
          mark: 46,
          ink: _hex(icon.painter.ink),
          signal: _hex(icon.painter.signal),
        ),
      );
    }
    _writeText(
      '$_android/drawable/ic_launcher_monochrome.xml',
      _vector(canvas: 108, mark: 46, ink: '#000000', signal: '#000000'),
    );
    // Android 12+ draws the splash icon at 288 dp and masks it to 192 dp.
    _writeText(
      '$_android/drawable/splash_icon.xml',
      _vector(
        canvas: 288,
        mark: _splashMark,
        ink: '@color/brand_ink',
        signal: '@color/brand_signal',
      ),
    );
    // Before Android 12 the window background draws the mark at its own size.
    _writeText(
      '$_android/drawable/splash_mark.xml',
      _vector(
        canvas: _splashMark,
        mark: _splashMark,
        ink: '@color/brand_ink',
        signal: '@color/brand_signal',
      ),
    );
  });

  test('iOS app icons', () async {
    const icons = '$_iosAssets/AppIcon.appiconset';
    const scalesByPoints = {
      '20': [1, 2, 3],
      '29': [1, 2, 3],
      '40': [1, 2, 3],
      '60': [2, 3],
      '76': [1, 2],
      '83.5': [2],
      '1024': [1],
    };
    for (final MapEntry(key: points, value: scales) in scalesByPoints.entries) {
      for (final scale in scales) {
        await _write(
          '$icons/Icon-App-${points}x$points@${scale}x.png',
          (double.parse(points) * scale).round(),
          _tile(_light, BrandMarkColors.paper),
          opaque: true,
        );
      }
    }
    await _write(
      '$icons/Icon-App-1024x1024-dark.png',
      1024,
      _tile(_dark, BrandMarkColors.darkCanvas),
      opaque: true,
    );
    await _write(
      '$icons/Icon-App-1024x1024-tinted.png',
      1024,
      _tile(_tinted, const Color(0xFF000000)),
      opaque: true,
    );
  });

  test('iOS launch image', () async {
    for (final (suffix, painter) in [('', _light), ('-dark', _dark)]) {
      for (final scale in [1, 2, 3]) {
        final at = scale == 1 ? '' : '@${scale}x';
        await _write(
          '$_iosAssets/LaunchImage.imageset/LaunchImage$suffix$at.png',
          (_splashMark * scale).round(),
          (canvas, size) => painter.paint(canvas, size),
        );
      }
    }
  });

  test('Web icons', () async {
    // The favicon keeps a paper face so that it survives a dark tab strip.
    await _write('web/favicon.png', 16, _favicon);
    for (final size in [192, 512]) {
      await _write(
        'web/icons/Icon-$size.png',
        size,
        _tile(_light, BrandMarkColors.paper),
        opaque: true,
      );
      // A maskable icon only promises the central 80% circle.
      await _write(
        'web/icons/Icon-maskable-$size.png',
        size,
        _tile(_light, BrandMarkColors.paper, fraction: 0.52),
        opaque: true,
      );
    }
  });

  final previewDir = Platform.environment['BRAND_PREVIEW_DIR'];
  test('Preview sheets', skip: previewDir == null, () async {
    await _write('$previewDir/sheet.png', 1100, _sheet, opaque: true);
    // Small sizes, enlarged without smoothing so that each pixel is visible.
    for (final size in [16, 24, 48]) {
      final small = await _render(size, (canvas, area) {
        canvas.drawColor(BrandMarkColors.paper, BlendMode.src);
        _light.paint(canvas, area);
      });
      await _write('$previewDir/zoom_$size.png', 480, (canvas, area) {
        canvas.drawImageRect(
          small,
          Offset.zero & Size.square(size.toDouble()),
          Offset.zero & area,
          Paint(),
        );
      });
    }
  });
}

typedef _Draw = void Function(Canvas canvas, Size size);

/// The icons for Android before adaptive icons, at [base].png and
/// [base]_round.png, on the legacy keylines of a 48 dp canvas: a 38 dp square
/// and a 44 dp circle.
Future<void> _legacyIcons(
  String base,
  double scale,
  BrandMarkPainter painter,
  Color background,
) async {
  final side = (48 * scale).round();
  await _write('$base.png', side, (canvas, size) {
    final tile = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: 38 * scale,
      height: 38 * scale,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(tile, Radius.circular(6 * scale)),
      Paint()..color = background,
    );
    _mark(canvas, size, painter, 28 * scale);
  });
  await _write('${base}_round.png', side, (canvas, size) {
    canvas.drawCircle(
      size.center(Offset.zero),
      22 * scale,
      Paint()..color = background,
    );
    _mark(canvas, size, painter, 30 * scale);
  });
}

/// A full-bleed square with the mark at [fraction] of its width.
_Draw _tile(
  BrandMarkPainter painter,
  Color background, {
  double fraction = 0.62,
}) {
  return (canvas, size) {
    canvas.drawColor(background, BlendMode.src);
    _mark(canvas, size, painter, size.width * fraction);
  };
}

void _favicon(Canvas canvas, Size size) {
  canvas.drawCircle(
    size.center(Offset.zero),
    size.width * (0.5 - BrandMarkGeometry.ringWidth / 2),
    Paint()..color = BrandMarkColors.paper,
  );
  _light.paint(canvas, size);
}

/// Draws the mark at [diameter], centred on a canvas of [size].
void _mark(
  Canvas canvas,
  Size size,
  BrandMarkPainter painter,
  double diameter,
) {
  final inset = (size.width - diameter) / 2;
  canvas
    ..save()
    ..translate(inset, inset);
  painter.paint(canvas, Size.square(diameter));
  canvas.restore();
}

/// The mark at several sizes, and each launcher treatment under its mask.
void _sheet(Canvas canvas, Size size) {
  canvas.drawColor(const Color(0xFFB9C2CC), BlendMode.src);

  void place(
    double x,
    double y,
    double side,
    _Draw draw, {
    bool round = false,
  }) {
    canvas
      ..save()
      ..translate(x, y)
      ..clipRRect(
        RRect.fromRectAndRadius(
          Offset.zero & Size.square(side),
          Radius.circular(round ? side / 2 : side * 0.225),
        ),
      );
    draw(canvas, Size.square(side));
    canvas.restore();
  }

  const mono = BrandMarkPainter(
    ink: Color(0xFF20507A),
    signal: Color(0xFF20507A),
  );
  final light = _tile(_light, BrandMarkColors.paper);
  final dark = _tile(_dark, BrandMarkColors.darkCanvas);
  place(20, 20, 512, light);
  place(552, 20, 512, dark);
  place(
    20,
    560,
    240,
    _tile(_light, BrandMarkColors.paper, fraction: 46 / 72),
    round: true,
  );
  place(
    280,
    560,
    240,
    _tile(mono, const Color(0xFFD5E8F7), fraction: 46 / 72),
    round: true,
  );
  place(540, 560, 240, _tile(_tinted, const Color(0xFF000000)));
  place(
    800,
    560,
    240,
    _tile(_light, BrandMarkColors.paper, fraction: 0.52),
    round: true,
  );
  var x = 20.0;
  for (final side in [180.0, 120.0, 87.0, 58.0, 48.0, 40.0, 29.0, 20.0]) {
    place(x, 840, side, light);
    place(x, 1030 - side / 8, side / 2, dark);
    x += side + 24;
  }
}

Future<ui.Image> _render(int side, _Draw draw) {
  final recorder = ui.PictureRecorder();
  draw(Canvas(recorder), Size.square(side.toDouble()));
  return recorder.endRecording().toImage(side, side);
}

Future<void> _write(
  String path,
  int side,
  _Draw draw, {
  bool opaque = false,
}) async {
  final image = await _render(side, draw);
  final Uint8List bytes;
  if (opaque) {
    final pixels = await image.toByteData();
    bytes = _encodeRgbPng(side, pixels!.buffer.asUint8List());
  } else {
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    bytes = png!.buffer.asUint8List();
  }
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(bytes);
}

void _writeText(String path, String content) => File(path)
  ..parent.createSync(recursive: true)
  ..writeAsStringSync(content);

/// Encodes [rgba] as a PNG with no alpha channel, which the App Store requires
/// of app icons and the engine's own encoder cannot produce.
Uint8List _encodeRgbPng(int side, Uint8List rgba) {
  final rows = BytesBuilder(copy: false);
  for (var y = 0; y < side; y++) {
    final row = Uint8List(1 + side * 3);
    for (var x = 0; x < side; x++) {
      final from = (y * side + x) * 4;
      row.setRange(1 + x * 3, 4 + x * 3, rgba, from);
    }
    rows.add(row);
  }
  final header = ByteData(13)
    ..setUint32(0, side)
    ..setUint32(4, side)
    ..setUint8(8, 8) // Bits per channel.
    ..setUint8(9, 2); // Truecolour, no alpha.

  final out = BytesBuilder()
    ..add([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
  void chunk(String type, List<int> data) {
    final body = [...type.codeUnits, ...data];
    out
      ..add((ByteData(4)..setUint32(0, data.length)).buffer.asUint8List())
      ..add(body)
      ..add((ByteData(4)..setUint32(0, _crc32(body))).buffer.asUint8List());
  }

  chunk('IHDR', header.buffer.asUint8List());
  chunk('sRGB', [0]);
  chunk('IDAT', ZLibCodec(level: 9).encode(rows.takeBytes()));
  chunk('IEND', const []);
  return out.takeBytes();
}

int _crc32(List<int> bytes) {
  var crc = 0xFFFFFFFF;
  for (final byte in bytes) {
    crc ^= byte;
    for (var bit = 0; bit < 8; bit++) {
      crc = (crc & 1) == 1 ? (crc >> 1) ^ 0xEDB88320 : crc >> 1;
    }
  }
  return crc ^ 0xFFFFFFFF;
}

String _hex(Color color) =>
    '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

/// An Android vector drawable of the mark at diameter [mark], centred on a
/// square of [canvas] dp.
String _vector({
  required double canvas,
  required double mark,
  required String ink,
  required String signal,
}) {
  final c = canvas / 2;
  String n(double value) {
    final text = value.toStringAsFixed(3);
    return text.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  String circle(double radius) {
    final r = n(radius);
    return 'M${n(c - radius)},${n(c)}'
        'a$r,$r 0 1,1 ${n(radius * 2)},0'
        'a$r,$r 0 1,1 ${n(-radius * 2)},0z';
  }

  final inset = BrandMarkGeometry.quarterInset(mark) * mark;
  final radius = BrandMarkGeometry.quarterRadius * mark;
  final top = math.sqrt(radius * radius - inset * inset);
  final quarter =
      'M${n(c + inset)},${n(c)}V${n(c - top)}'
      'A${n(radius)},${n(radius)} 0 0,1 ${n(c + radius)},${n(c)}z';
  final width = BrandMarkGeometry.handWidth(mark);
  final tip = c - (BrandMarkGeometry.handLength - width / 2) * mark;

  return '''
<?xml version="1.0" encoding="utf-8"?>
<!-- Generated by tool/brand/render_icons_test.dart. Do not edit. -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="${n(canvas)}dp"
    android:height="${n(canvas)}dp"
    android:viewportWidth="${n(canvas)}"
    android:viewportHeight="${n(canvas)}">
    <path
        android:pathData="${circle((0.5 - BrandMarkGeometry.ringWidth / 2) * mark)}"
        android:strokeColor="$ink"
        android:strokeWidth="${n(BrandMarkGeometry.ringWidth * mark)}" />
    <path
        android:fillColor="$ink"
        android:pathData="$quarter" />
    <path
        android:pathData="M${n(c)},${n(c)}L${n(c)},${n(tip)}"
        android:strokeColor="$signal"
        android:strokeLineCap="round"
        android:strokeWidth="${n(width * mark)}" />
</vector>
''';
}
