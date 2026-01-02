import 'package:flutter/material.dart';
import 'package:flutter_application_noor_telawa/auth_page.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  static const Color primaryGreen = Color(0xFF1F4F4A);

  final TextEditingController emailController = TextEditingController();
  bool emailSent = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // ===== APP BAR =====
      appBar: AppBar(
        backgroundColor: primaryGreen,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white, // ⬅️ سهم أبيض iOS
            size: 20,
          ),
          onPressed: () { Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (_) => const AuthPage()),
    (route) => false,
  );}
        ),
        title: const Text(
          'نسيت كلمة المرور',
          style: TextStyle(
            fontFamily: 'Tajawal',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),

      // ===== BODY =====
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),

            // ===== MESSAGE =====
            const Text(
              'ادخل بريدك الإلكتروني وسيتم إرسال رسالة لإعادة تعيين كلمة المرور إليك.',
              style: TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 16,
                height: 1.6,
                color: Colors.black87,
              ),
            ),

            const SizedBox(height: 30),

            // ===== EMAIL FIELD =====
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              textDirection: TextDirection.ltr,
              decoration: const InputDecoration(
                hintText: 'البريد الإلكتروني',
                hintStyle: TextStyle(fontFamily: 'Tajawal'),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.grey),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: primaryGreen),
                ),
              ),
            ),

            const SizedBox(height: 30),

            // ===== SEND BUTTON =====
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryGreen,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                ),
                onPressed: () {
                  if (emailController.text.isNotEmpty) {
                    setState(() {
                      emailSent = true;
                    });

                    // 🔹 هنا لاحقًا تربطه بـ Firebase
                    // FirebaseAuth.instance.sendPasswordResetEmail(
                    //   email: emailController.text.trim(),
                    // );
                  }
                },
                child: const Text(
                  'إرسال رسالة إعادة التعيين',
                  style: TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ===== SUCCESS MESSAGE =====
            if (emailSent)
              const Text(
                '✅ تم إرسال رسالة إعادة تعيين كلمة المرور إلى بريدك الإلكتروني.',
                style: TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 15,
                  color: Colors.green,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
