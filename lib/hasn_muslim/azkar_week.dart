import 'package:flutter/material.dart';
import 'package:flutter_application_noor_telawa/tranzlate/tr.dart';

class AzkarWeakPage extends StatefulWidget {
  const AzkarWeakPage({super.key});

  @override
  State<AzkarWeakPage> createState() => _AzkarWeakPageState();
}

class _AzkarWeakPageState extends State<AzkarWeakPage> {
  bool showBottomBar = true;
  bool isSaved = false;
  int counter = 0;

  static const Color primaryGreen = Color(0xFF1F4F4A);
  static const Color lightGreen = Color(0xFF9CD6A0);
final List<String> azkarWakeUp = [
  'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا '
  'وَإِلَيْهِ النُّشُورُ',

  'لا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، '
  'لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',

  'سُبْحَانَ اللَّهِ، وَالْحَمْدُ لِلَّهِ، '
  'وَلَا إِلَهَ إِلَّا اللَّهُ، وَاللَّهُ أَكْبَرُ',

  'اللَّهُمَّ اغْفِرْ لِي',

  'اللَّهُمَّ إِنِّي أَسْأَلُكَ خَيْرَ هَذَا الْيَوْمِ، '
  'فَتْحَهُ، وَنَصْرَهُ، وَنُورَهُ',
];


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      body: SafeArea(
        child: Stack(
          children: [
            GestureDetector(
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
                      _header(),
                      Expanded(child: _azkarList()),
                    ],
                  ),
                ),
              ),
            ),
            _bottomBar(context),
          ],
        ),
      ),
    );
  }

  // ================= HEADER =================
  Widget _header() {
  return Padding(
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
            tr(
              context,
              'Wake-up Azkar',
              'أذكار الاستيقاظ',
            ),
            style: const TextStyle(
              fontFamily: 'Tajawal',
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            tr(
              context,
              'Protecting oneself upon waking up',
              'تحصين النفس عند الاستيقاظ',
            ),
            style: const TextStyle(
              fontFamily: 'Tajawal',
              fontSize: 16,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    ),
  );
}

  // ================= AZKAR LIST =================
  Widget _azkarList() {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      itemCount: azkarWakeUp.length,
      separatorBuilder: (_, __) => const SizedBox(height: 22),
      itemBuilder: (context, index) {
        return Text(
          azkarWakeUp[index],
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.justify,
          style: const TextStyle(
            fontFamily: 'Tajawal',
            fontSize: 19,
            height: 1.9,
            fontWeight: FontWeight.w600,
            color: primaryGreen,
          ),
        );
      },
    );
  }

  // ================= BOTTOM BAR =================
  Widget _bottomBar(BuildContext context) {
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 250),
      bottom: showBottomBar ? 20 : -120,
      left: 12,
      right: 12,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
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
              icon: const Icon(Icons.arrow_back_ios_new, color: primaryGreen),
              onPressed: () => Navigator.pop(context),
            ),
            IconButton(
              icon: Icon(
                isSaved ? Icons.bookmark : Icons.bookmark_border,
                size: 30,
                color: primaryGreen,
              ),
              onPressed: () => setState(() => isSaved = !isSaved),
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline,
                      color: primaryGreen),
                  onPressed: () {
                    if (counter > 0) setState(() => counter--);
                  },
                ),
                Text(
                  '$counter',
                  style: const TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: primaryGreen,
                  ),
                ),
                IconButton(
                  icon:
                      const Icon(Icons.add_circle_outline, color: primaryGreen),
                  onPressed: () => setState(() => counter++),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
