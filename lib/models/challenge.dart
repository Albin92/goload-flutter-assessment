import 'package:flutter/foundation.dart';

// Two separate deadlines prevent the countdown drifting while backgrounded.
class Challenge {
  final String phone;
  final DateTime expires, resend;
  final String? preview;
  Challenge(this.phone, this.expires, this.resend, this.preview);
  factory Challenge.parse(Map<String, dynamic> data, DateTime now) {
    final phone = data['mobileNumber'],
        lifetime = data['expiresIn'],
        delay = data['resendAfter'];
    if (phone is! String ||
        phone.isEmpty ||
        lifetime is! int ||
        delay is! int) {
      throw const FormatException();
    }
    return Challenge(
      phone,
      now.add(Duration(seconds: lifetime)),
      now.add(Duration(seconds: delay)),
      kDebugMode ? data['otp']?.toString() : null,
    );
  }
}
