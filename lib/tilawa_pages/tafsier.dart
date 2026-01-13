import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// ================= MODEL =================
class TafsirAyah {
  final int ayah;
  final String text;

  TafsirAyah({
    required this.ayah,
    required this.text,
  });
}

// ================= SERVICE =================
class TafsirService {
  static Future<List<TafsirAyah>> fetchTafsir(int surahNumber) async {
    final url = Uri.parse(
      'https://api.alquran.cloud/v1/surah/$surahNumber/ar.muyassar',
    );

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Failed to load tafsir');
    }

    final data = jsonDecode(response.body);
    final List ayahs = data['data']['ayahs'];

    return ayahs.map<TafsirAyah>((e) {
      return TafsirAyah(
        ayah: e['numberInSurah'],
        text: e['text'],
      );
    }).toList();
  }
}

// ================= UI =================
void openTafsirBottomSheet({
  required BuildContext context,
  required int surahNumber,
  required String surahName,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) {
      return DraggableScrollableSheet(
        initialChildSize: 0.88,
        minChildSize: 0.6,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: FutureBuilder<List<TafsirAyah>>(
              future: TafsirService.fetchTafsir(surahNumber),
              builder: (context, snapshot) {
                // ===== LOADING =====
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                // ===== ERROR =====
                if (snapshot.hasError) {
                  return const Center(
                    child: Text(
                      'حدث خطأ أثناء تحميل التفسير',
                      style: TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 16,
                      ),
                    ),
                  );
                }

                final tafsirList = snapshot.data!;

                return Column(
                  children: [
                    const SizedBox(height: 14),

                    // ===== HANDLE =====
                    Container(
                      width: 46,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // ===== HEADER =====
                    Column(
                      children: [
                        Text(
                          'تفسير سورة $surahName',
                          style: const TextStyle(
                            fontFamily: 'Tajawal',
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1F4F4A),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'التفسير الميسر – مجمع الملك فهد',
                          style: TextStyle(
                            fontFamily: 'Tajawal',
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),
                    Divider(color: Colors.grey.shade300),

                    // ===== CONTENT =====
                    Expanded(
                      child: ListView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                        itemCount: tafsirList.length,
                        itemBuilder: (context, index) {
                          final item = tafsirList[index];
                          return _TafsirCard(item: item);
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          );
        },
      );
    },
  );
}

// ================= CARD =================
class _TafsirCard extends StatelessWidget {
  final TafsirAyah item;

  const _TafsirCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ===== AYAH BADGE =====
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF1F4F4A),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              '﴿${item.ayah}﴾',
              style: const TextStyle(
                color: Colors.white,
                fontFamily: 'AmiriQuran',
                fontSize: 18,
              ),
            ),
          ),

          const SizedBox(height: 12),

          // ===== TAFSIR TEXT =====
          Text(
            item.text,
            textAlign: TextAlign.justify,
            textDirection: TextDirection.rtl,
            style: const TextStyle(
              fontFamily: 'Tajawal',
              fontSize: 16,
              height: 1.9,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
