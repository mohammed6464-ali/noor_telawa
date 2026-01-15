import 'package:flutter/material.dart';
import 'package:flutter_application_noor_telawa/qraa/sorah_listen_page.dart';
import 'package:flutter_application_noor_telawa/tilawa_pages/select_sora.dart';
import '../models/surah_model.dart';
import '../services/quran_service.dart';

class SelectSoraListenPage extends StatefulWidget {
  final String readerId; // server URL
  final String readerName;
  final List<int> surahList; // 👈 الجديد

  const SelectSoraListenPage({
    super.key,
    required this.readerId,
    required this.readerName,
    required this.surahList,
  });

  // ===== COLORS =====
  static const Color primaryGreen = Color(0xFF1F4F4A);
  static const Color pageBg = Color(0xFFF6F6F6);

  @override
  State<SelectSoraListenPage> createState() => _SelectSoraListenPageState();
}

class _SelectSoraListenPageState extends State<SelectSoraListenPage> {
  static const Color primaryGreen = Color(0xFF1F4F4A);
  static const Color pageBg = Color(0xFFF6F6F6);

  final TextEditingController _searchCtrl = TextEditingController();
  String searchText = '';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SelectSoraListenPage.pageBg,
      body: SafeArea(
        child: Column(
          children: [
            // ================= HEADER =================
            SizedBox(
              height: 320,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Container(color: SelectSoraListenPage.pageBg),
                  ),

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
                  // ⬅️ سهم الرجوع
                  Positioned(
                    top: 16,
                    left: 16,
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        color: SelectSoraListenPage.primaryGreen,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),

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
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'الاستماع للقرآن',
                            style: TextStyle(
                              fontFamily: 'Tajawal',
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'بصوت ${widget.readerName}',
                            style: const TextStyle(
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

            const SizedBox(height: 16),

            const SizedBox(height: 12),

            // ================= LIST =================
            Expanded(
              child: FutureBuilder<List<SurahModel>>(
                future: QuranService.loadSurahs(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(
                      child: Text(
                        'لا توجد سور',
                        style: TextStyle(fontFamily: 'Tajawal'),
                      ),
                    );
                  }

                  final allSurahs = snapshot.data!;

                  // ✅ الفلترة هنا
                  final filteredSurahs = allSurahs.where((s) {
                    final surahNumber = allSurahs.indexOf(s) + 1;

                    final matchesReader = widget.surahList.contains(
                      surahNumber,
                    );

                    final matchesSearch =
                        s.titleAr.contains(searchText) ||
                        s.titleEn.toLowerCase().contains(
                          searchText.toLowerCase(),
                        ) ||
                        surahNumber.toString().contains(searchText);

                    return matchesReader && matchesSearch;
                  }).toList();

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: filteredSurahs.length,
                    itemBuilder: (context, index) {
                      final s = filteredSurahs[index];
                      final surahNumber =
                          allSurahs.indexOf(s) + 1; // الرقم الحقيقي

                      return InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SurahListenPage(
                                surahNumber: surahNumber,
                                surahName: s.titleAr,
                                readerId: widget.readerId,
                                readerName: widget.readerName,
                              ),
                            ),
                          );
                        },
                        child: SurahTile(
                          latin: s.titleEn,
                          arabic: s.titleAr,
                          ayat: s.count,
                          index: surahNumber,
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
