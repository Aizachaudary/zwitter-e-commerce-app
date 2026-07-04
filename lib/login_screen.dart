import 'package:flutter/material.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Background colors matching the mockup
    const Color lightGreenBackground = Color(0xFFF0F5E6);
    const Color darkGreenFormContainer = Color(0xFF83A072);
    const Color inputFieldBackground = Colors.white;
    const Color buttonColor = Colors.black;

    // Placeholder for custom font - ensure this font is added to your project
    const String customFont = 'CustomHandwrittenFont';

    return Scaffold(
      backgroundColor: lightGreenBackground,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Top Section: Hanger, Logo Text, and "COMFORT THAT MATCHES YOUR VIBE"
            Padding(
              padding: const EdgeInsets.only(top: 60.0, bottom: 20.0),
              child: Column(
                children: [
                  // *** Hanger/Logo Image (NEW) ***
                  Image.asset(
                    'assets/images/hanger_logo.png', // Replaces the placeholder text
                    height: 1000,
                  ),
                ],
              ),
            ),

            // Main Form Container (Dark Green, Rounded Edges)
            Container(
              padding: const EdgeInsets.all(30.0),
              margin: const EdgeInsets.symmetric(horizontal: 20.0),
              decoration: BoxDecoration(
                color: darkGreenFormContainer,
                borderRadius: BorderRadius.circular(25.0),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // LOG IN Title (existing code)
                  const Center(
                    child: Text(
                      'LOG IN',
                      style: TextStyle(
                        fontFamily: customFont,
                        color: inputFieldBackground,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // EMAIL Field (existing code)
                  const Text('EMAIL', style: TextStyle(fontFamily: customFont, color: inputFieldBackground, fontSize: 16)),
                  const SizedBox(height: 5),
                  _buildInputField(color: inputFieldBackground),
                  const SizedBox(height: 20),

                  // PASSWORD Field (existing code)
                  const Text('PASSWORD', style: TextStyle(fontFamily: customFont, color: inputFieldBackground, fontSize: 16)),
                  const SizedBox(height: 5),
                  _buildInputField(color: inputFieldBackground, isPassword: true),
                  const SizedBox(height: 15),

                  // REMEMBER ME and FORGOT PASSWORD? (existing code)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.check_box, color: Colors.white, size: 20),
                          const SizedBox(width: 5),
                          const Text('REMEMBER ME', style: TextStyle(fontFamily: customFont, color: inputFieldBackground, fontSize: 14)),
                        ],
                      ),
                      const Text('FORGOT PASSWORD?', style: TextStyle(fontFamily: customFont, color: inputFieldBackground, fontSize: 14, decoration: TextDecoration.underline)),
                    ],
                  ),
                  const SizedBox(height: 30),

                  // LOG IN Button (existing code)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        // Implement login logic here (e.g., Firebase Authentication)
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: buttonColor,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                      ),
                      child: const Text(
                        'LOG IN',
                        style: TextStyle(fontFamily: customFont, fontSize: 20, color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // OR SIGN IN WITH (existing code)
                  const Center(
                    child: Text(
                      'OR SIGN IN WITH',
                      style: TextStyle(fontFamily: customFont, color: inputFieldBackground, fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 15),

                  // *** Social Media Icons (NEW) ***
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Facebook Icon
                      Image.asset('assets/images/facebook_icon.png', height: 120),
                      const SizedBox(width: 15),
                      // Google Icon
                      Image.asset('assets/images/google_icon.png', height: 120),
                      const SizedBox(width: 15),
                      // Apple Icon
                      Image.asset('assets/images/apple_icon.png', height: 120),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // DON'T HAVE AN ACCOUNT? SIGN UP (existing code)
                  const Center(
                    child: Text(
                      "DON'T HAVE AN ACCOUNT? SIGN UP",
                      style: TextStyle(fontFamily: customFont, color: inputFieldBackground, fontSize: 16, decoration: TextDecoration.underline),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField({required Color color, bool isPassword = false})
  {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: TextField(
        obscureText: isPassword,
        style: const TextStyle(fontSize: 18),
        decoration: const InputDecoration(
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 10.0, horizontal: 0),
        ),
      ),
    );
  }
}