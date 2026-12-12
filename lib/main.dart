// ignore_for_file: unused_import

import 'package:flutter/material.dart';
import 'package:flutter_application_noor_telawa/mushaf/reading_progress.dart';
import 'package:flutter_application_noor_telawa/tranzlate/language_provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'theme/app_theme.dart';
import 'theme/theme_provider.dart';

import 'package:flutter_application_noor_telawa/splash_page.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider.value(value: ReadingProgress.instance),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final languageProvider = context.watch<LanguageProvider>();

    return MaterialApp(
  debugShowCheckedModeBanner: false,

  // 👇👇 الحل هنا
  localizationsDelegates: const [
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],

  supportedLocales: const [
    Locale('ar'),
    Locale('en'),
  ],

  locale: context.watch<LanguageProvider>().isArabic
      ? const Locale('ar')
      : const Locale('en'),

  theme: AppTheme.lightTheme,
  darkTheme: AppTheme.darkTheme,
  themeMode: themeProvider.themeMode,
  home: const SplashPage(),
);

  }
}
