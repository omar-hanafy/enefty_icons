import 'dart:io';
import 'dart:ui' as ui;

import 'package:enefty_icons/enefty_icons_catalog.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _cell = 192;
const _columns = 8;
const _width = _cell * _columns;
const _em = 160.0;
const _font = 'packages/enefty_icons/EneftyIcons';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('repaired glyphs match their source SVG silhouettes', () async {
    final names = File('test/fixtures/repaired_glyphs.txt').readAsLinesSync();
    final byName = {
      for (final entry in eneftyIconCatalog) entry.title: entry.icon
    };
    final loader = FontLoader(_font)
      ..addFont(rootBundle.load('lib/assets/fonts/icons/EneftyIcons.ttf'));
    await loader.load();

    final codec = await ui.instantiateImageCodec(
      File('test/fixtures/source_shapes.png').readAsBytesSync(),
    );
    final reference = (await codec.getNextFrame()).image;
    final actual =
        await _drawGlyphs([for (final name in names) byName[name]!.codePoint]);
    expect(actual.width, reference.width);
    expect(actual.height, reference.height);

    final expectedBytes =
        await reference.toByteData(format: ui.ImageByteFormat.rawRgba);
    final actualBytes =
        await actual.toByteData(format: ui.ImageByteFormat.rawRgba);
    reference.dispose();
    actual.dispose();
    codec.dispose();

    final differences = <String, int>{};
    for (var i = 0; i < names.length; i++) {
      final difference = _interiorDifferences(expectedBytes!, actualBytes!, i);
      if (difference > 0) {
        differences[names[i]] = difference;
      }
    }
    expect(differences, isEmpty,
        reason: 'Pixels inside a filled shape or hole');
  });
}

Future<ui.Image> _drawGlyphs(List<int> codePoints) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  canvas.drawColor(const ui.Color(0xffffffff), ui.BlendMode.src);
  final style = ui.ParagraphStyle(fontFamily: _font, fontSize: _em);
  for (var i = 0; i < codePoints.length; i++) {
    final builder = ui.ParagraphBuilder(style)
      ..pushStyle(ui.TextStyle(color: const ui.Color(0xff000000)))
      ..addText(String.fromCharCode(codePoints[i]));
    final paragraph = builder.build()
      ..layout(const ui.ParagraphConstraints(width: _cell * 1.0));
    canvas.drawParagraph(
        paragraph,
        ui.Offset((i % _columns * _cell).toDouble(),
            i ~/ _columns * _cell + _em * 0.85 - paragraph.alphabeticBaseline));
    paragraph.dispose();
  }
  final picture = recorder.endRecording();
  final image = await picture.toImage(
      _width, (codePoints.length / _columns).ceil() * _cell);
  picture.dispose();
  return image;
}

int _interiorDifferences(ByteData expected, ByteData actual, int index) {
  var differences = 0;
  final left = index % _columns * _cell;
  final top = index ~/ _columns * _cell;
  // Allow a one-pixel antialiasing boundary between the SVG and font renderers.
  for (var y = top + 1; y < top + _cell - 1; y++) {
    for (var x = left + 1; x < left + _cell - 1; x++) {
      final pixel = (y * _width + x) * 4;
      final observedInk = actual.getUint8(pixel) < 128;
      if ((expected.getUint8(pixel) < 128) == observedInk) continue;
      var edge = false;
      for (var dy = -1; dy <= 1; dy++) {
        for (var dx = -1; dx <= 1; dx++) {
          final neighbor = pixel + (dy * _width + dx) * 4;
          edge |= (expected.getUint8(neighbor) < 128) == observedInk;
        }
      }
      if (!edge) differences++;
    }
  }
  return differences;
}
