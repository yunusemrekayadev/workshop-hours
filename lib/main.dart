import 'package:flutter/material.dart';

import 'core/bootstrap.dart';
import 'core/preferences.dart';
import 'core/theme.dart';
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
        themeMode: preferences.theme,
        theme: workshopTheme(Brightness.light),
        darkTheme: workshopTheme(Brightness.dark),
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.build_circle_outlined,
              size: 56,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)!.startupError,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    ),
  );
}
