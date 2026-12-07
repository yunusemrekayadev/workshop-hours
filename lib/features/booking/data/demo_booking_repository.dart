import 'dart:async';

import '../domain/booking.dart';
import '../domain/booking_repository.dart';

class DemoBookingRepository implements BookingRepository {
  DemoBookingRepository(this.calendar);

  static const _catalogue = [
    Equipment('laser-cutter', EquipmentKind.laser),
    Equipment('3d-printer', EquipmentKind.printer),
    Equipment('assembly-bench', EquipmentKind.bench),
  ];

  final WorkshopCalendar calendar;
  final _members = StreamController<String?>.broadcast(sync: true);
  final _records = <String, Reservation>{};
  int _nextId = 0;
  String? _member = 'demo';

  @override
  bool get isDemo => true;

  @override
  String? get member => _member;

  @override
  Stream<String?> get members => _members.stream;

  @override
  Future<Result<void>> signIn(String email, String password) async {
    _member = 'demo';
    _members.add(_member);
    return const Success(null);
  }

  @override
  Future<Result<void>> signOut() async {
    _member = null;
    _members.add(null);
    return const Success(null);
  }

  @override
  Future<Result<List<Equipment>>> equipment() async =>
      const Success(_catalogue);

  Iterable<TimeWindow> _busy(String equipmentId, DateTime day) sync* {
    final firstBusyMinute = equipmentId == 'laser-cutter' ? 660 : 840;
    yield TimeWindow(
      calendar.at(day, firstBusyMinute),
      calendar.at(day, firstBusyMinute + 90),
    );
    for (final record in _records.values) {
      if (record.equipmentId == equipmentId &&
          calendar.dateOf(record.window.startsAt) == day) {
        yield record.window;
      }
    }
  }

  @override
  Future<Result<List<TimeWindow>>> busy(
    String equipmentId,
    DateTime day,
  ) async => Success(_busy(equipmentId, day).toList());

  @override
  Future<Result<List<Reservation>>> reservations() async {
    final active =
        _records.values
            .where((record) => record.window.endsAt.isAfter(calendar.now))
            .toList()
          ..sort((a, b) => a.window.startsAt.compareTo(b.window.startsAt));
    return Success(active);
  }

  @override
  Future<Result<void>> book(String equipmentId, TimeWindow window) async {
    if (_member == null) return const Failure(BookingIssue.session);
    if (!_catalogue.any((item) => item.id == equipmentId) ||
        !calendar.isBookable(window)) {
      return const Failure(BookingIssue.invalid);
    }
    if (_busy(
      equipmentId,
      calendar.dateOf(window.startsAt),
    ).any(window.overlaps)) {
      return const Failure(BookingIssue.conflict);
    }
    final id = 'demo-${++_nextId}';
    _records[id] = Reservation(id, equipmentId, window);
    return const Success(null);
  }

  @override
  Future<Result<void>> cancel(String reservationId) async {
    if (_member == null) return const Failure(BookingIssue.session);
    final record = _records[reservationId];
    if (record == null || !record.window.startsAt.isAfter(calendar.now)) {
      return const Failure(BookingIssue.invalid);
    }
    _records.remove(reservationId);
    return const Success(null);
  }
}
