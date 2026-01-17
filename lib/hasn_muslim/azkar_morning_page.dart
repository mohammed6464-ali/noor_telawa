import 'package:flutter/material.dart';

class AzkarMorningPage extends StatefulWidget {
  const AzkarMorningPage({super.key});

  @override
  State<AzkarMorningPage> createState() => _AzkarMorningPageState();
}

class _AzkarMorningPageState extends State<AzkarMorningPage> {
  bool showBottomBar = true;
  bool isSaved = false;
  int counter = 0;

  static const Color primaryGreen = Color(0xFF1F4F4A);
  static const Color lightGreen = Color(0xFF9CD6A0);

  final String azkarText = '''
أَعُوذُ بِاللَّهِ مِنَ الشَّيْطَانِ الرَّجِيمِ
﴿اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ﴾ (آية الكرسي)

بِسْمِ اللَّهِ الرَّحْمٰنِ الرَّحِيم
﴿قُلْ هُوَ اللَّهُ أَحَدٌ﴾ (3 مرات)
﴿قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ﴾ (3 مرات)
﴿قُلْ أَعُوذُ بِرَبِّ النَّاسِ﴾ (3 مرات)

أَصْـبَحْنا وَأَصْـبَحَ المُـلْكُ للهِ وَالحَمدُ للهِ،
لا إلهَ إلاّ اللهُ وَحدَهُ لا شريكَ لهُ،
لهُ المُـلكُ ولهُ الحَمْـد، وهوَ على كلّ شَيءٍ قدير.

اللّهُمَّ أَنْتَ رَبِّي لا إِلَهَ إِلاّ أَنْتَ،
خَلَقْتَنِي وَأَنَا عَبْدُكَ،
وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ.

رَضِيتُ بِاللَّهِ رَبًّا،
وَبِالْإِسْلَامِ دِينًا،
وَبِمُحَمَّدٍ ﷺ نَبِيًّا. (3 مرات)

اللّهُمَّ عَافِنِي فِي بَدَنِي،
اللّهُمَّ عَافِنِي فِي سَمْعِي،
اللّهُمَّ عَافِنِي فِي بَصَرِي. (3 مرات)

حَسْبِيَ اللَّهُ لا إِلَهَ إِلَّا هُوَ،
عَلَيْهِ تَوَكَّلْتُ،
وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ. (7 مرات)

اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَافِيَةَ فِي الدُّنْيَا وَالْآخِرَةِ.

سُبْحَانَ اللَّهِ وَبِحَمْدِهِ (100 مرة)
''';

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
                          child: const Column(
                            children: [
                              Text(
                                'أذكار الصباح',
                                style: TextStyle(
                                  fontFamily: 'Tajawal',
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'تحصين اليوم بذكر الله',
                                style: TextStyle(
                                  fontFamily: 'Tajawal',
                                  fontSize: 16,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          child: Text(
                            azkarText,
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.justify,
                            style: const TextStyle(
                              fontFamily: 'Tajawal',
                              fontSize: 20,
                              height: 1.9,
                              fontWeight: FontWeight.w600,
                              color: primaryGreen,
                            ),
                          ),
                        ),
                      ),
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
