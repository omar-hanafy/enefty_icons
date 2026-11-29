import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      title: 'Enefty Icons Example',
      color: const Color(0xfffef7ff),
      builder: (context, child) => const AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: ColoredBox(
          color: Color(0xfffef7ff),
          child: Center(
            child: Icon(EneftyIcons.people_outline, color: Color(0xdd000000)),
          ),
        ),
      ),
    );
  }
}
