import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/booking.dart';
import '../domain/booking_repository.dart';

class SupabaseBookingRepository implements BookingRepository {
  SupabaseBookingRepository(this._client);

  final SupabaseClient _client;

  @override
  bool get isDemo => false;

  @override
  String? get member => _client.auth.currentUser?.id;

  @override
  Stream<String?> get members => _client.auth.onAuthStateChange
      .map((event) => event.session?.user.id)
      .distinct();

  @override
  Future<Result<void>> signIn(String email, String password) =>
      _request(() async {
        await _client.auth.signInWithPassword(email: email, password: password);
      });

  @override
  Future<Result<void>> signOut() =>
      _request(() => _client.auth.signOut(scope: SignOutScope.local));

  @override
  Future<Result<List<Equipment>>> equipment() => _request(() async {
    final rows = await _client
        .from('equipment')
        .select('id,kind,active')
        .order('id');
    return rows
        .where((row) => row['active'] == true)
        .map(
          (row) => Equipment(
            _string(row, 'id'),
            EquipmentKind.values.byName(_string(row, 'kind')),
          ),
        )
        .toList();
  });

  @override
  Future<Result<List<TimeWindow>>> busy(String equipmentId, DateTime day) =>
      _request(() async {
        final rows = await _client.rpc<List<Object?>>(
          'equipment_busy',
          params: {
            'p_equipment_id': equipmentId,
            'p_day': day.toIso8601String().split('T').first,
          },
        );
        return rows.map((row) {
          if (row is! Map<String, Object?>) {
            throw const BookingException(BookingIssue.invalid);
          }
          return _window(row);
        }).toList();
      });

  @override
  Future<Result<List<Reservation>>> reservations() => _request(() async {
    final rows = await _client
        .from('reservations')
        .select('id,equipment_id,starts_at,ends_at')
        .gt('ends_at', DateTime.now().toUtc().toIso8601String())
        .order('starts_at');
    return rows
        .map(
          (row) => Reservation(
            _string(row, 'id'),
            _string(row, 'equipment_id'),
            _window(row),
          ),
        )
        .toList();
  });

  @override
  Future<Result<void>> book(String equipmentId, TimeWindow window) =>
      _request(() async {
        await _client.from('reservations').insert({
          'equipment_id': equipmentId,
          'starts_at': window.startsAt.toUtc().toIso8601String(),
          'ends_at': window.endsAt.toUtc().toIso8601String(),
        });
      });

  @override
  Future<Result<void>> cancel(String reservationId) => _request(() async {
    final deleted = await _client
        .from('reservations')
        .delete()
        .eq('id', reservationId)
        .select('id')
        .maybeSingle();
    if (deleted == null) throw const BookingException(BookingIssue.invalid);
  });

  static String _string(Map<String, Object?> row, String key) {
    final value = row[key];
    if (value is String && value.isNotEmpty) return value;
    throw const BookingException(BookingIssue.invalid);
  }

  static TimeWindow _window(Map<String, Object?> row) {
    final start = DateTime.parse(_string(row, 'starts_at')).toUtc();
    final end = DateTime.parse(_string(row, 'ends_at')).toUtc();
    if (!start.isBefore(end)) {
      throw const BookingException(BookingIssue.invalid);
    }
    return TimeWindow(start, end);
  }

  Future<Result<T>> _request<T>(Future<T> Function() operation) async {
    try {
      return Success(await operation().timeout(const Duration(seconds: 12)));
    } on BookingException catch (error) {
      return Failure(error.issue);
    } on AuthException catch (error) {
      return Failure(switch (error.code) {
        'invalid_credentials' ||
        'email_not_confirmed' => BookingIssue.credentials,
        'session_not_found' ||
        'refresh_token_not_found' => BookingIssue.session,
        _ => BookingIssue.unavailable,
      });
    } on PostgrestException catch (error) {
      return Failure(switch (error.code) {
        '23P01' || '40P01' => BookingIssue.conflict,
        'PGRST301' || 'PGRST303' => BookingIssue.session,
        '42501' || '23503' || '23514' => BookingIssue.invalid,
        _ => BookingIssue.unavailable,
      });
    } on ArgumentError {
      return const Failure(BookingIssue.invalid);
    } on FormatException {
      return const Failure(BookingIssue.invalid);
    } on SocketException {
      return const Failure(BookingIssue.unavailable);
    } on Exception {
      return const Failure(BookingIssue.unavailable);
    }
  }
}
