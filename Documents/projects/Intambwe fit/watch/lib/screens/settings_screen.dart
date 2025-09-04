import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/settings.dart';
import '../l10n/generated/app_localizations.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final i18n = AppLocalizations.of(context)!;
    final settings = context.watch<SettingsProvider>();
    final code = settings.locale?.languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(i18n.settings),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(8),
        children: [
          ListTile(title: Text(i18n.language)),
          RadioListTile<String?>(
            value: null,
            groupValue: code,
            onChanged: (v) => settings.setLocale(v),
            title: Text(i18n.systemDefault),
          ),
          RadioListTile<String?>(
            value: 'en',
            groupValue: code,
            onChanged: (v) => settings.setLocale(v),
            title: Text(i18n.english),
          ),
          RadioListTile<String?>(
            value: 'rw',
            groupValue: code,
            onChanged: (v) => settings.setLocale(v),
            title: Text(i18n.kinyarwanda),
          ),
        ],
      ),
    );
  }
}

