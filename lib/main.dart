import 'package:flutter/widgets.dart';

import 'l10n/app_localizations.dart';

void main() {
  runApp(const DaVinciSenseApp());
}

class DaVinciSenseApp extends StatelessWidget {
  const DaVinciSenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      title: 'Da Vinci Sense',
      color: const Color(0xFFF7F4EC),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) {
        final l10n = AppLocalizations.of(context);
        return ColoredBox(
          color: const Color(0xFFF7F4EC),
          child: Center(
            child: Text(
              l10n?.appName ?? 'Da Vinci Sense',
              style: const TextStyle(
                color: Color(0xFF2C2218),
                fontFamily: 'CormorantGaramond',
                fontSize: 28,
              ),
            ),
          ),
        );
      },
    );
  }
}
