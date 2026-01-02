import 'package:flutter/material.dart';
import 'package:flutter_application_noor_telawa/auth_page.dart';

class IntroStartPage extends StatelessWidget {
  const IntroStartPage({super.key});

  static const Color primaryGreen = Color(0xFF1F4F4A);
  static const Color bgColor = Color(0xFFF6F8F5);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 70),

            // ===== LOGO =====
            Image.asset(
              'assets/icon/icon.png', // 🔴 غيره باللوجو عندك
              width: 120,
            ),

            const SizedBox(height: 16),

            // ===== AYAH TEXT =====
            const Text(
              '{ وَرَتِّلِ الْقُرْآنَ تَرْتِيلًا }',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 24,
                height: 1.6,
                color: primaryGreen,
                fontWeight: FontWeight.w600,
              ),
            ),

            const Spacer(),

            // ===== IMAGE CARD =====
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Container(
                height: 360,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(26),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF355F56),
                      Color(0xFF6FA38F),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(26),
                  child: Stack(
                    children: [
                      // 🔴 الصورة (إنت هتحطها)
                      Positioned.fill(
                        child: Image.asset(
                          'assets/img/start.png',
                          fit: BoxFit.cover,
                        ),
                      ),

                      // ===== START BUTTON =====
                      Positioned(
                        bottom: 22,
                        left: 22,
                        right: 22,
                        child: ElevatedButton(
                          onPressed: () {
                             Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (_) => const AuthPage()),
  );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            elevation: 6,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: const Text(
                            'انطلق',
                            style: TextStyle(
                              fontFamily: 'Tajawal',
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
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

            const Spacer(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
