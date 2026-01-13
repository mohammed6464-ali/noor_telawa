// ignore_for_file: unused_import

import 'package:flutter/material.dart';
import 'package:flutter_application_noor_telawa/auth_page.dart';
import 'package:flutter_application_noor_telawa/bottom_navi.dart';
import 'package:flutter_application_noor_telawa/home_page.dart';
import 'package:flutter_application_noor_telawa/tilawa_pages/select_sora.dart';
import 'package:flutter_application_noor_telawa/splash_page.dart';
import 'package:flutter_application_noor_telawa/tilawa_pages/telawa_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const SplashPage(),
    );
  }
}
