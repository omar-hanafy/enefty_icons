import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/widgets.dart';

part 'catalog_entries.g.dart';

/// A named glyph in the Enefty icon font.
class IconModel {
  /// Pairs [icon] with its catalog [title].
  const IconModel({required this.icon, required this.title});

  /// The glyph to pass to Flutter's [Icon] widget.
  final IconData icon;

  /// The name of the corresponding [EneftyIcons] constant, including its style.
  final String title;
}

/// All named [EneftyIcons] glyphs, in font codepoint order.
///
/// Import this catalog to enumerate or search the icons by [IconModel.title].
/// To build a widget with a single icon, use its [EneftyIcons] constant directly.
const List<IconModel> eneftyIconCatalog = _entries;

/// A growable copy of [eneftyIconCatalog] for existing callers of this library.
List<IconModel> eneftyIcons = List.of(eneftyIconCatalog);
