import 'package:flutter/material.dart';
import 'login_page.dart';
import 'regiester_page.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  static const Color primaryGreen = Color(0xFF1F4F4A);
  static const Color bgColor = Color(0xFFEFF5EF);

  bool isLogin = true;

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          // ================= TOP CONTENT =================
          Center(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 240),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/icon/icon.png',
                    width: 110,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'ابدأ بالتفاعل مع القرآن كما لم\nتفعل من قبل!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ================= AUTH CARD =================
          Positioned(
            top: height * 0.48,
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(22, 22, 22, 30),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ================= TABS =================
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildTab(
                          title: 'إنشاء حساب',
                          active: !isLogin,
                          onTap: () => setState(() => isLogin = false),
                        ),
                        _buildTab(
                          title: 'تسجيل الدخول',
                          active: isLogin,
                          onTap: () => setState(() => isLogin = true),
                        ),
                      ],
                    ),

                    const SizedBox(height: 26),

                    // ================= MAIN BUTTON =================
                    SizedBox(
                      height: 56,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryGreen,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  isLogin ? const LoginPage() : const RegisterPage(),
                            ),
                          );
                        },
                        child: Text(
                          isLogin ? 'تسجيل الدخول' : 'إنشاء حساب',
                          style: const TextStyle(
                            fontFamily: 'Tajawal',
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // ================= APPLE =================
                    _buildSocialButton(
                      text: 'استمر من خلال Apple',
                      icon: Icons.apple,
                      onTap: () {},
                    ),

                    const SizedBox(height: 12),

                    // ================= GOOGLE =================
                    _buildSocialButton(
                      text: 'استمر من خلال Google',
                      assetIcon: 'assets/img/google.png',
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= TAB =================
  Widget _buildTab({
    required String title,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: 'Tajawal',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: active ? Colors.black : Colors.grey,
            ),
          ),
          const SizedBox(height: 6),
          if (active)
            Container(
              width: 30,
              height: 3,
              decoration: BoxDecoration(
                color: primaryGreen,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
        ],
      ),
    );
  }

  // ================= SOCIAL BUTTON =================
  Widget _buildSocialButton({
    required String text,
    IconData? icon,
    String? assetIcon,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      height: 54,
      width: double.infinity,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        onPressed: onTap,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (assetIcon != null)
              Image.asset(assetIcon, width: 22)
            else if (icon != null)
              Icon(icon, color: Colors.black),
            const SizedBox(width: 10),
            Text(
              text,
              style: const TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
