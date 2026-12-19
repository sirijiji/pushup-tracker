import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:pushup_tracker/widgets/workout_artwork.dart';

const _res = 'android/app/src/main/res';

const _legacySizes = {
  'mdpi': 48,
  'hdpi': 72,
  'xhdpi': 96,
  'xxhdpi': 144,
  'xxxhdpi': 192,
};

const _adaptiveSizes = {
  'mdpi': 108,
  'hdpi': 162,
  'xhdpi': 216,
  'xxhdpi': 324,
  'xxxhdpi': 432,
};

Future<ui.Image> _decode(String path) async {
  final bytes = await File(path).readAsBytes();
  final codec = await ui.instantiateImageCodec(bytes);
  final frame = await codec.getNextFrame();
  return frame.image;
}

Future<({int alpha, List<int> rgba})> _pixel(
  ui.Image image,
  int x,
  int y,
) async {
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  final rgba = data!.buffer.asUint8List();
  final offset = (y * image.width + x) * 4;
  return (alpha: rgba[offset + 3], rgba: rgba.sublist(offset, offset + 4));
}

Future<void> _expectCornerTransparent(
  String path,
  int size,
  String reason,
) async {
  final image = await _decode(path);
  expect(image.width, size, reason: '$reason width');
  expect(image.height, size, reason: '$reason height');
  for (final (x, y) in [
    (0, 0),
    (size - 1, 0),
    (0, size - 1),
    (size - 1, size - 1),
  ]) {
    final pixel = await _pixel(image, x, y);
    expect(pixel.alpha, 0, reason: '$reason corner ($x,$y)');
  }
  image.dispose();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('branding masters exist at their documented sizes', () async {
    final icon = await _decode('assets/branding/app_icon.png');
    expect((icon.width, icon.height), (1024, 1024));
    expect((await _pixel(icon, 0, 0)).alpha, 0);
    icon.dispose();

    final foreground = await _decode('assets/branding/app_icon_foreground.png');
    expect((foreground.width, foreground.height), (1024, 1024));
    expect((await _pixel(foreground, 0, 0)).alpha, 0);
    foreground.dispose();

    final mono = await _decode('assets/branding/app_icon_monochrome.png');
    expect((mono.width, mono.height), (1024, 1024));
    expect((await _pixel(mono, 0, 0)).alpha, 0);
    mono.dispose();

    final art = await _decode('assets/branding/workout_pushup.png');
    expect((art.width, art.height), (1536, 640));
    final backdrop = await _pixel(art, 4, 4);
    expect((backdrop.rgba[0] - 0x09).abs(), lessThanOrEqualTo(6));
    expect((backdrop.rgba[1] - 0x10).abs(), lessThanOrEqualTo(6));
    expect((backdrop.rgba[2] - 0x1F).abs(), lessThanOrEqualTo(6));
    expect(WorkoutArtwork.backdropColor.toARGB32(), 0xFF09101F);
    art.dispose();
  });

  test(
    'legacy launcher icons match Android densities with transparent corners',
    () async {
      for (final entry in _legacySizes.entries) {
        await _expectCornerTransparent(
          '$_res/mipmap-${entry.key}/ic_launcher.png',
          entry.value,
          'legacy ${entry.key}',
        );
      }
    },
  );

  test(
    'adaptive foreground and monochrome icons match adaptive densities',
    () async {
      for (final entry in _adaptiveSizes.entries) {
        await _expectCornerTransparent(
          '$_res/mipmap-${entry.key}/ic_launcher_foreground.png',
          entry.value,
          'foreground ${entry.key}',
        );
        await _expectCornerTransparent(
          '$_res/mipmap-${entry.key}/ic_launcher_monochrome.png',
          entry.value,
          'monochrome ${entry.key}',
        );
      }
    },
  );

  test('adaptive icon artwork stays inside the 66/108 safe circle', () async {
    for (final entry in _adaptiveSizes.entries) {
      final size = entry.value;
      final safeRadius = size * (66 / 108) / 2;
      for (final name in [
        'ic_launcher_foreground.png',
        'ic_launcher_monochrome.png',
      ]) {
        final image = await _decode('$_res/mipmap-${entry.key}/$name');
        final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        final rgba = data!.buffer.asUint8List();
        final center = (size - 1) / 2;
        var visiblePixels = 0;
        for (var y = 0; y < size; y++) {
          for (var x = 0; x < size; x++) {
            if (rgba[(y * size + x) * 4 + 3] == 0) continue;
            visiblePixels++;
            final dx = x - center;
            final dy = y - center;
            final distance = math.sqrt(dx * dx + dy * dy);
            expect(
              distance,
              lessThanOrEqualTo(safeRadius + 0.5),
              reason: '${entry.key} $name pixel ($x,$y)',
            );
          }
        }
        expect(visiblePixels, greaterThan(0));
        image.dispose();
      }
    }
  });

  test('monochrome launcher icons are white with visible alpha', () async {
    final image = await _decode(
      '$_res/mipmap-xxxhdpi/ic_launcher_monochrome.png',
    );
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final rgba = data!.buffer.asUint8List();
    var opaqueWhite = 0;
    for (var i = 0; i < rgba.length; i += 4) {
      if (rgba[i + 3] > 128) {
        opaqueWhite++;
      }
      // rawRgba is premultiplied, so only fully opaque pixels keep RGB 255.
      if (rgba[i + 3] == 255) {
        expect((rgba[i], rgba[i + 1], rgba[i + 2]), (255, 255, 255));
      }
    }
    expect(opaqueWhite, greaterThan(image.width * image.height * 0.03));
    image.dispose();
  });

  test(
    'adaptive launcher XML references background, foreground, and monochrome',
    () async {
      final xml = await File('$_res/mipmap-anydpi-v26/ic_launcher.xml')
          .readAsString();
      expect(xml, contains('<adaptive-icon'));
      expect(xml, contains('@color/ic_launcher_background'));
      expect(xml, contains('@mipmap/ic_launcher_foreground'));
      expect(xml, contains('@mipmap/ic_launcher_monochrome'));

      final colors = await File('$_res/values/colors.xml').readAsString();
      expect(colors, contains('name="ic_launcher_background"'));
      expect(colors, contains('#14294A'));
    },
  );

  test(
    'bundled workout illustration decodes at 1280x533 under 400 KB',
    () async {
      final file = File('assets/images/workout_pushup.webp');
      expect(await file.exists(), isTrue);
      expect(await file.length(), lessThan(400 * 1024));

      final image = await _decode(file.path);
      expect((image.width, image.height), (1280, 533));
      image.dispose();
    },
  );

  test('branding masters are not bundled in the app asset list', () async {
    final pubspec = await File('pubspec.yaml').readAsString();
    expect(pubspec, contains('assets/images/'));
    expect(pubspec, isNot(contains('assets/branding')));
  });
}
