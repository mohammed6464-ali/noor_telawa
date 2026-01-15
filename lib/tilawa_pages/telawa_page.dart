import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_noor_telawa/tilawa_pages/tafsier.dart';

class SurahReadPage extends StatefulWidget {
  final int surahNumber;
  final String surahName;

  const SurahReadPage({
    super.key,
    required this.surahNumber,
    required this.surahName,
  });

  @override
  State<SurahReadPage> createState() => _SurahReadPageState();
}

class _SurahReadPageState extends State<SurahReadPage> {
  bool loading = true;
  bool showBottomBar = true;
  
  // التحكم في الصفحات
  late PageController _pageController;
  int _currentPageIndex = 0;

  /// كل آيات السورة
  final Map<int, String> surahText = {};

  /// صفحات المصحف كاملة
  late List<List<dynamic>> mushafPages;

  /// صفحات السورة فقط
  late List<List<dynamic>> surahPages;

  // ================= COLORS =================
  static const Color primaryGreen = Color(0xFF1F4F4A);
  static const Color lightGreen = Color(0xFF9CD6A0);

  // ================= TAJWEED COLORS =================
  static const Color GHUNNA = Color(0xFF1E88E5);
  static const Color QALQALA = Color(0xFFD32F2F);
  static const Color MAD = Color(0xFF2E7D32);
  static const Color DEFAULT_TX = Colors.black;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _loadAll();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // ================= LOAD ALL =================
  Future<void> _loadAll() async {
    await _loadSurahText();
    await _loadPages();

    surahPages = _getSurahPages();

    if (mounted) {
      setState(() {
        loading = false;
      });
    }
  }

  // ================= LOAD SURAH TEXT =================
  Future<void> _loadSurahText() async {
    final raw = await rootBundle.loadString('assets/quran/quran_text.json');
    final List<dynamic> data = json.decode(raw);

    for (final item in data) {
      if (item['surah_number'] == widget.surahNumber) {
        surahText[item['verse_number']] = item['content'];
      }
    }

    // إزالة البسملة من نص الآية الأولى برمجياً لأننا نعرضها في الكارت العلوي
    if (widget.surahNumber != 1 && widget.surahNumber != 9) {
      final firstAyah = surahText[1];
      if (firstAyah != null) {
        surahText[1] = firstAyah
            .replaceFirst(
              RegExp(r'^بِسْمِ\s*ٱللَّهِ\s*ٱلرَّحْمَـٰنِ\s*ٱلرَّحِيمِ'),
              '',
            )
            .trim();
      }
    }
  }

  // ================= LOAD PAGES =================
  Future<void> _loadPages() async {
    final raw = await rootBundle.loadString('assets/quran/quran_pages.json');
    mushafPages = List<List<dynamic>>.from(json.decode(raw));
  }

  // ================= FILTER SURAH PAGES =================
  List<List<dynamic>> _getSurahPages() {
    return mushafPages.where((page) {
      return page.any(
        (range) => range['surah'] == widget.surahNumber,
      );
    }).toList();
  }

  // ================= HELPERS =================
  String toArabicNumber(int number) {
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return number
        .toString()
        .split('')
        .map((e) => arabic[int.parse(e)])
        .join();
  }

  TextSpan _span(String text, Color color) {
    return TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: 'AmiriQuran',
        fontSize: 17,
        height: 1.9,
        color: color,
      ),
    );
  }

  List<TextSpan> tajweedText(String ayah) {
    final spans = <TextSpan>[];
    int i = 0;

    while (i < ayah.length) {
      final c = ayah[i];
      final n = i + 1 < ayah.length ? ayah[i + 1] : '';

      if ('اوي'.contains(c)) {
        spans.add(_span(c, MAD));
        i++;
      } else if ('نم'.contains(c) && n == 'ّ') {
        spans.add(_span(c + n, GHUNNA));
        i += 2;
      } else if ('قطبجد'.contains(c) && n == 'ْ') {
        spans.add(_span(c + n, QALQALA));
        i += 2;
      } else {
        spans.add(_span(c, DEFAULT_TX));
        i++;
      }
    }
    return spans;
  }

  // ================= BUILD PAGE CONTENT =================
  Widget buildMushafPage(List<dynamic> pageRanges, bool isFirstPageOfSurah) {
    final spans = <InlineSpan>[];

    for (final range in pageRanges) {
      if (range['surah'] != widget.surahNumber) continue;

      final start = range['start'];
      final end = range['end'];

      for (int ayah = start; ayah <= end; ayah++) {
        final text = surahText[ayah];
        if (text == null || text.isEmpty) continue;

        spans.addAll(tajweedText(text));
        spans.add(
          TextSpan(
            text: ' ﴿${toArabicNumber(ayah)}﴾ ',
            style: TextStyle(
              fontFamily: 'AmiriQuran',
              fontSize: 14,
              color: primaryGreen.withOpacity(0.8),
            ),
          ),
        );
      }
    }

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => setState(() => showBottomBar = !showBottomBar),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFDFBF7),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              // ================= HEADER (CARD) =================
              Padding(
                padding: const EdgeInsets.all(20),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      colors: [primaryGreen, lightGreen],
                    ),
                  ),
                  child: Column(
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
                      // تظهر البسملة فقط في الصفحة الأولى للسورة وبشرط ألا تكون التوبة
                      if (widget.surahNumber != 9 && isFirstPageOfSurah)
                        const Column(
                          children: [
                            SizedBox(height: 10),
                            Text(
                              '﷽',
                              style: TextStyle(
                                fontFamily: 'AmiriQuran',
                                fontSize: 25,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // ================= TEXT AREA =================
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: RichText(
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.justify,
                    text: TextSpan(children: spans),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= MAIN UI =================
  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: primaryGreen)),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      body: SafeArea(
        child: Stack(
          children: [
            // عرض الصفحات
            PageView.builder(
              controller: _pageController,
              reverse: true,
              itemCount: surahPages.length,
              onPageChanged: (index) {
                setState(() {
                  _currentPageIndex = index;
                });
              },
              itemBuilder: (context, index) {
                // نمرر index == 0 للتأكد من أنها الصفحة الأولى في عرض السورة
                return buildMushafPage(surahPages[index], index == 0);
              },
            ),

            // ================= BOTTOM BAR =================
            AnimatedPositioned(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              bottom: showBottomBar ? 20 : -80,
              left: 12,
              right: 12,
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
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new,
                          color: primaryGreen),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Icon(Icons.play_arrow_rounded, color: primaryGreen),
                    const Text('70%', style: TextStyle(color: primaryGreen)),
  IconButton(
  icon: const Icon(
    Icons.menu_book_outlined,
    color: primaryGreen,
  ),
  onPressed: () {
    openTafsirBottomSheet(
      context: context,
      surahNumber: widget.surahNumber,
      surahName: widget.surahName,
    );
  },
),

                    const Icon(Icons.mic_none_rounded, color: primaryGreen),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}