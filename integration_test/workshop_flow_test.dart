import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:workshop_hours/main.dart' as app;

Future<void> waitFor(WidgetTester tester, Finder target) async {
  final deadline = Stopwatch()..start();
  while (target.evaluate().isEmpty &&
      deadline.elapsed < const Duration(seconds: 18)) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(target, findsOneWidget);
}

Future<void> tap(WidgetTester tester, Finder target) async {
  await waitFor(tester, target);
  await tester.ensureVisible(target);
  await tester.pump(const Duration(milliseconds: 350));
  await tester.tap(target);
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> signIn(WidgetTester tester) async {
  final email = find.byKey(const Key('member-email'));
  await waitFor(tester, email);
  await tester.enterText(email, 'member@example.test');
  await tester.enterText(
    find.byKey(const Key('member-password')),
    'workshop-local-only',
  );
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pump(const Duration(milliseconds: 300));
  await tap(tester, find.text('Sign in'));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const mode = String.fromEnvironment('WORKSHOP_BACKEND', defaultValue: 'demo');
  testWidgets(
    '$mode member can book a time, see it in My bookings, and cancel it',
    (tester) async {
      await app.main();
      if (mode == 'supabase') {
        // Also support re-running the test after a previous interrupted session.
        await tester.pump(const Duration(milliseconds: 500));
        final logout = find.byTooltip('Sign out');
        if (logout.evaluate().isNotEmpty) await tap(tester, logout);
        await signIn(tester);
      }
      await waitFor(tester, find.text('Equipment availability'));
      final slot = find.descendant(
        of: find.byKey(const Key('slot-0'), skipOffstage: false),
        skipOffstage: false,
        matching: find.byWidgetPredicate(
          (widget) => widget is OutlinedButton && widget.onPressed != null,
          skipOffstage: false,
        ),
      );
      await tap(tester, slot);
      await tap(tester, find.byKey(const Key('confirm-booking')));
      await waitFor(tester, find.text('Equipment reserved.'));
      await tap(tester, find.text('My bookings'));
      await waitFor(tester, find.text('Upcoming reservations'));
      await waitFor(tester, find.text('Laser cutter'));
      await tap(tester, find.text('Cancel reservation'));
      await tap(tester, find.byKey(const Key('confirm-cancel')));
      await waitFor(tester, find.text('You have no upcoming reservations.'));
      await tap(tester, find.text('Book equipment'));
      await waitFor(tester, slot);
      if (mode == 'supabase') {
        await tap(tester, find.byTooltip('Sign out'));
        await waitFor(tester, find.text('Sign in'));
      }
    },
  );
}
