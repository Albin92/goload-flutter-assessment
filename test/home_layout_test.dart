import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:goload/controllers/auth.dart';
import 'package:goload/views/home.dart';

void main() {
  for (final size in [const Size(390, 844), const Size(360, 780)]) {
    testWidgets('Home fits and navigation works at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => Auth()..language = 'en',
          child: const MaterialApp(home: Scaffold(body: Home())),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Select Purpose'), findsOneWidget);
      expect(find.text('Refer & Earn'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Image &&
              w.image is AssetImage &&
              (w.image as AssetImage).assetName == 'assets/home_city.png',
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Image &&
              w.image is AssetImage &&
              (w.image as AssetImage).assetName == 'assets/referral_gift.png',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Logout'), findsOneWidget);
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.text('Select Purpose'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
