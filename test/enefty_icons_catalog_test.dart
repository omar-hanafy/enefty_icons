import 'dart:io';

import 'package:enefty_icons/enefty_icons.dart';
import 'package:enefty_icons/enefty_icons_catalog.dart';
import 'package:enefty_icons/src/icons/enefty_icons_icon_model.dart' as legacy;
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('catalog preserves the published codepoints, names and directionality',
      () {
    final names = <String>{};
    final codePoints = <int>{};
    for (final entry in eneftyIconCatalog) {
      final name = entry.title;
      final icon = entry.icon;
      expect(names.add(name), isTrue, reason: 'Duplicate title $name');
      expect(codePoints.add(icon.codePoint), isTrue, reason: name);
      expect(icon.fontFamily, 'EneftyIcons', reason: name);
      expect(icon.fontPackage, 'enefty_icons', reason: name);
      expect(
        icon.matchTextDirection,
        name.startsWith('arrow_left_') || name.startsWith('arrow_right_'),
        reason: name,
      );
    }

    final published =
        File('test/fixtures/published-icon-names-1.0.10.txt').readAsLinesSync();
    expect(eneftyIconCatalog.length, greaterThanOrEqualTo(published.length));
    for (var i = 0; i < published.length; i++) {
      final entry = eneftyIconCatalog[i];
      expect(entry.title, published[i],
          reason: 'Published codepoint ${0xe800 + i}');
      expect(entry.icon.codePoint, 0xe800 + i, reason: published[i]);
    }
  });

  test('public catalog is constant and its models work through both imports',
      () {
    const entries = eneftyIconCatalog;
    const legacy.IconModel model = IconModel(
      icon: EneftyIcons.people_outline,
      title: 'people_outline',
    );
    expect(entries.singleWhere((entry) => entry.title == model.title),
        same(model));
    expect(() => entries.add(model), throwsUnsupportedError);
    expect(() => entries[0] = model, throwsUnsupportedError);
  });

  test('the legacy catalog remains growable, reassignable and independent', () {
    final original = legacy.eneftyIcons;
    expect(original, orderedEquals(eneftyIconCatalog));

    final removed = original.removeLast();
    addTearDown(() {
      original.add(removed);
      legacy.eneftyIcons = original;
    });

    expect(eneftyIconCatalog.last, same(removed));
    legacy.eneftyIcons = [];
    expect(legacy.eneftyIcons, isEmpty);
    expect(eneftyIconCatalog, isNotEmpty);
  });
}
