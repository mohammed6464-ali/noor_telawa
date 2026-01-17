// ignore_for_file: unused_import, unused_local_variable, unused_field

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_noor_telawa/bottom_navi.dart';
import 'package:flutter_application_noor_telawa/home_page.dart';
import 'package:flutter_application_noor_telawa/tilawa_pages/telawa_page.dart';
import '../../models/surah_model.dart';
import '../../services/quran_service.dart';

class SelectSoraPage extends StatefulWidget {
  const SelectSoraPage({super.key});

  // ===== COLORS =====
  static const Color primaryGreen = Color(0xFF1F4F4A);
  static const Color pageBg = Color(0xFFF6F6F6);

  @override
  State<SelectSoraPage> createState() => _SelectSoraPageState();
}

class _SelectSoraPageState extends State<SelectSoraPage> {
  static const Color primaryGreen = Color(0xFF1F4F4A);
  static const Color pageBg = Color(0xFFF6F6F6);

  final TextEditingController _searchCtrl = TextEditingController();
  String searchText = '';
  final String appIcon = 'assets/icon/icon.png';

  int getFirstPageOfSurah(int surahNumber, List<dynamic> pageData) {
    for (int i = 0; i < pageData.length; i++) {
      for (final range in pageData[i]) {
        if (range['surah'] == surahNumber) {
          return i + 1; // page number
        }
      }
    }
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SelectSoraPage.pageBg,
      body: SafeArea(
        child: Column(
          children: [
            // ================= HEADER =================
            SizedBox(
              height: 320,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Container(color: SelectSoraPage.pageBg),
                  ),

                  // موجة 1
                  Positioned(
                    top: -50,
                    left: -40,
                    right: -40,
                    child: Opacity(
                      opacity: 0.18,
                      child: ClipPath(
                        clipper: _WaveClipper1(),
                        child: Container(
                          height: 190,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFF1F4F4A), Color(0xFF9CD6A0)],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // موجة 2
                  Positioned(
                    top: 20,
                    left: -40,
                    right: -40,
                    child: Opacity(
                      opacity: 0.14,
                      child: ClipPath(
                        clipper: _WaveClipper2(),
                        child: Container(
                          height: 160,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFF375F4E), Color(0xFFBFE8C3)],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // ===== Top Bar =====
                  Positioned(
                    top: 10,
                    left: 18,
                    right: 18,
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios_new,
                            color: SelectSoraPage.primaryGreen,
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => MainBottomNavPage(),
                              ),
                            );
                          },
                        ),
                        //Image.asset(appIcon, width: 28),
                        const SizedBox(width: 10),
                        /*const Text(
                          'التلاوه',
                          style: TextStyle(
                            fontFamily: 'Tajawal',
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: primaryGreen,
                          ),
                        ),*/
                        const Spacer(),
                      ],
                    ),
                  ),

                  // ===== Header Card =====
                  Positioned(
                    left: 18,
                    right: 18,
                    top: 70,
                    child: Container(
                      height: 170,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF2E5B48), Color(0xFF9CD6A0)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.center, // ✅
                        children: [
                          Text(
                            'مرحبا بك',
                            textAlign: TextAlign.center, // ✅
                            style: TextStyle(
                              fontFamily: 'Tajawal',
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 14),
                          Text(
                            'اختر السورة وابدأ التلاوة',
                            textAlign: TextAlign.center, // ✅
                            style: TextStyle(
                              fontFamily: 'Tajawal',
                              fontSize: 18,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Directionality(
                textDirection: TextDirection.rtl, // 👈 المهم
                child: Container(
                  height: 54,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: primaryGreen.withOpacity(0.12),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // 🔍 أيقونة البحث (يمين)
                      const Icon(Icons.search, color: primaryGreen),
                      const SizedBox(width: 10),

                      // ✏️ حقل الإدخال
                      Expanded(
                        child: TextField(
                          controller: _searchCtrl,
                          textAlign: TextAlign.right,
                          onChanged: (v) {
                            setState(() => searchText = v.trim());
                          },
                          decoration: const InputDecoration(
                            hintText: 'ابحث عن السورة...',
                            hintStyle: TextStyle(
                              fontFamily: 'Tajawal',
                              color: Colors.black38,
                            ),
                            border: InputBorder.none,
                          ),
                          style: const TextStyle(
                            fontFamily: 'Tajawal',
                            fontSize: 16,
                          ),
                        ),
                      ),

                      // ❌ زر المسح (يبقى شمال)
                      if (searchText.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            _searchCtrl.clear();
                            setState(() => searchText = '');
                          },
                          child: const Icon(
                            Icons.close,
                            size: 20,
                            color: Colors.black45,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            const SizedBox(height: 12),

            // ================= TITLES =================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: const [
                  Text(
                    'سورة',
                    style: TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF6A8F7E),
                    ),
                  ),
                  Spacer(),
                  Text(
                    'آيات',
                    style: TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: SelectSoraPage.primaryGreen,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // ================= LIST =================
            Expanded(
              child: FutureBuilder<List<SurahModel>>(
                future: QuranService.loadSurahs(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final surahs = snapshot.data!;

                  final filteredSurahs = surahs.where((s) {
                    if (searchText.isEmpty) return true;

                    return s.titleAr.contains(searchText) ||
                        s.titleEn.toLowerCase().contains(
                          searchText.toLowerCase(),
                        );
                  }).toList();

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: filteredSurahs.length,
                    itemBuilder: (context, index) {
                      final s = filteredSurahs[index];

                      return InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () async {
                          final raw = await rootBundle.loadString(
                            'assets/quran/quran_pages.json',
                          );
                          final pageData = json.decode(raw);

                          final firstPage = getFirstPageOfSurah(
                            index + 1,
                            pageData,
                          );

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SurahReadPage(
                                surahNumber: index + 1, // رقم السورة
                                surahName: s.titleAr, // اسم السورة
                              ),
                            ),
                          );
                        },

                        child: SurahTile(
                          latin: s.titleEn,
                          arabic: s.titleAr,
                          ayat: s.count,
                          index: index + 1,
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================= LIST TILE =================
class SurahTile extends StatelessWidget {
  final String latin;
  final String arabic;
  final int ayat;
  final int index;

  const SurahTile({
    super.key,
    required this.latin,
    required this.arabic,
    required this.ayat,
    required this.index,
  });

  static const Color primaryGreen = Color(0xFF1F4F4A);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFEFEFEF),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Text(
            latin,
            style: const TextStyle(
              fontFamily: 'Tajawal',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: primaryGreen,
            ),
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                arabic,
                style: const TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: primaryGreen,
                ),
              ),
              Text(
                'آيات - ($ayat)',
                style: const TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 12,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(color: primaryGreen, width: 1.4),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$index',
              style: const TextStyle(
                fontFamily: 'Tajawal',
                fontWeight: FontWeight.w700,
                color: primaryGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ================= WAVES =================
class _WaveClipper1 extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final p = Path();
    p.lineTo(0, size.height * .55);
    p.quadraticBezierTo(
      size.width * .25,
      size.height * .40,
      size.width * .5,
      size.height * .55,
    );
    p.quadraticBezierTo(
      size.width * .75,
      size.height * .70,
      size.width,
      size.height * .52,
    );
    p.lineTo(size.width, 0);
    p.close();
    return p;
  }

  @override
  bool shouldReclip(_) => false;
}

class _WaveClipper2 extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final p = Path();
    p.lineTo(0, size.height * .60);
    p.quadraticBezierTo(
      size.width * .30,
      size.height * .78,
      size.width * .58,
      size.height * .62,
    );
    p.quadraticBezierTo(
      size.width * .82,
      size.height * .48,
      size.width,
      size.height * .62,
    );
    p.lineTo(size.width, 0);
    p.close();
    return p;
  }

  @override
  bool shouldReclip(_) => false;
}
