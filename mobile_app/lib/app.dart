import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/home_screen.dart';
import 'services/storage_service.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class PlantWhispererApp extends StatefulWidget {
  const PlantWhispererApp({super.key});

  @override
  State<PlantWhispererApp> createState() => _PlantWhispererAppState();
}

class _PlantWhispererAppState extends State<PlantWhispererApp> {
  String _locale = 'en';
  @override
  void initState() {
    super.initState();
    _locale = StorageService.getLanguage();
  }

  void _changeLanguage(String newLocale) {
    setState(() {
      _locale = newLocale;
    });
    StorageService.setLanguage(newLocale);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PlantWhisperer Lite',
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('hi'),
        Locale('te'),
        Locale('ta'),
        Locale('mr'),
        Locale('bn'),
      ],
      locale: Locale(_locale),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: HomeScreen(onLanguageChange: _changeLanguage),
    );
  }
}
