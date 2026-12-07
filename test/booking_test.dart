import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:workshop_hours/features/booking/data/demo_booking_repository.dart';
import 'package:workshop_hours/features/booking/domain/booking.dart';
import 'package:workshop_hours/features/booking/presentation/booking_cubit.dart';

class RacingRepository extends DemoBookingRepository {
  RacingRepository(super.calendar);

  final initial = Completer<Result<List<TimeWindow>>>();
  var calls = 0;

  @override
  Future<Result<List<TimeWindow>>> busy(String equipmentId, DateTime day) {
    calls++;
    return calls == 1 ? initial.future : super.busy(equipmentId, day);
  }
}

class ConflictRepository extends DemoBookingRepository {
  ConflictRepository(super.calendar);

  @override
  Future<Result<void>> book(String equipmentId, TimeWindow window) async {
    await super.book(equipmentId, window);
    return const Failure(BookingIssue.conflict);
  }
}

void main() {
  late WorkshopCalendar calendar;

  setUp(() {
    tz.initializeTimeZones();
    calendar = WorkshopCalendar(clock: () => DateTime.utc(2026, 12, 8, 4));
  });

  test('venue time uses Istanbul and each valid duration fits within opening hours', () {
    final day = calendar.today;
    expect(calendar.at(day, 540).toUtc(), DateTime.utc(2026, 12, 8, 6));
    expect(calendar.windows(day, 30), hasLength(18));
    expect(calendar.windows(day, 60), hasLength(17));
    final windows = calendar.windows(day, 90);
    expect(windows, hasLength(16));
    expect(calendar.local(windows.last.endsAt).hour, 18);
    expect(calendar.canBrowse(day.add(const Duration(days: 13))), isTrue);
    expect(calendar.windows(day.add(const Duration(days: 14)), 60), isEmpty);
  });

  test(
    'civil date changes at Istanbul midnight and elapsed starts are excluded',
    () {
      final afterMidnight = WorkshopCalendar(
        clock: () => DateTime.utc(2026, 12, 8, 22),
      );
      expect(afterMidnight.today, DateTime.utc(2026, 12, 9));
      final atTen = WorkshopCalendar(clock: () => DateTime.utc(2026, 12, 8, 7));
      expect(
        atTen.local(atTen.windows(atTen.today, 30).first.startsAt).minute,
        30,
      );
      expect(atTen.windows(atTen.today, 17), isEmpty);
    },
  );

  test('touching windows do not conflict while a partial overlap does', () {
    final day = calendar.today;
    TimeWindow window(int start, int end) =>
        TimeWindow(calendar.at(day, start), calendar.at(day, end));
    expect(window(540, 600).overlaps(window(600, 660)), isFalse);
    expect(window(540, 600).overlaps(window(570, 630)), isTrue);
    expect(calendar.isBookable(window(545, 605)), isFalse);
    expect(calendar.isBookable(window(540, 600)), isTrue);
  });

  test(
    'the demo releases cancelled reservations and blocks overlaps',
    () async {
      final repo = DemoBookingRepository(calendar);
      final window = calendar.windows(calendar.today, 60).first;
      const machine = 'laser-cutter';
      expect(await repo.book(machine, window), isA<Success<void>>());
      expect(await repo.book(machine, window), isA<Failure<void>>());
      final records =
          (await repo.reservations() as Success<List<Reservation>>).value;
      expect(records, hasLength(1));
      expect(await repo.cancel(records.single.id), isA<Success<void>>());
      expect(await repo.book(machine, window), isA<Success<void>>());
    },
  );

  test(
    'a late result for a previous date cannot overwrite the selected day',
    () async {
      final repository = RacingRepository(calendar);
      final cubit = BookingCubit(repository, calendar);
      addTearDown(cubit.close);
      final first = cubit.start();
      await Future<void>.delayed(Duration.zero);
      final day = calendar.today.add(const Duration(days: 2));
      await cubit.selectDay(day);
      expect(cubit.state.ready, isTrue);
      expect(cubit.state.day, day);
      repository.initial.complete(const Success([]));
      await first;
      expect(cubit.state.day, day);
      expect(cubit.state.busy, isNotEmpty);
    },
  );

  test('a conflicting submission refreshes availability before enabling new writes', () async {
    final cubit = BookingCubit(ConflictRepository(calendar), calendar);
    addTearDown(cubit.close);
    await cubit.start();
    final slot = calendar.windows(cubit.state.day, 60).first;
    final conflict = expectLater(
      cubit.stream,
      emitsThrough(
        predicate<BookingState>(
          (state) =>
              state.issue == BookingIssue.conflict &&
              state.loading &&
              !state.ready,
        ),
      ),
    );
    await cubit.book(cubit.state.equipment!, slot);
    await conflict;
    expect(cubit.state.ready, isTrue);
    expect(cubit.state.busy.any(slot.overlaps), isTrue);
  });
}
