import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final name in [
    'logo',
    'language',
    'move',
    'instant',
    'scheduled',
    'login',
    'otp',
    'fast',
    'later',
    'recovery',
  ]) {
    test('Loads assets/$name.png', () async {
      final bytes = await rootBundle.load('assets/$name.png');
      final codec = await ui.instantiateImageCodec(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      );
      final frame = await codec.getNextFrame();
      expect(frame.image.width, greaterThan(0));
      frame.image.dispose();
      codec.dispose();
    });
  }
}
