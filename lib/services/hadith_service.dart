import 'dart:convert';
import 'package:flutter/services.dart';

class HadithService {
  static Future<List<Map<String, dynamic>>> loadNawawiHadith() async {
    final raw = await rootBundle.loadString(
      'assets/hadith/40_nawawi.json',
    );

    final List data = json.decode(raw);
    return data.cast<Map<String, dynamic>>();
  }
}
