import 'package:flutter/material.dart';
import 'package:flutter_application_noor_telawa/theme/app_theme.dart';
import 'package:flutter_application_noor_telawa/theme/theme_provider.dart';
import 'package:provider/provider.dart';
import 'auth_page.dart';


class IntroStartPage extends StatelessWidget {
  const IntroStartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = themeProvider.themeMode == ThemeMode.dark;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // ================= CONTENT =================
            Column(
              children: [
                const SizedBox(height: 70),

                Image.asset(
                  'assets/icon/icon.png',
                  width: 120,
                ),

                const SizedBox(height: 16),

                Text(
                  '{ وَرَتِّلِ الْقُرْآنَ تَرْتِيلًا }',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 24,
                    height: 1.6,
                    color: isDark ? Colors.white : AppTheme.primaryGreen,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const Spacer(),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Container(
                    height: 360,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(26),
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF355F56),
                          Color(0xFF6FA38F),
                        ],
                      ),
                    ),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Image.asset(
                            'assets/img/start.png',
                            fit: BoxFit.cover,
                          ),
                        ),

                        Positioned(
                          bottom: 22,
                          left: 22,
                          right: 22,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const AuthPage(),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14),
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
                                color: AppTheme.primaryGreen,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const Spacer(),
              ],
            ),

            // ================= THEME TOGGLE =================
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withOpacity(0.08)
                      : Colors.black.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: IconButton(
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Icon(
                      isDark
                          ? Icons.light_mode_rounded
                          : Icons.dark_mode_rounded,
                      key: ValueKey(isDark),
                      color:
                          isDark ? Colors.amber : AppTheme.primaryGreen,
                    ),
                  ),
                  onPressed: () {
                    themeProvider.toggleTheme(!isDark);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
