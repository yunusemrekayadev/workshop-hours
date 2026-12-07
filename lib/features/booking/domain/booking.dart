import 'package:timezone/timezone.dart' as tz;

enum EquipmentKind { laser, printer, bench }

class Equipment {
  const Equipment(this.id, this.kind);

  final String id;
  final EquipmentKind kind;
}

class TimeWindow {
  const TimeWindow(this.startsAt, this.endsAt);

  final DateTime startsAt;
  final DateTime endsAt;

  bool overlaps(TimeWindow other) =>
      startsAt.isBefore(other.endsAt) && other.startsAt.isBefore(endsAt);
}

class Reservation {
  const Reservation(this.id, this.equipmentId, this.window);

  final String id;
  final String equipmentId;
  final TimeWindow window;
}

class WorkshopCalendar {
  WorkshopCalendar({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  static const daysInAdvance = 13;
  static const durations = [30, 60, 90];

  final DateTime Function() _clock;
  final tz.Location _venue = tz.getLocation('Europe/Istanbul');

  DateTime get now => _clock();
  DateTime get today => dateOf(now);

  tz.TZDateTime local(DateTime value) => tz.TZDateTime.from(value, _venue);

  DateTime dateOf(DateTime value) {
    final date = local(value);
    return DateTime.utc(date.year, date.month, date.day);
  }

  DateTime at(DateTime day, int minutes) => tz.TZDateTime(
    _venue,
    day.year,
    day.month,
    day.day,
    minutes ~/ 60,
    minutes % 60,
  );

  bool canBrowse(DateTime day) {
    final first = today;
    return !day.isBefore(first) &&
        !day.isAfter(first.add(const Duration(days: daysInAdvance)));
  }

  Iterable<TimeWindow> windows(DateTime day, int minutes) sync* {
    if (!canBrowse(day) || !durations.contains(minutes)) return;
    final instant = now;
    for (var start = 9 * 60; start + minutes <= 18 * 60; start += 30) {
      final from = at(day, start);
      if (from.isAfter(instant)) {
        yield TimeWindow(from, at(day, start + minutes));
      }
    }
  }

  bool isBookable(TimeWindow selection) {
    final minutes = selection.endsAt.difference(selection.startsAt).inMinutes;
    return windows(dateOf(selection.startsAt), minutes).any(
      (slot) =>
          slot.startsAt.isAtSameMomentAs(selection.startsAt) &&
          slot.endsAt.isAtSameMomentAs(selection.endsAt),
    );
  }
}

enum BookingIssue { conflict, credentials, session, invalid, unavailable }

class BookingException implements Exception {
  const BookingException(this.issue);

  final BookingIssue issue;
}

sealed class Result<T> {
  const Result();
}

final class Success<T> extends Result<T> {
  const Success(this.value);

  final T value;
}

final class Failure<T> extends Result<T> {
  const Failure(this.issue);

  final BookingIssue issue;
}
