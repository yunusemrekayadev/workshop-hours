import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import 'core/preferences.dart';
import 'core/theme.dart';
import 'features/booking/domain/booking_repository.dart';
import 'features/booking/presentation/availability_page.dart';
import 'features/booking/presentation/reservations_page.dart';
import 'features/booking/presentation/session_cubit.dart';
import 'features/booking/presentation/settings_page.dart';
import 'features/booking/presentation/workshop_shell.dart';
import 'l10n/app_localizations.dart';

class WorkshopApp extends StatefulWidget {
  const WorkshopApp({required this.services, super.key});
  final GetIt services;

  @override
  State<WorkshopApp> createState() => _WorkshopAppState();
}

class _WorkshopAppState extends State<WorkshopApp> {
  late final _router = GoRouter(
    routes: [
      ShellRoute(
        builder: (context, state, child) => WorkshopShell(
          services: widget.services,
          showReservations: state.uri.path == '/bookings',
          child: child,
        ),
        routes: [
          GoRoute(path: '/', builder: (_, _) => const AvailabilityPage()),
          GoRoute(
            path: '/bookings',
            builder: (_, _) => const ReservationsPage(),
          ),
        ],
      ),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsPage()),
    ],
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) => PreferencesCubit(widget.services<Preferences>()),
      ),
      BlocProvider(
        create: (_) => SessionCubit(widget.services<BookingRepository>()),
      ),
    ],
    child: BlocBuilder<PreferencesCubit, Preferences>(
      builder: (context, preferences) => MaterialApp.router(
        debugShowCheckedModeBanner: false,
        routerConfig: _router,
        onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale(preferences.language),
        themeMode: preferences.theme,
        theme: workshopTheme(Brightness.light),
        darkTheme: workshopTheme(Brightness.dark),
      ),
    ),
  );
}
