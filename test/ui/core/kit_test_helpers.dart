import 'package:arsita_mobile/ui/core/themes/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Phone size used by every "small screen" kit test (`.agents/rules/ui-design.md`).
const Size smallPhone = Size(320, 568);

/// Text scale used by every "small screen" kit test.
const double largeTextScale = 1.3;

/// Pumps [child] under the app theme at [size] and [textScale] and fails the
/// test if any layout overflow was reported.
Future<void> pumpKit(
  WidgetTester tester,
  Widget child, {
  Size size = const Size(390, 844),
  double textScale = 1.0,
  bool disableAnimations = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: disableAnimations,
        ),
        child: app!,
      ),
      home: Scaffold(body: child),
    ),
  );
  await tester.pump();
  expect(tester.takeException(), isNull, reason: 'layout overflow or error');
}

/// [pumpKit] at 320x568 with text scale 1.3.
Future<void> pumpKitSmall(WidgetTester tester, Widget child) =>
    pumpKit(tester, child, size: smallPhone, textScale: largeTextScale);
