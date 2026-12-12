// ignore_for_file: unused_import

import 'package:flutter/material.dart';
import 'package:flutter_application_noor_telawa/tranzlate/tr.dart';
import 'package:provider/provider.dart';

import 'package:flutter_application_noor_telawa/hasn_muslim/list_hesn.dart';
import 'package:flutter_application_noor_telawa/mushaf/mushaf_models.dart';
import 'package:flutter_application_noor_telawa/mushaf/mushaf_reader_page.dart';
import 'package:flutter_application_noor_telawa/mushaf/mushaf_repository.dart';
import 'package:flutter_application_noor_telawa/mushaf/reading_progress.dart';
import 'package:flutter_application_noor_telawa/mushaf/widgets/mushaf_ornaments.dart';
import 'package:flutter_application_noor_telawa/qraa/qraa_page.dart';
import 'package:flutter_application_noor_telawa/tilawa_pages/select_sora.dart';


class QuranHomePage extends StatelessWidget {
  const QuranHomePage({super.key});

  // ================== COLORS ==================
  static const Color primaryGreen = Color(0xFF1F4F4A);
  static const Color pageBg = Color(0xFFF6F6F6);
  static const Color subTextColor = Color(0xFF6F8F8A);

  // ================== ASSETS ==================
  final String headerBg = 'assets/img/home.jpg';

  final String iconTilawa = 'assets/icon/islamc.png';
  final String iconHefz = 'assets/icon/moshaf.png';
  final String iconTajweed = 'assets/icon/cresent.png';
  final String iconReaders = 'assets/icon/star.png';

  final String appIcon = 'assets/icon/icon.png';

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr, // أو ltr
      child: Scaffold(
        backgroundColor: pageBg,
        body: SafeArea(
          top: false,
          bottom: false,
          child: Column(
            children: [
              // ================= HEADER =================
              SizedBox(
                height: 330,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: Image.asset(headerBg, fit: BoxFit.cover),
                    ),
      
                    Positioned(
                      top: 56,
                      left: 20,
                      child: Container(
                        width: 48,
                        height: 48,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.92),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Image.asset(appIcon),
                      ),
                    ),
      
                    Positioned(
                      left: 22,
                      right: 22,
                      bottom: -18,
                      child: const _ContinueReadingCard(),
                    ),
                  ],
                ),
              ),
      
              const SizedBox(height: 42),
      
              // ================= GRID =================
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Column(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(
                              child: _BigCard(
                                dark: true,
                                title: tr(
                                  context,
                                  'Recitation & Tajweed',
                                  'التلاوة والترتيل',
                                ),
                                subtitle: tr(
                                  context,
                                  'Begin your journey with Qur’an recitation',
                                  'انطلق في تلاوة القرآن الكريم',
                                ),
                                iconAsset: iconTilawa,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const SelectSoraPage(),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: _BigCard(
                                dark: false,
                                title: tr(
                                  context,
                                  'Memorization',
                                  'الحفظ',
                                ),
                                subtitle: tr(
                                  context,
                                  'Start memorizing the Qur’an step by step',
                                  'ابدأ بحفظ القرآن خطوة بخطوة',
                                ),
                                iconAsset: iconHefz,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const SelectSoraPage(),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(
                              child: _BigCard(
                                dark: false,
                                title: tr(
                                  context,
                                  'Prophetic Sunnah',
                                  'السنة النبوية',
                                ),
                                subtitle: tr(
                                  context,
                                  'Explore Hadiths and Daily Supplications',
                                  'تعرف على الأحاديث والأذكار',
                                ),
                                iconAsset: iconTajweed,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const HesnMuslim(),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: _BigCard(
                                dark: true,
                                title: tr(
                                  context,
                                  'Reciters Library',
                                  'مكتبة القرّاء',
                                ),
                                subtitle: tr(
                                  context,
                                  'Choose a reciter and learn recitation fundamentals',
                                  'اختر القارئ وتعلّم أصول التلاوة',
                                ),
                                iconAsset: iconReaders,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const SelectReaderPage(),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ================== CONTINUE READING ==================
class _ContinueReadingCard extends StatefulWidget {
  const _ContinueReadingCard();

  @override
  State<_ContinueReadingCard> createState() => _ContinueReadingCardState();
}

class _ContinueReadingCardState extends State<_ContinueReadingCard> {
  static const Color primaryGreen = Color(0xFF1F4F4A);

  MushafIndex? _index;
  int _page = 1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final progress = ReadingProgress.instance;
    await progress.load();
    final index = await MushafRepository.instance.index();
    if (!mounted) return;
    setState(() {
      _index = index;
      _page = progress.lastPage ?? 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final index = _index;
    final surahName = index == null
        ? tr(context, 'Al-Fatihah', 'الفاتحة')
        : index.surahOfPage(_page).nameAr;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MushafReaderPage(initialPage: _page),
              ),
            );
            if (mounted) _load();
          },
          child: Container(
            height: 62,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.menu_book_rounded, color: primaryGreen),
                const Spacer(),
                Flexible(
                  child: Text(
                    tr(context, 'Surah $surahName', 'سورة $surahName'),
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: primaryGreen,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  tr(
                    context,
                    'Page ${toArabicDigits(_page)}',
                    'صفحة ${toArabicDigits(_page)}',
                  ),
                  style: TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 14,
                    color: primaryGreen.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ================== BIG CARD ==================
class _BigCard extends StatelessWidget {
  final bool dark;
  final String title;
  final String subtitle;
  final String iconAsset;
  final VoidCallback onTap;

  const _BigCard({
    required this.dark,
    required this.title,
    required this.subtitle,
    required this.iconAsset,
    required this.onTap,
  });

  static const Color primaryGreen = Color(0xFF1F4F4A);
  static const Color subTextColor = Color(0xFF6F8F8A);

  @override
  Widget build(BuildContext context) {
    final bg = dark ? primaryGreen : Colors.white;
    final titleColor = dark ? Colors.white : primaryGreen;
    final subColor = dark ? Colors.white70 : subTextColor;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.10),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(
                  iconAsset,
                  width: 46,
                  height: 46,
                  color: dark ? Colors.white : null,
                ),
                const Spacer(),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: titleColor,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    subtitle,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 14,
                      color: subColor,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
