import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/booking.dart';
import '../domain/booking_repository.dart';

enum BookingNotice { reserved, cancelled }

class BookingState {
  const BookingState({
    required this.day,
    this.catalogue = const [],
    this.equipment,
    this.duration = 60,
    this.busy = const [],
    this.reservations = const [],
    this.ready = false,
    this.loading = false,
    this.sending = false,
    this.issue,
    this.notice,
  });

  final DateTime day;
  final List<Equipment> catalogue;
  final Equipment? equipment;
  final int duration;
  final List<TimeWindow> busy;
  final List<Reservation> reservations;
  final bool ready;
  final bool loading;
  final bool sending;
  final BookingIssue? issue;
  final BookingNotice? notice;

  BookingState copy({
    DateTime? day,
    List<Equipment>? catalogue,
    Equipment? equipment,
    int? duration,
    List<TimeWindow>? busy,
    List<Reservation>? reservations,
    bool? ready,
    bool? loading,
    bool? sending,
    BookingIssue? issue,
    BookingNotice? notice,
  }) => BookingState(
    day: day ?? this.day,
    catalogue: catalogue ?? this.catalogue,
    equipment: equipment ?? this.equipment,
    duration: duration ?? this.duration,
    busy: busy ?? this.busy,
    reservations: reservations ?? this.reservations,
    ready: ready ?? this.ready,
    loading: loading ?? this.loading,
    sending: sending ?? this.sending,
    issue: issue,
    notice: notice,
  );
}

class BookingCubit extends Cubit<BookingState> {
  BookingCubit(this._repository, this.calendar)
    : super(BookingState(day: calendar.today.add(const Duration(days: 1))));

  final BookingRepository _repository;
  final WorkshopCalendar calendar;
  int _request = 0;

  Future<void> start() async {
    final request = ++_request;
    emit(state.copy(loading: true));
    final result = await _repository.equipment();
    if (!_current(request)) return;
    switch (result) {
      case Failure(:final issue):
        emit(state.copy(loading: false, ready: false, issue: issue));
      case Success(:final value):
        final ordered = [...value]
          ..sort((a, b) => a.kind.index.compareTo(b.kind.index));
        emit(
          state.copy(
            catalogue: ordered,
            equipment: ordered.firstOrNull,
            loading: false,
          ),
        );
        await refresh();
    }
  }

  Future<void> selectEquipment(Equipment selection) async {
    if (state.sending || selection.id == state.equipment?.id) return;
    emit(state.copy(equipment: selection, ready: false, busy: const []));
    await refresh();
  }

  Future<void> selectDay(DateTime day) async {
    if (state.sending || !calendar.canBrowse(day) || day == state.day) return;
    emit(state.copy(day: day, ready: false, busy: const []));
    await refresh();
  }

  void changeDuration(int minutes) {
    if (state.sending || !WorkshopCalendar.durations.contains(minutes)) return;
    emit(state.copy(duration: minutes, issue: state.issue));
  }

  Future<void> refresh({BookingIssue? issue, BookingNotice? notice}) async {
    if (state.sending) return;
    final request = ++_request;
    if (!calendar.canBrowse(state.day)) {
      emit(state.copy(day: calendar.today, busy: const []));
    }
    final equipment = state.equipment;
    emit(state.copy(loading: true, ready: false, issue: issue, notice: notice));
    final busy = equipment == null
        ? Future.value(const Success<List<TimeWindow>>([]))
        : _repository.busy(equipment.id, state.day);
    final own = _repository.reservations();
    final busyResult = await busy;
    final ownResult = await own;
    if (!_current(request)) return;
    if ((busyResult, ownResult) case (
      Success(value: final blocks),
      Success(value: final records),
    )) {
      emit(
        state.copy(
          busy: blocks,
          reservations: records,
          ready: true,
          loading: false,
        ),
      );
      return;
    }
    final loadIssue = switch ((busyResult, ownResult)) {
      (Failure(issue: final issue), _) ||
      (_, Failure(issue: final issue)) => issue,
      _ => BookingIssue.unavailable,
    };
    emit(state.copy(loading: false, issue: loadIssue));
  }

  Future<void> book(Equipment equipment, TimeWindow window) async {
    if (!_canWrite ||
        state.equipment?.id != equipment.id ||
        calendar.dateOf(window.startsAt) != state.day) {
      return;
    }
    if (!calendar.isBookable(window) || state.busy.any(window.overlaps)) {
      emit(state.copy(issue: BookingIssue.invalid));
      return;
    }
    await _write(
      () => _repository.book(equipment.id, window),
      BookingNotice.reserved,
    );
  }

  Future<void> cancel(Reservation reservation) async {
    if (!_canWrite || !reservation.window.startsAt.isAfter(calendar.now)) {
      return;
    }
    await _write(
      () => _repository.cancel(reservation.id),
      BookingNotice.cancelled,
    );
  }

  bool get _canWrite => state.ready && !state.loading && !state.sending;
  bool _current(int revision) => !isClosed && revision == _request;

  Future<void> _write(
    Future<Result<void>> Function() submit,
    BookingNotice notice,
  ) async {
    emit(state.copy(sending: true));
    final result = await submit();
    if (isClosed) return;
    emit(state.copy(sending: false, ready: false));
    switch (result) {
      case Failure(:final issue):
        await refresh(issue: issue);
      case Success():
        await refresh(notice: notice);
    }
  }
}
