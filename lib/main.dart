import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:trip/l10n/app_localizations.dart';
import 'package:trip/screens/splash_screen.dart';
import 'package:trip/theme/app_theme.dart';
import 'providers/trip_provider.dart';
import 'providers/language_provider.dart';
import 'router.dart';
import 'l10n/l10n.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => TripProvider()),
      ],
      child: const TripsApp(),
    ),
  );
}

class TripsApp extends StatelessWidget {
  const TripsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, langProvider, _) {
        return MaterialApp(
          title: 'Trip',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.theme,
          locale: langProvider.locale,
          supportedLocales: L10n.all,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          onGenerateRoute: AppRouter.generateRoute,
          home: const SplashScreen(),
        );
      },
    );
  }
}
