import 'package:flutter/material.dart';

void main() {
  runApp(const PocketLighthouseApp());
}

class PocketLighthouseApp extends StatelessWidget {
  const PocketLighthouseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Pocket Lighthouse',
      home: Scaffold(body: Center(child: Text('Pocket Lighthouse'))),
    );
  }
}
