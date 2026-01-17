// ignore_for_file: unused_import

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_noor_telawa/hasn_muslim/list_hesn.dart';
import 'hadith_details_page.dart';
import '../bottom_navi.dart';

class HadithListPage extends StatefulWidget {
  const HadithListPage({super.key, required HadithSource source});

  // ===== COLORS =====
  static const Color primaryGreen = Color(0xFF1F4F4A);
  static const Color pageBg = Color(0xFFF6F6F6);

  @override
  State<HadithListPage> createState() => _HadithListPageState();
}

class _HadithListPageState extends State<HadithListPage> {
  static const Color primaryGreen = Color(0xFF1F4F4A);

  final TextEditingController _searchCtrl = TextEditingController();
  String searchText = '';

  List<dynamic> hadiths = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadHadiths();
  }

  Future<void> _loadHadiths() async {
    final raw = await rootBundle.loadString(
      'assets/hadith/40-hadith-nawawi.json',
    );
    hadiths = json.decode(raw);
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HadithListPage.pageBg,
      body: SafeArea(
        child: Column(
          children: [
            // ================= HEADER =================
            SizedBox(
              height: 320,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Container(color: HadithListPage.pageBg),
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
                              colors: [
                                Color(0xFF1F4F4A),
                                Color(0xFF9CD6A0)
                              ],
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
                              colors: [
                                Color(0xFF375F4E),
                                Color(0xFFBFE8C3)
                              ],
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
                            color: primaryGreen,
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                          },
                        ),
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
                          colors: [
                            Color(0xFF2E5B48),
                            Color(0xFF9CD6A0)
                          ],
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
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
    Text(
      'الأحاديث النبوية',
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
      'اقرأ وتأمل في كلام رسول الله ﷺ',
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

            // ================= SEARCH =================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Directionality(
                textDirection: TextDirection.rtl,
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
                      const Icon(Icons.search, color: primaryGreen),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _searchCtrl,
                          textAlign: TextAlign.right,
                          onChanged: (v) {
                            setState(() => searchText = v.trim());
                          },
                          decoration: const InputDecoration(
                            hintText: 'ابحث في الأحاديث...',
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      if (searchText.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            _searchCtrl.clear();
                            setState(() => searchText = '');
                          },
                          child: const Icon(Icons.close, size: 20),
                        ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ================= LIST =================
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: hadiths.length,
                      itemBuilder: (context, index) {
                        final h = hadiths[index];
                        final text = h['hadith'] as String;

                        if (searchText.isNotEmpty &&
                            !text.contains(searchText)) {
                          return const SizedBox();
                        }

                        return InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => HadithDetailsPage(
                                  hadithNumber: index + 1,
                                  hadith: h,
                                ),
                              ),
                            );
                          },
                          child: HadithTile(
                            index: index + 1,
                            text: text,
                          ),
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

// ================= HADITH TILE =================
class HadithTile extends StatelessWidget {
  final int index;
  final String text;

  const HadithTile({
    super.key,
    required this.index,
    required this.text,
  });

  static const Color primaryGreen = Color(0xFF1F4F4A);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEFEFEF),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
  child: Text(
    text,
    maxLines: 2,
    overflow: TextOverflow.ellipsis,
    textDirection: TextDirection.rtl,
    style: const TextStyle(
      fontFamily: 'Tajawal', // ✅
      fontSize: 16,
      height: 1.6,
      color: Colors.black87,
    ),
  ),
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
