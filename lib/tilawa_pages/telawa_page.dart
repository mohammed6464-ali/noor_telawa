// ignore_for_file: unused_import

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_noor_telawa/tilawa_pages/tafsier.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SurahReadPage extends StatefulWidget {
  final int surahIndex;
  final String surahName;
  final int ayatCount;

  const SurahReadPage({
    super.key,
    required this.surahIndex,
    required this.surahName,
    required this.ayatCount,
  });

  @override
  State<SurahReadPage> createState() => _SurahReadPageState();
}

class _SurahReadPageState extends State<SurahReadPage> {
  // ================= BASMALA HELPERS =================

String normalizeArabic(String text) {
  // إزالة التشكيل
  final tashkeel = RegExp(
    r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED]',
  );
  text = text.replaceAll(tashkeel, '');

  // إزالة التطويل
  text = text.replaceAll('ـ', '');

  // إزالة المسافات
  text = text.replaceAll(' ', '');

  return text;
}

bool isBasmalaLine(String line) {
  final normalized = normalizeArabic(line);
  return normalized.contains('بسماللهالرحمنالرحيم');
}

  // ================= UI COLORS =================
  static const Color primaryGreen = Color(0xFF1F4F4A);
  static const Color lightGreen   = Color(0xFF9CD6A0);
  static const Color bgColor      = Color(0xFFF7F7F7);

  // ================= TAJWEED COLORS (المطلوب فقط) =================
  static const Color GHUNNA     = Color(0xFF1E88E5); // غنة
  static const Color QALQALA    = Color(0xFFD32F2F); // قلقلة
  static const Color MAD_LAZIM  = Color(0xFF2E7D32); // مد لازم فقط
  static const Color DEFAULT_TX = Colors.black;

  List<String> surahAyat = [];
  int highlightedAyah = -1;

  /// فهارس بداية السور (حفص – عثماني)
  static const List<int> ayahStartIndex = [
    0, 7, 293, 493, 669, 789, 954, 1160, 1235, 1364, 1473, 1596,
    1707, 1750, 1802, 1901, 2029, 2141, 2250, 2348, 2483, 2595,
    2673, 2791, 2855, 2932, 3159, 3252, 3340, 3409, 3469, 3503,
    3533, 3606, 3660, 3705, 3788, 3970, 4058, 4133, 4218, 4272,
    4325, 4414, 4473, 4510, 4545, 4583, 4612, 4630, 4675, 4735,
    4784, 4846, 4901, 4979, 5075, 5104, 5126, 5150, 5163, 5177,
    5188, 5199, 5217, 5229, 5241, 5271, 5323, 5375, 5419, 5447,
    5475, 5496, 5551, 5591, 5622, 5673, 5716, 5758, 5800, 5829,
    5848, 5884, 5909, 5931, 5948, 5967, 5993, 6023, 6043, 6058,
    6079, 6090, 6098, 6106, 6125, 6130, 6138, 6146, 6157, 6163,
    6171, 6179, 6188, 6193, 6197, 6204, 6207, 6213, 6216, 6221,
    6225, 6230, 6236,
  ];

  @override
  void initState() {
    super.initState();
    loadSurah();
    //loadLastAyah();
  }

  // ================= HELPERS =================
  String toArabicNumber(int number) {
    const arabic = ['٠','١','٢','٣','٤','٥','٦','٧','٨','٩'];
    return number.toString().split('').map((e) => arabic[int.parse(e)]).join();
  }
String cleanAyah(String line) {
  final parts = line.split('|');
  if (parts.length < 3) return '';

  String ayah = parts[2].trim();

  // ✂️ قصّ البسملة لو كانت في أول السطر
  ayah = ayah.replaceFirst(
    RegExp(r'^بِسْمِ\s*ٱللَّهِ\s*ٱلرَّحْمَـٰنِ\s*ٱلرَّحِيمِ\s*'),
    '',
  ).trim();

  return ayah;
}

Future<void> loadSurah() async {
  final text = await rootBundle.loadString('assets/quran/quran-uthmani.txt');
  final allLines = text.split('\n');

  final start = ayahStartIndex[widget.surahIndex - 1];
  final end = start + widget.ayatCount;

  // جيب الآيات بعددها الصح
  List<String> ayat = allLines
      .sublist(start, end)
      .map(cleanAyah)
      .where((a) => a.isNotEmpty)
      .toList();

  // ✅ احذف البسملة من النص فقط (في كل السور ما عدا الفاتحة والتوبة)
  if (widget.surahIndex != 1 && widget.surahIndex != 9) {
    if (ayat.isNotEmpty && isBasmalaLine(ayat[0])) {
      ayat.removeAt(0);
    }
  }

  setState(() {
    surahAyat = ayat;
  });
}

  TextSpan _span(String text, Color color) {
    return TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: 'AmiriQuran',
        fontSize: 28,
        height: 2.3,
        color: color,
      ),
    );
  }

 List<TextSpan> tajweedText(String ayah) {
  final List<TextSpan> spans = [];
  int i = 0;

  while (i < ayah.length) {
    final c  = ayah[i];
    final n1 = i + 1 < ayah.length ? ayah[i + 1] : '';

    // ===== أي مد (ا / و / ي) =====
    if (c == 'ا' || c == 'و' || c == 'ي') {
      spans.add(_span(c, MAD_LAZIM)); // أخضر
      i++;
      continue;
    }

    // ===== غنة (نّ / مّ) =====
    if ((c == 'ن' || c == 'م') && n1.contains('ّ')) {
      spans.add(_span(c + n1, GHUNNA));
      i += 2;
      continue;
    }

    // ===== قلقلة (قطبجد + سكون فقط) =====
    if ('قطبجد'.contains(c) && n1 == 'ْ') {
      spans.add(_span(c + n1, QALQALA));
      i += 2;
      continue;
    }

    // ===== حرف عادي =====
    spans.add(_span(c, DEFAULT_TX));
    i++;
  }

  return spans;
}



  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            // TOP BAR
            Padding(
  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
  child: Row(
    children: [
      IconButton(
        icon: const Icon(
          Icons.arrow_back_ios_new,
          color: primaryGreen,
        ),
        onPressed: () {
          Navigator.pop(context);
        },
      ),
      const SizedBox(width: 8),
      const Text(
        'AI-tilawa',
        style: TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: primaryGreen,
        ),
      ),
      const Spacer(),
    ],
  ),
),


            // HEADER
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                height: 170,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: const LinearGradient(
                    colors: [primaryGreen, lightGreen],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.surahName,
                      style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Surah (${widget.ayatCount}) Ayat',
                      style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 16,
                        color: Colors.white70,
                      ),
                    ),
                    const Spacer(),
                    // بسم الله منفصلة وغير ملوّنة
                    const Center(
                      child: Text(
                        '﷽',
                        style: TextStyle(
                          fontFamily: 'AmiriQuran',
                          fontSize: 28,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

// ================= ACTION BAR =================
Padding(
  padding: const EdgeInsets.symmetric(horizontal: 20),
  child: Container(
    height: 54,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(30),
      boxShadow: [
        BoxShadow(
          color: primaryGreen.withOpacity(0.15),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    ),child: Row(
  mainAxisAlignment: MainAxisAlignment.spaceAround,
  children: [
    // ▶️ تشغيل الصوت (لسه فاضي)
    IconButton(
      icon: const Icon(
        Icons.play_arrow_rounded,
        size: 30,
        color: primaryGreen,
      ),
      onPressed: () {
        // TODO: تشغيل الصوت
      },
    ),

    // نسبة التقدم
    const Text(
      '70%',
      style: TextStyle(
        fontFamily: 'Tajawal',
        fontWeight: FontWeight.w700,
        fontSize: 16,
        color: primaryGreen,
      ),
    ),

    // 📖 فتح التفسير
    IconButton(
      icon: const Icon(
        Icons.menu_book_outlined,
        size: 26,
        color: primaryGreen,
      ),
      onPressed: () {
        openTafsirBottomSheet(
          context: context,
          surahNumber: widget.surahIndex,
          surahName: widget.surahName,
        );
      },
    ),

    // 🎤 التسجيل (لسه فاضي)
    IconButton(
      icon: const Icon(
        Icons.mic_none_rounded,
        size: 26,
        color: primaryGreen,
      ),
      onPressed: () {
        // TODO: تسجيل الصوت
      },
    ),
  ],
),

  ),
),


            const SizedBox(height: 18),

            // SURAH TEXT
            Expanded(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                child: RichText(
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.justify,
                  text: TextSpan(
                    children: List.generate(surahAyat.length, (index) {
                      return TextSpan(
                        children: [
                          ...tajweedText(surahAyat[index]),
                          TextSpan(
                            text: ' ﴿${toArabicNumber(index + 1)}﴾ ',
                            style: TextStyle(
                              fontFamily: 'AmiriQuran',
                              fontSize: 22,
                              color: primaryGreen.withOpacity(0.75),
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
