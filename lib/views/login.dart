import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../controllers/auth.dart';
import '../widgets/common.dart';

class Login extends StatefulWidget {
  const Login({super.key});
  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  String number = '';
  @override
  Widget build(BuildContext context) {
    final a = context.watch<Auth>();
    final phone = number.replaceFirst(RegExp(r'^0'), '');
    return page(context, [
      art('login', MediaQuery.sizeOf(context).height * .40),
      title(a.tr('Receive Your Package', 'استلم طردك')),
      Text(
        a.tr('Safe & Sound', 'بأمان'),
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: mint,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
      Text(
        a.tr(
          'Enter your Saudi mobile number to sign in or create an account.',
          'أدخل رقم جوالك السعودي لتسجيل الدخول.',
        ),
      ),
      Directionality(
        textDirection: TextDirection.ltr,
        child: TextField(
          enabled: !a.busy,
          keyboardType: TextInputType.phone,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
          decoration: const InputDecoration(
            prefixText: '+966  ',
            hintText: '5XXXXXXXX',
            border: OutlineInputBorder(),
          ),
          onChanged: (v) => setState(() => number = v),
        ),
      ),
      action(
        a.tr('Continue →', 'متابعة'),
        RegExp(r'^5[0-9]{8}$').hasMatch(phone)
            ? () => a.send('+966$phone')
            : null,
      ),
      Text(
        a.tr(
          'By continuing, you agree to our Terms of Service and Privacy Policy.',
          'بالمتابعة توافق على شروط الخدمة وسياسة الخصوصية.',
        ),
        textAlign: TextAlign.center,
      ),
    ]);
  }
}

class Verification extends StatefulWidget {
  const Verification({super.key});
  @override
  State<Verification> createState() => _VerificationState();
}

class _VerificationState extends State<Verification> {
  late final challenge = context.read<Auth>().challenge!;
  late final Timer timer;
  String digits = '';
  int left(DateTime time) =>
      (time.difference(DateTime.now()).inMilliseconds / 1000)
          .ceil()
          .clamp(0, 86400)
          .toInt();
  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || challenge.preview == null) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Test OTP: ${challenge.preview}'),
          duration: const Duration(seconds: 10),
        ),
      );
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = context.watch<Auth>();
    final seconds = left(challenge.expires), wait = left(challenge.resend);
    final clock =
        '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, "0")}';
    void clear() => ScaffoldMessenger.of(context).clearSnackBars();
    return page(context, [
      art('otp', MediaQuery.sizeOf(context).height * .29),
      title(a.tr('Verify Phone Number', 'تحقق من رقم الجوال')),
      TextButton(
        onPressed: a.busy
            ? null
            : () {
                clear();
                a.phone();
              },
        child: Text('${challenge.phone}  ·  ${a.tr("Edit", "تعديل")}'),
      ),
      // One input supports pasting all six digits. Boxes mirror the field.
      Directionality(
        textDirection: TextDirection.ltr,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Row(
              children: [
                for (int i = 0; i < 6; i++)
                  Expanded(
                    child: Container(
                      alignment: Alignment.center,
                      height: 56,
                      margin: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: i == digits.length
                            ? const Color(0xffd7ffed)
                            : const Color(0xfff1f3f5),
                      ),
                      child: Text(
                        i < digits.length ? digits[i] : '',
                        style: const TextStyle(fontSize: 22),
                      ),
                    ),
                  ),
              ],
            ),
            Opacity(
              opacity: 0,
              alwaysIncludeSemantics: true,
              child: TextField(
                enabled: !a.busy,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                decoration: const InputDecoration(labelText: 'OTP'),
                onChanged: (s) => setState(() => digits = s),
              ),
            ),
          ],
        ),
      ),
      Text(
        seconds == 0
            ? a.tr('Code expired', 'انتهت صلاحية الرمز')
            : a.tr('Code expires in $clock', 'تنتهي الصلاحية خلال $clock'),
        textAlign: TextAlign.center,
      ),
      action(
        a.tr('Verify & Continue →', 'تحقق ومتابعة'),
        digits.length == 6 && seconds > 0
            ? () {
                clear();
                a.verify(digits);
              }
            : null,
      ),
      TextButton(
        onPressed: wait > 0 || a.busy
            ? null
            : () {
                clear();
                a.send(challenge.phone);
              },
        child: Text(
          a.tr('Resend OTP', 'إعادة الإرسال') + (wait > 0 ? ' ($wait)' : ''),
        ),
      ),
    ]);
  }
}
