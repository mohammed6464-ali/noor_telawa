import 'dart:convert';
import 'package:http/http.dart' as http;

class Mp3QuranService {
  static Future<List<dynamic>> getReciters() async {
    final res = await http.get(
      Uri.parse('https://www.mp3quran.net/api/v3/reciters?language=ar'),
    );

    final data = json.decode(res.body);
    return data['reciters'];
  }
}
