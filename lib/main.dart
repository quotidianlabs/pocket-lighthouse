import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_lighthouse/ui/first_light/first_light_screen.dart';

void main() {
  runApp(const ProviderScope(child: PocketLighthouseApp()));
}

class PocketLighthouseApp extends StatelessWidget {
  const PocketLighthouseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pocket Lighthouse',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: const ColorScheme.dark(
          primary: Color(0xfff7cc8b),
          onPrimary: Color(0xff25201c),
          surface: Color(0xff0d1e2b),
          onSurface: Color(0xfff4eee1),
        ),
      ),
      home: const FirstLightScreen(),
    );
  }
}
