import 'package:flutter/material.dart';
import 'package:flutter_application_noor_telawa/tranzlate/tr.dart';

class TasbeehPage extends StatefulWidget {
  const TasbeehPage({super.key});

  @override
  State<TasbeehPage> createState() => _TasbeehPageState();
}

class _TasbeehPageState extends State<TasbeehPage> {
  // ================= STATE =================
  int counter = 0;
  int maxCounter = 0;
  int totalTasbeeh = 0;

  String currentZikr = 'سُبْحَانَ اللَّهِ';

  bool showBottomBar = true;

  // ================= COLORS =================
  static const Color primaryGreen = Color(0xFF1F4F4A);
  static const Color lightGreen = Color(0xFF9CD6A0);
  static const Color pageBg = Color(0xFFF6F6F6);

 final List<String> azkar = [
  'سُبْحَانَ اللَّهِ',
  'الْحَمْدُ لِلَّهِ',
  'اللَّهُ أَكْبَرُ',
  'لَا إِلَهَ إِلَّا اللَّهُ',

  'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
  'سُبْحَانَ اللَّهِ الْعَظِيمِ',
  'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ',

  'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
  'أَسْتَغْفِرُ اللَّهَ',
  'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ',

  'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّد',
  'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّد',

  'سُبْحَانَ اللَّهِ، وَالْحَمْدُ لِلَّهِ، وَلَا إِلَهَ إِلَّا اللَّهُ، وَاللَّهُ أَكْبَرُ',

  'سُبْحَانَ اللَّهِ عَدَدَ خَلْقِهِ',
  'سُبْحَانَ اللَّهِ مِلْءَ مِيزَانِهِ',
  'سُبْحَانَ اللَّهِ رِضَا نَفْسِهِ',
  'سُبْحَانَ اللَّهِ زِنَةَ عَرْشِهِ',
  'سُبْحَانَ اللَّهِ مِدَادَ كَلِمَاتِهِ',

  'يَا رَبِّ اغْفِرْ لِي',
  'رَبِّ ارْحَمْنِي',
  'رَبِّ زِدْنِي عِلْمًا',
];

  // ================= ACTIONS =================
  void _tasbeeh() {
    setState(() {
      counter++;
      totalTasbeeh++;
      if (counter > maxCounter) {
        maxCounter = counter;
      }
    });
  }

  void _resetCounter() {
    setState(() {
      counter = 0;
    });
  }

  void _changeZikr(String zikr) {
    setState(() {
      currentZikr = zikr;
      counter = 0;
    });
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBg,
      body: SafeArea(
        child: Stack(
          children: [
            GestureDetector(
              onTap: () => setState(() => showBottomBar = !showBottomBar),
              child: Column(
                children: [
                  _header(),
                  const SizedBox(height: 20),
                  _zikrSelector(),
                  const SizedBox(height: 30),
                  _counterCircle(),
                  const SizedBox(height: 30),
                  _stats(),
                ],
              ),
            ),
            _bottomBar(),
          ],
        ),
      ),
    );
  }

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
            tr(context, 'Tasbeeh', 'السبحة'),
            style: const TextStyle(
              fontFamily: 'Tajawal',
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            tr(
              context,
              'Remember Allah and find peace',
              'اذكر الله واطمئن قلبك',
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

  // ================= ZIKR SELECTOR =================
  Widget _zikrSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: primaryGreen.withOpacity(0.12),
              blurRadius: 12,
            ),
          ],
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: currentZikr,
            isExpanded: true,
            icon: const Icon(Icons.keyboard_arrow_down),
            style: const TextStyle(
              fontFamily: 'Tajawal',
              fontSize: 18,
              color: primaryGreen,
              fontWeight: FontWeight.w700,
            ),
            items: azkar.map((z) {
              return DropdownMenuItem(
                value: z,
                child: Text(z, textAlign: TextAlign.center),
              );
            }).toList(),
            onChanged: (v) {
              if (v != null) _changeZikr(v);
            },
          ),
        ),
      ),
    );
  }

  // ================= COUNTER =================
  Widget _counterCircle() {
    return GestureDetector(
      onTap: _tasbeeh,
      child: Container(
        width: 220,
        height: 220,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [primaryGreen, lightGreen],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: primaryGreen.withOpacity(0.35),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Center(
  child: Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text(
        tr(context, 'Tap to count', 'اضغط للتسبيح'),
        style: const TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 14,
          color: Colors.white70,
        ),
      ),
      const SizedBox(height: 6),
      Text(
        '$counter',
        style: const TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 48,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    ],
  ),
),

      ),
    );
  }

  // ================= STATS =================
 Widget _stats() {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _statCard(
          tr(context, 'Highest Count', 'أعلى رقم'),
          maxCounter,
        ),
        _statCard(
          tr(context, 'Total', 'الإجمالي'),
          totalTasbeeh,
        ),
      ],
    ),
  );
}


  Widget _statCard(String title, int value) {
  return Expanded(
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: primaryGreen.withOpacity(0.12),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Tajawal',
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$value',
            style: const TextStyle(
              fontFamily: 'Tajawal',
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: primaryGreen,
            ),
          ),
        ],
      ),
    ),
  );
}


  // ================= BOTTOM BAR =================
  Widget _bottomBar() {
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
              icon: const Icon(Icons.arrow_back_ios_new,
                  color: primaryGreen),
              onPressed: () => Navigator.pop(context),
            ),
            IconButton(
              icon: const Icon(Icons.refresh_rounded,
                  size: 30, color: primaryGreen),
              onPressed: _resetCounter,
            ),
          ],
        ),
      ),
    );
  }
}
