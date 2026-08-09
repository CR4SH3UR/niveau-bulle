import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n/app_localizations.dart';
import 'level_page.dart';
import 'locale_controller.dart';

const String _localeKey = 'locale';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF0B0E11),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Locale sauvegardée, chargée avant le premier rendu pour éviter un clignotement.
  final prefs = await SharedPreferences.getInstance();
  final String? code = prefs.getString(_localeKey);
  final Locale? initial =
      (code == 'fr' || code == 'en') ? Locale(code!) : null;

  runApp(NiveauBulleApp(initialLocale: initial));
}

class NiveauBulleApp extends StatefulWidget {
  const NiveauBulleApp({super.key, this.initialLocale});

  final Locale? initialLocale;

  @override
  State<NiveauBulleApp> createState() => _NiveauBulleAppState();
}

class _NiveauBulleAppState extends State<NiveauBulleApp> {
  Locale? _locale;

  @override
  void initState() {
    super.initState();
    _locale = widget.initialLocale;
  }

  Future<void> _setLocale(Locale? locale) async {
    setState(() => _locale = locale);
    final prefs = await SharedPreferences.getInstance();
    if (locale == null) {
      await prefs.remove(_localeKey);
    } else {
      await prefs.setString(_localeKey, locale.languageCode);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LocaleController(
      locale: _locale,
      setLocale: _setLocale,
      child: MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        debugShowCheckedModeBanner: false,
        locale: _locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF0B0E11),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF24E070),
            brightness: Brightness.dark,
          ),
        ),
        home: const LevelPage(),
      ),
    );
  }
}
