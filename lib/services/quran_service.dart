import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/surah_model.dart';

class QuranService {
  static Future<List<SurahModel>> loadSurahs() async {
    final data =
        await rootBundle.loadString('assets/quran/surah.json');
    final List<dynamic> jsonResult = json.decode(data);
    return jsonResult
        .map((e) => SurahModel.fromJson(e))
        .toList();
  }
}
