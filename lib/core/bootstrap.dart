import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timezone/data/latest_all.dart' as tz;

import '../features/booking/data/demo_booking_repository.dart';
import '../features/booking/data/supabase_booking_repository.dart';
import '../features/booking/domain/booking.dart';
import '../features/booking/domain/booking_repository.dart';
import 'preferences.dart';

GetIt workshopServices(
  BookingRepository repository,
  WorkshopCalendar calendar,
  Preferences preferences,
) => GetIt.asNewInstance()
  ..registerSingleton<BookingRepository>(repository)
  ..registerSingleton<WorkshopCalendar>(calendar)
  ..registerSingleton<Preferences>(preferences);

Future<GetIt> bootstrapWorkshop(Preferences preferences) async {
  tz.initializeTimeZones();
  final calendar = WorkshopCalendar();
  const mode = String.fromEnvironment('WORKSHOP_BACKEND', defaultValue: 'demo');
  if (mode == 'demo') {
    return workshopServices(
      DemoBookingRepository(calendar),
      calendar,
      preferences,
    );
  }

  const configuredUrl = String.fromEnvironment('SUPABASE_URL');
  const key = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
  final url = Uri.tryParse(configuredUrl);
  const localHosts = {'10.0.2.2', '127.0.0.1', 'localhost'};
  if (mode != 'supabase' ||
      !key.startsWith('sb_publishable_') ||
      url == null ||
      url.host.isEmpty ||
      (url.scheme != 'https' &&
          !(kDebugMode &&
              url.scheme == 'http' &&
              localHosts.contains(url.host)))) {
    throw const BookingException(BookingIssue.invalid);
  }
  final supabase = await Supabase.initialize(
    url: configuredUrl,
    publishableKey: key,
    debug: false,
    authOptions: const FlutterAuthClientOptions(
      detectSessionInUri: false,
      localStorage: _SecureSession(configuredUrl),
    ),
  );
  return workshopServices(
    SupabaseBookingRepository(supabase.client),
    calendar,
    preferences,
  );
}

class _SecureSession extends LocalStorage {
  const _SecureSession(this.url);

  final String url;
  static const _storage = FlutterSecureStorage();
  String get _key => 'workshop.supabase.session:$url';

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasAccessToken() => _storage.containsKey(key: _key);

  @override
  Future<String?> accessToken() => _storage.read(key: _key);

  @override
  Future<void> removePersistedSession() => _storage.delete(key: _key);

  @override
  Future<void> persistSession(String persistSessionString) =>
      _storage.write(key: _key, value: persistSessionString);
}
