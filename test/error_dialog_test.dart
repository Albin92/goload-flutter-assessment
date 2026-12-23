import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goload/controllers/auth.dart';
import 'package:goload/main.dart';
import 'package:goload/services/auth_api.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('Connection dialog dismisses and repeats only for a new error', (
    tester,
  ) async {
    final auth = Auth()..stage = Stage.phone;
    addTearDown(auth.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: auth,
        child: const MaterialApp(home: Root()),
      ),
    );
    await tester.pumpAndSettle();

    Future<void> failOffline() => auth.run(() async {
      throw const SocketException('Network is unreachable');
    });

    for (var i = 0; i < 2; i++) {
      await failOffline();
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.textContaining('No internet connection'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    }

    await auth.run(
      () async =>
          throw ApiError('Server is busy. Please try again in a moment.'),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Server is busy'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await auth.run(() async => throw TimeoutException('Test timeout'));
    await tester.pumpAndSettle();
    expect(find.textContaining('request timed out'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
