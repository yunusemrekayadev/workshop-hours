import 'booking.dart';

abstract interface class BookingRepository {
  bool get isDemo;
  String? get member;
  Stream<String?> get members;

  Future<Result<void>> signIn(String email, String password);
  Future<Result<void>> signOut();
  Future<Result<List<Equipment>>> equipment();
  Future<Result<List<TimeWindow>>> busy(String equipmentId, DateTime day);
  Future<Result<List<Reservation>>> reservations();
  Future<Result<void>> book(String equipmentId, TimeWindow window);
  Future<Result<void>> cancel(String reservationId);
}
