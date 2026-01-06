// ignore_for_file: unused_import

import 'package:flutter/material.dart';
import 'package:flutter_application_noor_telawa/bottom_navi.dart';
import 'package:flutter_application_noor_telawa/forget_password.dart';
import 'package:flutter_application_noor_telawa/home_page.dart';
import 'package:flutter_application_noor_telawa/regiester_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool hidePassword = true;

  static const Color primaryGreen = Color(0xFF2E5F52); // فوسفوري هادي
  static const Color bgColor = Color(0xFFF7F9F7);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,

      // ===== APP BAR =====
      appBar: AppBar(
        backgroundColor: primaryGreen,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Text(
          'تسجيل الدخول',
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

              const SizedBox(height: 16),

              // ===== FORGOT PASSWORD =====
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () { Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (_) => const ForgotPasswordPage()),
    (route) => false,
  );},
                  child: const Text(
                    'نسيت كلمة السر؟',
                    style: TextStyle(
                      fontFamily: 'Tajawal',
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // ===== LOGIN BUTTON =====
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGreen,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                 onPressed: () {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (_) => const MainBottomNavPage(),
    ),
  );
},

                  child: const Text(
                    'تسجيل الدخول',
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

              // ===== DIVIDER =====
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

              // ===== REGISTER =====
              Center(
                child: GestureDetector(
                  onTap: () {
                    Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (_) => const RegisterPage (),
    ),
  );
                  },
                  child: const Text(
                    'ليس لديك حساب؟ قم بإنشاء حساب',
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
