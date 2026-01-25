import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_noor_telawa/hasn_muslim/bukhari_hadith_details_page.dart';
import 'package:flutter_application_noor_telawa/hasn_muslim/list_hadieth.dart';
import 'package:flutter_application_noor_telawa/tranzlate/tr.dart';

class BukhariListPage extends StatefulWidget {
  const BukhariListPage({super.key});

  static const Color primaryGreen = Color(0xFF1F4F4A);
  static const Color pageBg = Color(0xFFF6F6F6);

  @override
  State<BukhariListPage> createState() => _BukhariListPageState();
}

class _BukhariListPageState extends State<BukhariListPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  String searchText = '';

  List<dynamic> hadiths = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadBukhariHadiths();
  }

  Future<void> _loadBukhariHadiths() async {
    final raw =
        await rootBundle.loadString('assets/hadith/bukhari.json');
    hadiths = json.decode(raw);
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BukhariListPage.pageBg,
      body: SafeArea(
        child: Column(
          children: [
            // ===== Header =====
            // ===== Header =====
Padding(
  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
  child: Stack(
    children: [
      // الكارت
      Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(
            colors: [
              Color(0xFF2E5B48),
              Color(0xFF9CD6A0),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              tr(
                context,
                'Sahih Al-Bukhari',
                'صحيح البخاري',
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              tr(
                context,
                'Hadiths of Imam Al-Bukhari رحمه الله',
                'أحاديث الإمام البخاري رحمه الله',
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 18,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),

      // زر الرجوع ⬅️ (زي ما هو)
      Positioned(
        left: 8,
        top: 8,
        child: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
    ],
  ),
),


            // ===== Search =====
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => searchText = v),
                  decoration: InputDecoration(
                    hintText: 'ابحث في صحيح البخاري...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ===== List =====
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
  itemCount: hadiths.length,
  itemBuilder: (context, index) {
    final h = hadiths[index];

    final text = (h['Arabic_Text'] ?? '').toString();

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BukhariHadithDetailsPage(
              hadithNumber: index + 1,
              hadith: h, // 👈 بنبعت الحديث كامل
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
)

            ),
          ],
        ),
      ),
    );
  }
}
