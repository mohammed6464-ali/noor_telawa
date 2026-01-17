// ignore_for_file: unused_import

import 'package:flutter/material.dart';
import 'package:flutter_application_noor_telawa/tilawa_pages/live_recorder_page.dart';
import 'package:provider/provider.dart';

import 'package:flutter_application_noor_telawa/auth_page.dart';
import 'package:flutter_application_noor_telawa/bottom_navi.dart';
import 'package:flutter_application_noor_telawa/home_page.dart';
import 'package:flutter_application_noor_telawa/qraa/qraa_page.dart';
import 'package:flutter_application_noor_telawa/tilawa_pages/select_sora.dart';
import 'package:flutter_application_noor_telawa/splash_page.dart';
import 'package:flutter_application_noor_telawa/tilawa_pages/telawa_page.dart';

import 'theme/app_theme.dart';
import 'theme/theme_provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      home: const SplashPage(), // أو SplashPage لو عندك
    );
  }
}
