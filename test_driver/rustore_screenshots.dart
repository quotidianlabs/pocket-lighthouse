import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() async {
  final directory = await Directory(
    'build/rustore-screenshots',
  ).create(recursive: true);
  await integrationDriver(
    onScreenshot: (name, bytes, [_]) async {
      await File('${directory.path}/$name.png').writeAsBytes(bytes);
      return true;
    },
  );
}
