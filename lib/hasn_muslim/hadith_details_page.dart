// ignore_for_file: unused_field

import 'package:flutter/material.dart';

class HadithDetailsPage extends StatefulWidget {
  final int hadithNumber;
  final Map<String, dynamic> hadith;

  const HadithDetailsPage({
    super.key,
    required this.hadithNumber,
    required this.hadith,
  });

  @override
  State<HadithDetailsPage> createState() => _HadithDetailsPageState();
}

class _HadithDetailsPageState extends State<HadithDetailsPage> {
  bool showBottomBar = true;
  bool isSaved = false;

  // ================= COLORS =================
  static const Color primaryGreen = Color(0xFF1F4F4A);
  static const Color lightGreen = Color(0xFF9CD6A0);

  @override
  Widget build(BuildContext context) {
    final hadithText = widget.hadith['hadith'] as String;
    final description = widget.hadith['description'] as String?;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      body: SafeArea(
        child: Stack(
          children: [
            // ================= CONTENT =================
            GestureDetector(
              behavior: HitTestBehavior.translucent,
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
                      // ================= HEADER =================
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
                          child: Column(
                            children: [
                              Text(
                                'الحديث رقم ${widget.hadithNumber}',
                                style: const TextStyle(
                                  fontFamily: 'Tajawal',
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'عن رسول الله ﷺ',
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

                      const SizedBox(height: 12),

                      // ================= HADITH TEXT =================
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
  hadithText,
  textDirection: TextDirection.rtl,
  textAlign: TextAlign.justify,
  style: const TextStyle(
    fontFamily: 'Tajawal', // ✅ نفس خط التطبيق
    fontSize: 20,
    height: 1.9,
    fontWeight: FontWeight.w600,
    color: primaryGreen, // ✅ الحديث أخضر
  ),
),


                              if (description != null &&
                                  description.trim().isNotEmpty) ...[
                                const SizedBox(height: 24),
                                const Divider(),
                                const SizedBox(height: 12),
                                const Text(
                                  'شرح الحديث',
                                  textDirection: TextDirection.rtl,
                                  style: TextStyle(
                                    fontFamily: 'Tajawal',
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: primaryGreen,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  description,
                                  textDirection: TextDirection.rtl,
                                  textAlign: TextAlign.justify,
                                  style: const TextStyle(
                                    fontFamily: 'Tajawal',
                                    fontSize: 16,
                                    height: 1.7,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ================= BOTTOM BAR =================
            AnimatedPositioned(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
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
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    // ⬅️ رجوع
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new,
                          color: primaryGreen),
                      onPressed: () => Navigator.pop(context),
                    ),

                    // ⭐ حفظ الحديث
                    IconButton(
                      icon: Icon(
                        isSaved ? Icons.bookmark : Icons.bookmark_border,
                        size: 30,
                        color: primaryGreen,
                      ),
                      onPressed: () {
                        setState(() => isSaved = !isSaved);
                        // TODO: حفظ في local storage / shared preferences
                      },
                    ),

                    // 🎙️ تسميع الحديث
                    IconButton(
                      icon: const Icon(
                        Icons.mic_rounded,
                        size: 30,
                        color: primaryGreen,
                      ),
                      onPressed: () {
                        // TODO: فتح صفحة تسجيل / تسميع الحديث
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
