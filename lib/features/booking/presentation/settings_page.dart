import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/preferences.dart';
import '../../../l10n/app_localizations.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final values = context.watch<PreferencesCubit>().state;
    final preferences = context.read<PreferencesCubit>();

    Future<void> save(Future<bool> change) async {
      if (await change || !context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(text.preferenceError)));
    }

    return Scaffold(
      appBar: AppBar(title: Text(text.settings)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              DropdownMenu<ThemeMode>(
                key: ValueKey(values.theme),
                expandedInsets: EdgeInsets.zero,
                label: Text(text.appearance),
                initialSelection: values.theme,
                dropdownMenuEntries: [
                  DropdownMenuEntry(
                    value: ThemeMode.system,
                    label: text.system,
                  ),
                  DropdownMenuEntry(value: ThemeMode.light, label: text.light),
                  DropdownMenuEntry(value: ThemeMode.dark, label: text.dark),
                ],
                onSelected: (theme) async {
                  if (theme != null) await save(preferences.setTheme(theme));
                },
              ),
              const SizedBox(height: 18),
              DropdownMenu<String>(
                key: ValueKey(values.language),
                expandedInsets: EdgeInsets.zero,
                label: Text(text.language),
                initialSelection: values.language,
                dropdownMenuEntries: const [
                  DropdownMenuEntry(value: 'en', label: 'English'),
                  DropdownMenuEntry(value: 'tr', label: 'Türkçe'),
                ],
                onSelected: (code) async {
                  if (code != null) await save(preferences.setLanguage(code));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
