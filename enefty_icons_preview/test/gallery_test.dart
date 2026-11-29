import 'package:enefty_icons/enefty_icons.dart';
import 'package:enefty_icons_preview/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('search options fit in an 800-pixel-wide gallery',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MaterialApp(home: IconsPreviewPage()));
    await tester.pumpAndSettle();

    expect(find.text('Algorithm'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('search renders directional arrows mirrored in RTL',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      const MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: IconsPreviewPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'arrow_left_bold');
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(IconGridTile),
        matching: find.text('arrow_left_bold'),
      ),
      findsOneWidget,
    );

    final arrow = find.byIcon(EneftyIcons.arrow_left_bold);
    expect(arrow, findsOneWidget);
    expect(
      find.descendant(
        of: arrow,
        matching: find.byWidgetPredicate(
          (widget) => widget is Transform && widget.transform.entry(0, 0) == -1,
        ),
      ),
      findsOneWidget,
    );
  });
}
