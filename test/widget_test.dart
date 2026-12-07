import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:workshop_hours/core/bootstrap.dart';
import 'package:workshop_hours/core/preferences.dart';
import 'package:workshop_hours/features/booking/data/demo_booking_repository.dart';
import 'package:workshop_hours/features/booking/domain/booking.dart';
import 'package:workshop_hours/workshop_app.dart';

class UnavailableRepository extends DemoBookingRepository {
  UnavailableRepository(super.calendar);

  bool unavailable = false;

  @override
  Future<Result<List<TimeWindow>>> busy(
    String equipmentId,
    DateTime day,
  ) async => unavailable
      ? const Failure(BookingIssue.unavailable)
      : super.busy(equipmentId, day);
}

Future<void> tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  late WorkshopCalendar calendar;

  setUp(() {
    tz.initializeTimeZones();
    calendar = WorkshopCalendar(clock: () => DateTime.utc(2026, 12, 8, 4));
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  Future<void> open(WidgetTester tester, DemoBookingRepository repo) async {
    final services = workshopServices(repo, calendar, await Preferences.load());
    await tester.pumpWidget(WorkshopApp(services: services));
    await tester.pumpAndSettle();
  }

  testWidgets('a compact screen supports booking and cancelling', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(370, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await open(tester, DemoBookingRepository(calendar));
    final firstSlot = find.byKey(const Key('slot-0'), skipOffstage: false);
    expect(find.text('Equipment availability'), findsOneWidget);
    expect(find.text('Busy', skipOffstage: false), findsWidgets);
    await tap(tester, firstSlot);
    await tap(tester, find.byKey(const Key('confirm-booking')));
    await tap(tester, find.text('My bookings'));
    expect(find.text('Laser cutter'), findsOneWidget);
    await tap(tester, find.text('Cancel reservation'));
    await tap(tester, find.byKey(const Key('confirm-cancel')));
    expect(find.text('You have no upcoming reservations.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'stale availability stays visible with booking disabled until refresh',
    (tester) async {
      final repo = UnavailableRepository(calendar);
      await open(tester, repo);
      repo.unavailable = true;
      await tap(tester, find.byTooltip('Refresh'));
      expect(
        find.text(
          'Showing the last loaded information. Refresh to make changes.',
        ),
        findsOneWidget,
      );
      final slot = find.descendant(
        of: find.byKey(const Key('slot-0'), skipOffstage: false),
        matching: find.byType(OutlinedButton, skipOffstage: false),
        skipOffstage: false,
      );
      expect(tester.widget<OutlinedButton>(slot).onPressed, isNull);
      repo.unavailable = false;
      await tap(tester, find.text('Try again'));
      expect(tester.widget<OutlinedButton>(slot).onPressed, isNotNull);
    },
  );

  testWidgets('theme and language choices apply and persist', (tester) async {
    await open(tester, DemoBookingRepository(calendar));
    await tap(tester, find.byTooltip('Settings'));
    await tap(tester, find.text('System'));
    await tap(tester, find.text('Dark').last);
    expect(
      Theme.of(tester.element(find.text('Settings'))).brightness,
      Brightness.dark,
    );
    await tap(tester, find.text('Dark'));
    await tap(tester, find.text('Light').last);
    expect(
      Theme.of(tester.element(find.text('Settings'))).brightness,
      Brightness.light,
    );
    await tap(tester, find.text('English'));
    await tap(tester, find.text('Türkçe').last);
    expect(find.text('Ayarlar'), findsOneWidget);
    expect((await Preferences.load()).language, 'tr');
    await tap(tester, find.byTooltip('Geri'));
    expect(find.text('Ekipman müsaitliği'), findsOneWidget);
  });

  testWidgets('the sign-in gate hides workspace after signing out', (
    tester,
  ) async {
    await open(tester, DemoBookingRepository(calendar));
    await tap(tester, find.byTooltip('Sign out'));
    expect(find.text('Equipment availability'), findsNothing);
    await tap(tester, find.text('Open the demo'));
    expect(find.text('Equipment availability'), findsOneWidget);
  });
}
