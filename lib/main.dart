import 'package:flutter/material.dart';

import 'core/bootstrap.dart';
import 'core/preferences.dart';
import 'l10n/app_localizations.dart';
import 'workshop_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await Preferences.load();
  try {
    final services = await bootstrapWorkshop(preferences);
    runApp(WorkshopApp(services: services));
  } on Exception {
    runApp(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: Locale(preferences.language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const _StartupError(),
      ),
    );
  }
}

class _StartupError extends StatelessWidget {
  const _StartupError();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(AppLocalizations.of(context)!.startupError),
      ),
    ),
  );
}
