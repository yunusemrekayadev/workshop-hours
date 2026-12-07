import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/booking.dart';
import '../domain/booking_repository.dart';

typedef SessionState = ({String? member, bool pending, BookingIssue? issue});

class SessionCubit extends Cubit<SessionState> {
  SessionCubit(this._repository)
    : super((member: _repository.member, pending: false, issue: null)) {
    _subscription = _repository.members.listen(
      (member) {
        if (member != state.member) {
          emit((member: member, pending: false, issue: null));
        }
      },
      onError: (Object _) => emit((
        member: state.member,
        pending: false,
        issue: BookingIssue.unavailable,
      )),
    );
  }

  final BookingRepository _repository;
  late final StreamSubscription<String?> _subscription;

  Future<void> signIn(String email, String password) =>
      _run(() => _repository.signIn(email, password));

  Future<void> signOut() => _run(_repository.signOut);

  Future<void> _run(Future<Result<void>> Function() operation) async {
    if (state.pending) return;
    emit((member: state.member, pending: true, issue: null));
    final result = await operation();
    if (isClosed) return;
    emit((
      member: _repository.member,
      pending: false,
      issue: switch (result) {
        Failure(:final issue) => issue,
        Success() => null,
      },
    ));
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    await super.close();
  }
}
