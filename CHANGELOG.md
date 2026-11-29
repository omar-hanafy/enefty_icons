## Version 1.1.0

- Restored missing strokes, arrowheads and cutouts in 45 glyphs, including `refresh_2_outline`, `close_bold` and `user_square_outline`. All icon names, codepoints and spacing are preserved.
- Added `enefty_icons_catalog.dart` with a read-only list of all 1,760 icon names and their `IconData` for pickers and search.
- Removed a spurious Material Icons build warning in apps that use only the Enefty font.
- Corrected the icon API references and the package README links to the live gallery.
- The gallery now reads its names and glyphs directly from the package. Its search algorithm selector fits narrower windows.
- The live gallery now loads its WebAssembly build in supported browsers.
- Updated the example and gallery Android projects for Flutter 3.50, Android Gradle Plugin 9.3 and Java 17. Both samples support Android API 24 and newer.

## Version 1.0.10

- Added `matchTextDirection: true` to all directional arrow icons (`arrow_left_*`, `arrow_right_*`) for proper RTL/LTR support.

## Version 1.0.9

- Improved icon copy experience with overlay feedback and snippet helpers in the website.
- Marked the icon class with the @staticIconProvider annotation.

## Version 1.0.8

- Updated readme

## Version 1.0.7

- Resolved an issue where clicking on an image failed to open the preview website.

## Version 1.0.5

- Migrated to Flutter version 3.13.
- Improved the README documentation for better clarity.

## Version 1.0.4

- Introduced an icon preview website and linked it to the repository.
- Made enhancements to the existing documentation.

## Version 1.0.3

- Fixed the issue where the image preview was not displayed on pub.dev.

## Version 1.0.2

- Corrected the GitHub link that was previously incorrect.

## Version 1.0.1

- Overhauled the README file for better readability.

## Version 1.0.0

- Initial release of the package.
