import 'dart:convert';
import 'package:flutter/services.dart';

class QcfHelper {
  QcfHelper._();

  static Map<String, dynamic>? _data;

  static Future<void> init() async {
    if (_data != null) return;

    final raw = await rootBundle.loadString(
      'assets/quran/qcf.json', // عدّل المسار حسب مكان الملف عندك
    );
    _data = json.decode(raw) as Map<String, dynamic>;
  }

  static String getVerseQcf(int surah, int ayah) {
    final key = '$surah:$ayah';
    final v = _data?[key];
    return v is String ? v : '';
  }
}
