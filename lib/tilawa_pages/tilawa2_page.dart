// ignore_for_file: unused_import

/*
============================================================
SurahReadPage - Noor Telawa
------------------------------------------------------------
✔ Header PNG full width (shorter height)
✔ Horizontal mushaf-like pagination (PageView RTL)
✔ Each page fills available height and ends by full ayah only
✔ No ayah clipping at bottom (uses LayoutBuilder exact height)
✔ Tajweed coloring preserved
✔ Ayah numbering preserved and correct
✔ Basmala appears ONLY on first page (separate widget)
✔ Action bar fixed at bottom (icons restored)
============================================================
*/

/*import 'package:flutter/material.dart';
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
  // ============================================================
  // ================= TEXT METRICS (VERY IMPORTANT) ============
  // ============================================================

  // ✅ عدّل دول براحتك:
  static const double _quranFontSize = 24; // حجم نص القرآن
  static const double _quranLineHeight = 2.2; // تباعد السطور
  static const double _ayahNumberFontSize = 18; // رقم الآية

  static const double _basmalaFontSize = 28; // حجم البسملة (منفصلة)
  static const double _basmalaLineHeight = 1.2;

  // ============================================================
  // ================= UI COLORS ================================
  // ============================================================

  static const Color primaryGreen = Color(0xFF1F4F4A);
  static const Color bgColor = Color(0xFFF7F7F7);

  // ============================================================
  // ================= TAJWEED COLORS ===========================
  // ============================================================

  static const Color GHUNNA = Color(0xFF1E88E5);
  static const Color QALQALA = Color(0xFFD32F2F);
  static const Color MAD_LAZIM = Color(0xFF2E7D32);
  static const Color DEFAULT_TX = Colors.black;

  // ============================================================
  // ================= DATA =====================================
  // ============================================================

  List<String> surahAyat = [];
  List<List<int>> pageAyahIndexes = [];

  // Keep last measured sizes to avoid rebuilding pages too often
  double? _lastMaxWidth;
  double? _lastPageHeight;

  // ============================================================
  // ================= SURAH START INDEX =========================
  // ============================================================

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

  // ============================================================
  // ================= INIT =====================================
  // ============================================================

  @override
  void initState() {
    super.initState();
    _loadSurah();
  }

  // ============================================================
  // ================= HELPERS ==================================
  // ============================================================

  String toArabicNumber(int number) {
    const arabic = ['٠','١','٢','٣','٤','٥','٦','٧','٨','٩'];
    return number.toString().split('').map((e) => arabic[int.parse(e)]).join();
  }

  String _cleanAyah(String line) {
    final parts = line.split('|');
    if (parts.length < 3) return '';
    return parts[2].trim();
  }

  // ============================================================
  // ================= LOAD SURAH ================================
  // ============================================================

  Future<void> _loadSurah() async {
    final text = await rootBundle.loadString('assets/quran/quran-uthmani.txt');
    final allLines = text.split('\n');

    final start = ayahStartIndex[widget.surahIndex - 1];
    final end = start + widget.ayatCount;

    final ayat = allLines
        .sublist(start, end)
        .map(_cleanAyah)
        .where((a) => a.isNotEmpty)
        .toList();

    setState(() {
      surahAyat = ayat;
    });
  }

  // ============================================================
  // ================= TAJWEED TEXT ==============================
  // ============================================================

  TextSpan _span(String text, Color color) {
    return TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: 'AmiriQuran',
        fontSize: _quranFontSize,
        height: _quranLineHeight,
        color: color,
      ),
    );
  }

  List<TextSpan> tajweedText(String ayah) {
    final spans = <TextSpan>[];
    int i = 0;

    while (i < ayah.length) {
      final c = ayah[i];
      final n1 = i + 1 < ayah.length ? ayah[i + 1] : '';

      // مد (ا/و/ي)
      if (c == 'ا' || c == 'و' || c == 'ي') {
        spans.add(_span(c, MAD_LAZIM));
        i++;
        continue;
      }

      // غنة (نّ/مّ)
      if ((c == 'ن' || c == 'م') && n1 == 'ّ') {
        spans.add(_span(c + n1, GHUNNA));
        i += 2;
        continue;
      }

      // قلقلة (قطبجد + سكون)
      if ('قطبجد'.contains(c) && n1 == 'ْ') {
        spans.add(_span(c + n1, QALQALA));
        i += 2;
        continue;
      }

      spans.add(_span(c, DEFAULT_TX));
      i++;
    }

    return spans;
  }

  // ============================================================
  // ================= PAGINATION ================================
  // ============================================================

  static const double _headerHeight = 100;
  static const double _actionBarHeight = 54;
  static const double _actionBarMargin = 10;

  static const double _pageHorizontalPad = 22;

  static const double _pageTopPad = 6;
  static const double _pageBottomPad = 6;

  static const double _ayahGap = 8;

  static const double _basmalaTopPad = 6;
  static const double _basmalaBottomPad = 10;

  static const double _extraSafety = 6; // هامش أمان ضد القص

  double _measureTextHeight({
    required String text,
    required double maxWidth,
    required double fontSize,
    required double height,
    TextAlign align = TextAlign.justify,
  }) {
    final painter = TextPainter(
      textDirection: TextDirection.rtl,
      textAlign: align,
      maxLines: null,
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'AmiriQuran',
          fontSize: fontSize,
          height: height,
        ),
      ),
    )..layout(maxWidth: maxWidth);

    return painter.height;
  }

  void _buildPagesExact({
    required double pageViewHeight,
    required double maxWidth,
  }) {
    pageAyahIndexes.clear();
    if (surahAyat.isEmpty) return;

    // ✅ الارتفاع الحقيقي المتاح للنص داخل الصفحة
    // داخل كل صفحة عندنا:
    // - padding فوق وتحت
    // - وفي أول صفحة: بسملة + padding فوق وتحت
    final basmalaH = _measureTextHeight(
      text: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
      maxWidth: maxWidth,
      fontSize: _basmalaFontSize,
      height: _basmalaLineHeight,
      align: TextAlign.center,
    );

    final firstPageTextMaxH = pageViewHeight
        - (_pageTopPad + _pageBottomPad)
        - (basmalaH + _basmalaTopPad + _basmalaBottomPad)
        - _extraSafety;

    final otherPageTextMaxH = pageViewHeight
        - (_pageTopPad + _pageBottomPad)
        - _extraSafety;

    int i = 0;

    List<int> packPage(double maxH) {
      final page = <int>[];
      double used = 0;

      while (i < surahAyat.length) {
        final numberedPlain =
            '${surahAyat[i]} ﴿${toArabicNumber(i + 1)}﴾';

        final h = _measureTextHeight(
          text: numberedPlain,
          maxWidth: maxWidth,
          fontSize: _quranFontSize,
          height: _quranLineHeight,
          align: TextAlign.justify,
        );

        final needed = h + _ayahGap;

        // لو مش هيدخل والصفحة فيها محتوى -> اقفل الصفحة عند آية كاملة ✅
        if (used + needed > maxH && page.isNotEmpty) {
          break;
        }

        // لو الصفحة فاضية والآية كبيرة قوي -> دخلها غصب (نادر)
        if (used + needed > maxH && page.isEmpty) {
          page.add(i);
          i++;
          break;
        }

        page.add(i);
        used += needed;
        i++;
      }

      return page;
    }

    // الصفحة الأولى
    // الصفحة الأولى
final p0 = packPage(firstPageTextMaxH);
if (p0.isNotEmpty) {
  pageAyahIndexes.add(p0);
}

// باقي الصفحات
while (i < surahAyat.length) {
  final currentPage = packPage(otherPageTextMaxH);

  if (currentPage.isEmpty) break;

  // ================================
  // 🔥 FIX: منع الصفحات الفاضية
  // ================================
  if (currentPage.length == 1 &&
      pageAyahIndexes.isNotEmpty &&
      pageAyahIndexes.last.length > 1) {

    // حاول ناخد آية من الصفحة اللي قبلها
    final lastPage = pageAyahIndexes.last;
    final movedAyah = lastPage.removeLast();

    // رجّع مؤشر i خطوة
    i = movedAyah;

    // أعد بناء الصفحة الحالية
    final retryPage = packPage(otherPageTextMaxH);

    if (retryPage.isNotEmpty) {
      pageAyahIndexes.add(retryPage);
      continue;
    } else {
      // لو فشل، رجّع الوضع زي ما كان
      lastPage.add(movedAyah);
      pageAyahIndexes.add(currentPage);
    }
  } else {
    pageAyahIndexes.add(currentPage);
  }
}

  }

  // ============================================================
  // ================= ACTION BAR (ICONS) ========================
  // ============================================================

  Widget _buildActionBar() {
    return Container(
      height: _actionBarHeight,
      margin: const EdgeInsets.all(_actionBarMargin),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: primaryGreen.withOpacity(0.12),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          // ▶️ تشغيل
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

          // نسبة (اختياري)
          const Text(
            '70%',
            style: TextStyle(
              fontFamily: 'Tajawal',
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: primaryGreen,
            ),
          ),

          // 📖 تفسير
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

          // 🎤 تسجيل
          IconButton(
            icon: const Icon(
              Icons.mic_none_rounded,
              size: 26,
              color: primaryGreen,
            ),
            onPressed: () {
              // TODO: تسجيل
            },
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ================= UI BUILD =================================
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            // =========================
            // HEADER PNG
            // =========================
            SizedBox(
              height: _headerHeight,
              width: double.infinity,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Image.asset(
                    'assets/img/header2.png',
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: _headerHeight,
                  ),
                  Text(
                    widget.surahName,
                    style: const TextStyle(
                      fontFamily: 'AmiriQuran',
                      fontSize: 28,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            // =========================
            // PAGE VIEW AREA (EXACT HEIGHT)
            // =========================
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final pageViewHeight = constraints.maxHeight;
                  final maxWidth =
                      MediaQuery.of(context).size.width - (_pageHorizontalPad * 2);

                  // ✅ ابني الصفحات فقط إذا القياسات اتغيرت
                  final needRebuild = _lastMaxWidth != maxWidth ||
                      _lastPageHeight != pageViewHeight ||
                      pageAyahIndexes.isEmpty;

                  if (needRebuild && surahAyat.isNotEmpty) {
                    _lastMaxWidth = maxWidth;
                    _lastPageHeight = pageViewHeight;

                    _buildPagesExact(
                      pageViewHeight: pageViewHeight,
                      maxWidth: maxWidth,
                    );
                  }

                  if (surahAyat.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (pageAyahIndexes.isEmpty) {
                    // لحظيًّا لحد ما يجهز
                    return const Center(child: CircularProgressIndicator());
                  }

                  return PageView.builder(
                    reverse: true,
                    itemCount: pageAyahIndexes.length,
                    itemBuilder: (context, pageIndex) {
                      final indexes = pageAyahIndexes[pageIndex];

                      return Column(
                        children: [
                          // =========================
                          // BASMALA منفصلة (FIRST PAGE ONLY)
                          // =========================
                          if (pageIndex == 0)
                            const Padding(
                              padding: EdgeInsets.only(
                                top: _basmalaTopPad,
                                bottom: _basmalaBottomPad,
                              ),
                              child: Text(
                                'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'AmiriQuran',
                                  fontSize: _basmalaFontSize,
                                  height: _basmalaLineHeight,
                                  color: Colors.black,
                                ),
                              ),
                            )
                          else
                            const SizedBox(height: _pageTopPad),

                          // =========================
                          // QURAN TEXT (FILLS PAGE)
                          // =========================
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                _pageHorizontalPad,
                                0,
                                _pageHorizontalPad,
                                _pageBottomPad,
                              ),
                              child: RichText(
                                textDirection: TextDirection.rtl,
                                textAlign: TextAlign.justify,
                                text: TextSpan(
                                  children: indexes.expand((i) {
                                    return [
                                      ...tajweedText(surahAyat[i]),
                                      TextSpan(
                                        text: ' ﴿${toArabicNumber(i + 1)}﴾ ',
                                        style: TextStyle(
                                          fontFamily: 'AmiriQuran',
                                          fontSize: _ayahNumberFontSize,
                                          color: primaryGreen,
                                        ),
                                      ),
                                    ];
                                  }).toList(),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),

            // =========================
            // ACTION BAR (ICONS RESTORED)
            // =========================
            _buildActionBar(),
          ],
        ),
      ),
    );
  }
}
*/