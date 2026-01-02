import 'package:flutter/material.dart';
import 'package:flutter_application_noor_telawa/bottom_navi.dart';
import 'package:flutter_application_noor_telawa/login_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  bool hidePassword = true;

  static const Color primaryGreen = Color(0xFF2E5F52);
  static const Color bgColor = Color(0xFFF7F9F7);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,

      // ===== APP BAR =====
      appBar: AppBar(
        backgroundColor: primaryGreen,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'إنشاء حساب',
          style: TextStyle(
            fontFamily: 'Tajawal',
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 30, 22, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ===== NAME =====
              TextField(
                textAlign: TextAlign.right,
                decoration: const InputDecoration(
                  hintText: 'الاسم',
                  hintTextDirection: TextDirection.rtl,
                  enabledBorder: UnderlineInputBorder(),
                ),
              ),

              const SizedBox(height: 24),

              // ===== EMAIL =====
              TextField(
                textAlign: TextAlign.right,
                decoration: const InputDecoration(
                  hintText: 'البريد الإلكتروني',
                  hintTextDirection: TextDirection.rtl,
                  enabledBorder: UnderlineInputBorder(),
                ),
              ),

              const SizedBox(height: 24),

              // ===== PASSWORD =====
              TextField(
                textAlign: TextAlign.right,
                obscureText: hidePassword,
                decoration: InputDecoration(
                  hintText: 'كلمة السر',
                  hintTextDirection: TextDirection.rtl,
                  enabledBorder: const UnderlineInputBorder(),
                  prefixIcon: IconButton(
                    icon: Icon(
                      hidePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                      size: 20,
                      color: Colors.grey,
                    ),
                    onPressed: () {
                      setState(() {
                        hidePassword = !hidePassword;
                      });
                    },
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // ===== REGISTER BUTTON =====
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGreen,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  onPressed: () {Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (_) => const MainBottomNavPage(),
    ),
  );},
                  child: const Text(
                    'إنشاء حساب',
                    style: TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              const Divider(thickness: 1),

              const SizedBox(height: 18),

              // ===== APPLE =====
              _SocialButton(
                text: 'Apple استمر من خلال',
                icon: Icons.apple,
                onTap: () {},
              ),

              const SizedBox(height: 14),

              // ===== GOOGLE =====
              _SocialButton(
                text: 'Google استمر من خلال',
                assetIcon: 'assets/img/google.png',
                onTap: () {},
              ),

              const SizedBox(height: 26),

              // ===== LOGIN TEXT =====
              Center(
                child: GestureDetector(
                  onTap: () {Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (_) => const LoginPage(),
    ),
  );},
                  child: const Text(
                    'لديك حساب؟ قم بتسجيل الدخول الآن',
                    style: TextStyle(
                      fontFamily: 'Tajawal',
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ================= SOCIAL BUTTON =================
class _SocialButton extends StatelessWidget {
  final String text;
  final IconData? icon;
  final String? assetIcon;
  final VoidCallback onTap;

  const _SocialButton({
    required this.text,
    required this.onTap,
    this.icon,
    this.assetIcon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
        ),
        onPressed: onTap,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null)
              Icon(icon, color: Colors.black)
            else if (assetIcon != null)
              Image.asset(assetIcon!, width: 22),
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
