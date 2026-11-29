import 'package:example/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the light example uses dark status bar icons', (tester) async {
    tester.view.padding = const FakeViewPadding(top: 24);
    addTearDown(tester.view.resetPadding);
    await tester.pumpWidget(const MyApp());

    final view = tester.binding.renderViews.single;
    final statusBarCenter = Offset(
      view.paintBounds.center.dx,
      tester.view.padding.top / 2,
    );
    final style = view.debugLayer!.find<SystemUiOverlayStyle>(statusBarCenter);
    expect(style?.statusBarIconBrightness, Brightness.dark);
  });
}
