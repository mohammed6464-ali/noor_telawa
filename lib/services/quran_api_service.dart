import 'dart:convert';
import 'package:http/http.dart' as http;

class QuranApiService {
  static const String _baseUrl =
      'https://api.quran.com/api/v4/quran/verses/uthmani';

  static Future<Map<int, String>> getSurahText(int surahNumber) async {
    final uri = Uri.parse(
      '$_baseUrl?chapter_number=$surahNumber&per_page=300',
    );

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Failed to load Quran text');
    }

    final data = json.decode(response.body);
    final verses = data['verses'] as List;

    final Map<int, String> surahText = {};

    for (final verse in verses) {
      final verseKey = verse['verse_key']; // "2:1"

      if (verseKey == null) continue;

      final ayahNumber =
          int.parse(verseKey.toString().split(':')[1]);

      surahText[ayahNumber] = verse['text_uthmani'];
    }

    return surahText;
  }
}
