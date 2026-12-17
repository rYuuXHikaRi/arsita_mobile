import 'package:arsita_mobile/ui/core/widgets/arsita_overlay_page.dart';
import 'package:arsita_mobile/ui/core/themes/app_colors.dart';
import 'package:arsita_mobile/ui/core/themes/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

GoRouter _router() => GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => context.go('/popup'),
            child: const Text('Buka'),
          ),
        ),
      ),
      routes: [
        GoRoute(
          path: 'popup',
          pageBuilder: (context, state) => ArsitaOverlayPage.build(
            key: state.pageKey,
            child: const Center(child: Text('ISI POPUP')),
          ),
        ),
      ],
    ),
  ],
);

void main() {
  testWidgets('shows the popup above the page behind it', (tester) async {
    final router = _router();
    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.lightTheme, routerConfig: router),
    );
    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();

    expect(find.text('ISI POPUP'), findsOneWidget);
    // The page below stays built because the popup is not opaque.
    expect(find.text('Buka', skipOffstage: false), findsOneWidget);
  });

  testWidgets('uses the scrim colour and a labelled barrier', (tester) async {
    final router = _router();
    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.lightTheme, routerConfig: router),
    );
    router.go('/popup');
    await tester.pumpAndSettle();

    final page = router.routerDelegate.currentConfiguration;
    expect(page.uri.path, '/popup');
    final barrier = tester.widget<ModalBarrier>(find.byType(ModalBarrier).last);
    expect(barrier.color, AppColors.scrim);
    expect(barrier.semanticsLabel, 'Tutup');
    expect(barrier.dismissible, isTrue);
  });

  testWidgets('tapping the scrim closes the popup', (tester) async {
    final router = _router();
    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.lightTheme, routerConfig: router),
    );
    router.go('/');
    await tester.pumpAndSettle();
    router.push('/popup');
    await tester.pumpAndSettle();
    expect(find.text('ISI POPUP'), findsOneWidget);

    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('ISI POPUP'), findsNothing);
  });

  testWidgets('fades in over the overlay-in duration', (tester) async {
    final router = _router();
    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.lightTheme, routerConfig: router),
    );
    router.go('/popup');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    final fade = tester.widget<FadeTransition>(
      find
          .ancestor(
            of: find.text('ISI POPUP'),
            matching: find.byType(FadeTransition),
          )
          .first,
    );
    expect(fade.opacity.value, inExclusiveRange(0, 1));
    await tester.pumpAndSettle();
  });
}
