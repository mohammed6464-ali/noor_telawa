// ignore_for_file: unused_field

/// Legacy verse-flow reader (API Uthmani text + filtered page ranges).
///
/// Recitation / memorization navigation now opens [MushafReaderPage] instead,
/// which renders the printed Madani Mushaf (QCF V2, 604 pages) offline.
/// This file is kept only as a temporary reference and is not linked from the UI.

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_noor_telawa/services/quran_api_service.dart';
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

  late PageController _pageController;
  int _currentPageIndex = 0;

  final Map<int, String> surahText = {};
  late List<List<dynamic>> mushafPages;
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
      setState(() => loading = false);
    }
  }

  // ================= LOAD SURAH TEXT =================
  Future<void> _loadSurahText() async {
  surahText.clear();

  final apiText =
      await QuranApiService.getSurahText(widget.surahNumber);

  surahText.addAll(apiText);

  // إزالة البسملة زي ما كنت عامل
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
      return page.any((range) => range['surah'] == widget.surahNumber);
    }).toList();
  }

  // ================= HELPERS =================
  String toArabicNumber(int number) {
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return number.toString().split('').map((e) => arabic[int.parse(e)]).join();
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

  // ================= BUILD PAGE =================
  Widget buildMushafPage(List<dynamic> pageRanges, bool isFirstPageOfSurah) {
    final spans = <InlineSpan>[];

    for (final range in pageRanges) {
      if (range['surah'] != widget.surahNumber) continue;

      for (int ayah = range['start']; ayah <= range['end']; ayah++) {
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
      onTap: () => setState(() => showBottomBar = !showBottomBar),
      child: Center(
        child: AspectRatio(
          aspectRatio: 2.75 / 5.1,
          child: Stack(
            children: [
              if (isFirstPageOfSurah)
  Positioned(
    top: -8, // ⬆️ رفع بسيط لفريم أول صفحة فقط
    left: 0,
    right: 0,
    bottom: 0,
    child: Image.asset(
      'assets/img/fream_sora_new2.png',
      fit: BoxFit.contain,
    ),
  )
else
  Positioned.fill(
    child: Image.asset(
      'assets/img/fream7.png',
      fit: BoxFit.contain,
    ),
  ),


              Padding(
                padding: EdgeInsets.fromLTRB(
  28,
  isFirstPageOfSurah ? 50 : 90,
  28,
  90,
),


                child: Column(
                  children: [
                    if (isFirstPageOfSurah) ...[
                      Text(
                        widget.surahName,
                        style: const TextStyle(
                          fontFamily: 'AmiriQuran',
                          fontSize: 22,
                          color: primaryGreen,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (widget.surahNumber != 9)
                        const Text(
                          '﷽',
                          style: TextStyle(
                            fontFamily: 'AmiriQuran',
                            fontSize: 26,
                          ),
                        ),
                      const SizedBox(height: 24),
                    ],

                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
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
            ],
          ),
        ),
      ),
    );
  }

  // ================= MAIN UI =================
  @override
  Widget build(BuildContext context) {
    final isLtr = Directionality.of(context) == TextDirection.ltr;

    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: primaryGreen)),
      );
    }

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 253, 253),

      body: SafeArea(
        child: Stack(
          children: [
            PageView.builder(
  controller: _pageController,
  reverse: isLtr, // 🔥 هنا الحل
  itemCount: surahPages.length,
  itemBuilder: (context, index) {
    return buildMushafPage(surahPages[index], index == 0);
  },
),


            AnimatedPositioned(
              duration: const Duration(milliseconds: 250),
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
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Icon(Icons.play_arrow_rounded),
                    const Text('70%'),
                    IconButton(
                      icon: const Icon(Icons.menu_book_outlined),
                      onPressed: () {
                        openTafsirBottomSheet(
                          context: context,
                          surahNumber: widget.surahNumber,
                          surahName: widget.surahName,
                        );
                      },
                    ),
                    const Icon(Icons.mic_none_rounded),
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
