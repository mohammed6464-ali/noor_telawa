import 'dart:convert';
import 'package:flutter/services.dart';

class BukhariHadithService {
  static const String _path =
      'assets/hadith/bukhari.json';

  /// تحميل كل أحاديث صحيح البخاري
  static Future<List<Map<String, dynamic>>> loadAll() async {
    final raw = await rootBundle.loadString(_path);
    final List data = json.decode(raw);
    return data.cast<Map<String, dynamic>>();
  }

  /// تحميل أحاديث فصل معين
  static Future<List<Map<String, dynamic>>> loadByChapter(
    int chapterNumber,
  ) async {
    final all = await loadAll();

    return all.where((h) {
      return h['Chapter_Number'] == chapterNumber;
    }).toList();
  }

  /// البحث داخل النص العربي
  static Future<List<Map<String, dynamic>>> search(
    String query,
  ) async {
    final all = await loadAll();

    return all.where((h) {
      final text = h['Arabic_Text'] ?? '';
      return text.contains(query);
    }).toList();
  }
}
