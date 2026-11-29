import 'dart:ui' as ui;

import 'package:enefty_icons/enefty_icons_catalog.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _cell = 32;
const _columns = 40;
const _width = _columns * _cell;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every catalog codepoint paints a glyph from the packaged font',
      () async {
    const family = 'packages/enefty_icons/EneftyIcons';
    final fallback = await _paintCatalog(family);
    // A package's own test bundle uses its local asset path. Register it with
    // the family name Flutter builds for applications using the package.
    final loader = FontLoader(family)
      ..addFont(rootBundle.load('lib/assets/fonts/icons/EneftyIcons.ttf'));
    await loader.load();

    final actual = await _paintCatalog(family);
    for (var i = 0; i < eneftyIconCatalog.length; i++) {
      var painted = false;
      var differsFromFallback = false;
      final left = i % _columns * _cell;
      final top = i ~/ _columns * _cell;
      for (var y = top; y < top + _cell; y++) {
        for (var x = left; x < left + _cell; x++) {
          final alpha = (y * _width + x) * 4 + 3;
          painted |= actual[alpha] != 0;
          differsFromFallback |= actual[alpha] != fallback[alpha];
        }
      }
      final name = eneftyIconCatalog[i].title;
      expect(painted, isTrue, reason: '$name painted no pixels');
      expect(differsFromFallback, isTrue,
          reason: '$name used a fallback glyph');
    }
  });
}

Future<Uint8List> _paintCatalog(String family) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  final style = ui.ParagraphStyle(fontFamily: family, fontSize: 24);
  for (var i = 0; i < eneftyIconCatalog.length; i++) {
    final builder = ui.ParagraphBuilder(style)
      ..addText(String.fromCharCode(eneftyIconCatalog[i].icon.codePoint));
    final paragraph = builder.build()
      ..layout(const ui.ParagraphConstraints(width: _cell * 1.0));
    canvas.drawParagraph(
      paragraph,
      ui.Offset((i % _columns * _cell).toDouble(),
          (i ~/ _columns * _cell).toDouble()),
    );
    paragraph.dispose();
  }
  final picture = recorder.endRecording();
  final height = (eneftyIconCatalog.length / _columns).ceil() * _cell;
  final image = await picture.toImage(_width, height);
  final pixels = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  image.dispose();
  picture.dispose();
  return pixels!.buffer.asUint8List(pixels.offsetInBytes, pixels.lengthInBytes);
}
