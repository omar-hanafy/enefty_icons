# Enefty Icons

Enefty Icons is a collection of icon assets
designed by [Pickolab Studio](https://www.figma.com/@PickolabStudio),
licensed under the [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) framework.

The repository specifically features two styles of icons: Outline and Bold.

## Samples

<p> <a href="https://omar-hanafy.github.io/enefty_icons/"><img src="https://raw.githubusercontent.com/omar-hanafy/enefty_icons/main/icon_preview_1.0.0.png" alt="How example looks" width="500"> </a></p>

Click the image to view a live demo on the [Enefty Icons website](https://omar-hanafy.github.io/enefty_icons/).

## Installation and Usage

[![pub package](https://img.shields.io/pub/v/enefty_icons)](https://pub.dev/packages/enefty_icons)

Run this command in your Flutter app.

```sh
flutter pub add enefty_icons
```

### Display an icon

```dart
import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/widgets.dart';

const peopleIcon = Icon(EneftyIcons.people_outline);
```

### Browse the catalog

For an icon picker or search field, import the catalog. Each entry pairs the exact
Dart constant name with its `IconData`. The list is read-only. Using the full
catalog retains all of its glyphs in a release build.

```dart
import 'package:enefty_icons/enefty_icons_catalog.dart';

final arrows = eneftyIconCatalog.where(
  (entry) => entry.title.startsWith('arrow_left'),
);
```

## Reporting Issues

For any issues or concerns, please [create a new issue](https://github.com/omar-hanafy/enefty_icons/issues) in the package repository.

