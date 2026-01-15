import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_application_noor_telawa/qraa/select_sora_to_listen.dart';

// ================= PAGE =================
class SelectReaderPage extends StatefulWidget {
  const SelectReaderPage({super.key});

  // ===== COLORS =====
  static const Color primaryGreen = Color(0xFF1F4F4A);
  static const Color pageBg = Color(0xFFF6F6F6);

  @override
  State<SelectReaderPage> createState() => _SelectReaderPageState();
}

class _SelectReaderPageState extends State<SelectReaderPage> {
  static const Color primaryGreen = Color(0xFF1F4F4A);
  static const Color pageBg = Color(0xFFF6F6F6);

  final TextEditingController _searchCtrl = TextEditingController();
  String searchText = '';
  // ================= API =================
  Future<List<dynamic>> fetchReciters() async {
    final res = await http.get(
      Uri.parse('https://www.mp3quran.net/api/v3/reciters?language=ar'),
    );

    if (res.statusCode != 200) {
      throw Exception('Failed to load reciters');
    }

    final data = json.decode(res.body);
    return (data['reciters'] as List<dynamic>);
  }

  // ✅ تحويل "1,2,3" → List<int>
  List<int> _parseSurahList(dynamic raw) {
    if (raw == null) return <int>[];

    final str = raw.toString().trim();
    if (str.isEmpty) return <int>[];

    return str
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .map((e) => int.tryParse(e) ?? 0)
        .where((n) => n > 0)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: SelectReaderPage.pageBg,
        body: SafeArea(
          child: Column(
            children: [
              // ================= HEADER =================
              SizedBox(
                height: 300,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Container(color: SelectReaderPage.pageBg),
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
                    Positioned(
                      top: 16,
                      left: 16,
                      child: IconButton(
                        icon: Transform.rotate(
                          angle: 3.1416,
                          child: const Icon(
                            Icons.arrow_back_ios_new,
                            color: SelectReaderPage.primaryGreen,
                          ),
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    Positioned(
                      left: 18,
                      right: 18,
                      top: 80,
                      child: Container(
                        height: 150,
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'اختر القارئ',
                              style: TextStyle(
                                fontFamily: 'Tajawal',
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 14),
                            Text(
                              'ابدأ رحلتك مع تلاوة عطرة',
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
                          onChanged: (v) {
                            setState(() => searchText = v.trim());
                          },
                          decoration: const InputDecoration(
                            hintText: 'ابحث عن القارئ...',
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
                      if (searchText.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            _searchCtrl.clear();
                            setState(() => searchText = '');
                          },
                          child: const Icon(
                            Icons.close,
                            color: Colors.black45,
                            size: 20,
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // ================= LIST =================
              Expanded(
                child: FutureBuilder<List<dynamic>>(
                  future: fetchReciters(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'حصل خطأ في تحميل القرّاء\n${snapshot.error}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontFamily: 'Tajawal'),
                        ),
                      );
                    }
                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(
                        child: Text(
                          'لا يوجد قرّاء حاليا',
                          style: TextStyle(fontFamily: 'Tajawal'),
                        ),
                      );
                    }

                    final reciters = snapshot.data!.where((r) {
                      final name = (r['name'] ?? '').toString();
                      return name.contains(searchText);
                    }).toList();

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: reciters.length,
                      itemBuilder: (context, index) {
                        final r = reciters[index];

                        // ✅ حماية لو moshaf فاضي
                        final List<dynamic> moshafList =
                            (r['moshaf'] as List<dynamic>? ?? []);
                        if (moshafList.isEmpty) {
                          return const SizedBox.shrink();
                        }

                        // ناخد أول مصحف (مرتل غالبًا)
                        final moshaf = moshafList[0];

                        final String server = (moshaf['server'] ?? '')
                            .toString();
                        final List<int> surahList = _parseSurahList(
                          moshaf['surah_list'],
                        );

                        return InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            // ✅ لو server فاضي أو surahList فاضية، منفتحش
                            if (server.isEmpty || surahList.isEmpty) return;

                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SelectSoraListenPage(
                                  readerId: server, // server URL
                                  readerName: (r['name'] ?? '').toString(),
                                  surahList: surahList,
                                ),
                              ),
                            );
                          },
                          child: ReaderTile(
                            name: (r['name'] ?? '').toString(),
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
      ),
    );
  }
}

// ================= READER TILE =================
class ReaderTile extends StatelessWidget {
  final String name;
  final int index;

  const ReaderTile({super.key, required this.name, required this.index});

  static const Color primaryGreen = Color(0xFF1F4F4A);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: const Color(0xFFEFEFEF),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: primaryGreen,
              ),
            ),
          ),
          const SizedBox(width: 10),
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
