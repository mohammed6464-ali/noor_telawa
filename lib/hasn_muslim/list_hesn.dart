import 'package:flutter/material.dart';
import 'package:flutter_application_noor_telawa/hasn_muslim/azkar_evening_page.dart';
import 'package:flutter_application_noor_telawa/hasn_muslim/azkar_morning_page.dart';
import 'package:flutter_application_noor_telawa/hasn_muslim/bukhari_list_Page.dart';
import 'package:flutter_application_noor_telawa/hasn_muslim/list_hadieth.dart';
import 'package:flutter_application_noor_telawa/hasn_muslim/tasbeh.dart';


enum HadithSource {
  nawawi,
  bukhari,
  muslim,
  azkar,
  tasbeeh,
}

class HesnMuslim extends StatelessWidget {
  const HesnMuslim({super.key});

  static const Color primaryGreen = Color(0xFF1F4F4A);
  static const Color pageBg = Color(0xFFF6F6F6);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBg,
      body: SafeArea(
        child: Column(
          children: [
            // ================= HEADER =================
            SizedBox(
              height: 320,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Container(color: pageBg),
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
                                Color(0xFF9CD6A0),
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
                                Color(0xFFBFE8C3),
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
                          onPressed: () => Navigator.pop(context),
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
                            Color(0xFF9CD6A0),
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
      'السنّة والأذكار',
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
      'اختر القسم الذي تريد قراءته',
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

            const SizedBox(height: 16),

            // ================= LIST =================
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _SectionTile(
                    title: 'الأربعون النووية',
                    icon: Icons.menu_book,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const HadithListPage(
                            source: HadithSource.nawawi,
                          ),
                        ),
                      );
                    },
                  ),
                  _SectionTile(
                    title: 'صحيح البخاري',
                    icon: Icons.library_books,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const BukhariListPage(
                           
                          ),
                        ),
                      );
                    },
                  ),
                  _SectionTile(
                    title: 'أذكار الصباح ',
                    icon: Icons.book,
                    onTap: () {
                       Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AzkarMorningPage(
                           
                          ),
                        ),
                      );
                    },
                  ),
                  _SectionTile(
                    title: 'أذكار المساء',
                    icon: Icons.wb_sunny,
                    onTap: () {
                       Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AzkarEveningPage(
                           
                          ),
                        ),
                      );
                    },
                  ),
                  _SectionTile(
                    title: 'السبحة',
                    icon: Icons.circle,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const TasbeehPage(
                           
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================= TILE =================
class _SectionTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _SectionTile({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  static const Color primaryGreen = Color(0xFF1F4F4A);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        decoration: BoxDecoration(
          color: const Color(0xFFEFEFEF),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Directionality(
  textDirection: TextDirection.rtl, // ✅ المهم
  child: Row(
    children: [
      
      const SizedBox(width: 12),
      Expanded(
        child: Text(
          title,
          textAlign: TextAlign.right,
          style: const TextStyle(
            fontFamily: 'Tajawal',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: primaryGreen,
          ),
        ),
      ),
      const SizedBox(width: 12),
      Icon(icon, color: primaryGreen),
    ],
  ),
),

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
