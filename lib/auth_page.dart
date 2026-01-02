import 'package:flutter/material.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({super.key});

  static const Color primaryGreen = Color(0xFF1F4F4A);
  static const Color bgColor = Color(0xFFE9F2EC);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            // ================= HEADER (مصغّر) =================
            const SizedBox(height: 30),

            Image.asset(
              'assets/icon/icon.png',
              width: 90, // ⬅️ كان كبير
            ),

            const SizedBox(height: 18),

            const Text(
              'ابدأ بالتفاعل مع القرآن كما لم\nتفعل من قبل!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 20,
                fontWeight: FontWeight.w700,
                height: 1.4,
                color: Colors.black87,
              ),
            ),

            const Spacer(),

            // ================= BOTTOM CARD =================
            Container(
              padding: const EdgeInsets.fromLTRB(20, 26, 20, 30),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(26),
                ),
              ),
              child: Column(
                children: [
                  // Tabs
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Text(
                        'قم بإنشاء حساب',
                        style: TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 15,
                          color: Colors.grey,
                        ),
                      ),
                      SizedBox(width: 30),
                      Column(
                        children: [
                          Text(
                            'تسجيل الدخول',
                            style: TextStyle(
                              fontFamily: 'Tajawal',
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                          ),
                          SizedBox(height: 4),
                          SizedBox(
                            width: 60,
                            height: 2,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: primaryGreen,
                              ),
                            ),
                          )
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 26),

                  // Login Button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryGreen,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26),
                        ),
                        elevation: 0,
                      ),
                      onPressed: () {},
                      child: const Text(
                        'تسجيل الدخول',
                        style: TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Apple Button
                  _SocialButton(
                    text: 'استمر من خلال Apple',
                    icon: Icons.apple,
                  ),

                  const SizedBox(height: 12),

                  // Google Button
                  _SocialButton(
                    text: 'استمر من خلال Google',
                    icon: Icons.g_mobiledata,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================= SOCIAL BUTTON =================
class _SocialButton extends StatelessWidget {
  final String text;
  final IconData icon;

  const _SocialButton({
    required this.text,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
          side: const BorderSide(color: Colors.black12),
        ),
        onPressed: () {},
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22, color: Colors.black),
            const SizedBox(width: 10),
            Text(
              text,
              style: const TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 15,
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
