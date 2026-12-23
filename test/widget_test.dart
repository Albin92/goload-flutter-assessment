import 'package:flutter_test/flutter_test.dart';

import '../lib/models/challenge.dart';

void main() {
  test('Actual response shape works without success or otp', () {
    final now = DateTime.utc(2026);
    final c = Challenge.parse({
      'mobileNumber': '+9665XXXXXXXX',
      'expiresIn': 300,
      'resendAfter': 30,
    }, now);
    expect(c.expires.difference(now).inSeconds, 300);
    expect(c.resend.difference(now).inSeconds, 30);
    expect(c.preview, isNull);
  });
  test('Missing timing rejected', () {
    expect(() => Challenge.parse({}, DateTime.now()), throwsFormatException);
  });
}
