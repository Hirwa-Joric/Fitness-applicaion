import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/auth.dart';
import 'providers/session.dart';
import 'providers/routines.dart';
import 'providers/exercises.dart';
import 'providers/settings.dart';
import 'l10n/generated/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/fallback_localizations.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const WatchApp());
}

class WatchApp extends StatelessWidget {
  const WatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProxyProvider<AuthProvider, SessionProvider>(
          create: (context) => SessionProvider(Provider.of(context, listen: false)),
          update: (context, auth, previous) => previous ?? SessionProvider(auth),
        ),
        ChangeNotifierProxyProvider<AuthProvider, WatchRoutinesProvider>(
          create: (context) => WatchRoutinesProvider(Provider.of(context, listen: false)),
          update: (context, auth, previous) => previous ?? WatchRoutinesProvider(auth),
        ),
        ChangeNotifierProxyProvider<AuthProvider, WatchExercisesProvider>(
          create: (context) => WatchExercisesProvider(Provider.of(context, listen: false)),
          update: (context, auth, previous) => previous ?? WatchExercisesProvider(auth),
        ),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          final settings = context.watch<SettingsProvider>();
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Intambwere',
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF16A34A)),
              useMaterial3: true,
              visualDensity: VisualDensity.compact,
            ),
            darkTheme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF10B981),
                brightness: Brightness.dark,
              ),
              useMaterial3: true,
              visualDensity: VisualDensity.compact,
            ),
            themeMode: ThemeMode.dark,
            locale: settings.locale,
            localizationsDelegates: const [
              // App strings
              AppLocalizations.delegate,
              // Fallback English delegates for Kinyarwanda so Material/Cupertino don't crash
              rwMaterialLocalizationDelegate,
              rwWidgetsLocalizationDelegate,
              rwCupertinoLocalizationDelegate,
              // Default Flutter delegates
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en'),
              Locale('rw'),
            ],
            home: auth.isAuth ? const HomeScreen() : const AuthScreen(),
          );
        },
      ),
    );
  }
}
