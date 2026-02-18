import 'package:activity/main.dart';
import 'package:flutter/cupertino.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final box = Hive.box("database");
  bool hidePassword = true;
  String msg = "";
  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();

  void _signUp() {
    if (_username.text.trim().isEmpty || _password.text.trim().isEmpty) {
      setState(() => msg = "Username and password cannot be empty.");
      return;
    }
    box.put("username", _username.text.trim());
    box.put("password", _password.text.trim());
    box.put("biometrics", false);
    Navigator.pushReplacement(
        context, CupertinoPageRoute(builder: (_) => const LoginPage()));
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: const Color(0xFF000000),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 60),

              const Text(
                'Create Account',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  color: CupertinoColors.white,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Your data stays locally on this device',
                style: TextStyle(fontSize: 15, color: Color(0xFF8E8E93)),
              ),
              const SizedBox(height: 36),

              _inputField(
                controller: _username,
                placeholder: 'Username',
                icon: CupertinoIcons.person,
              ),
              const SizedBox(height: 12),

              _inputField(
                controller: _password,
                placeholder: 'Password',
                icon: CupertinoIcons.lock,
                obscure: hidePassword,
                suffix: GestureDetector(
                  onTap: () => setState(() => hidePassword = !hidePassword),
                  child: Padding(
                    padding: const EdgeInsets.only(right: 14),
                    child: Icon(
                      hidePassword
                          ? CupertinoIcons.eye
                          : CupertinoIcons.eye_slash,
                      color: const Color(0xFF636366),
                      size: 18,
                    ),
                  ),
                ),
              ),

              if (msg.isNotEmpty) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      CupertinoIcons.exclamationmark_circle_fill,
                      color: CupertinoColors.destructiveRed,
                      size: 14,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        msg,
                        style: const TextStyle(
                          color: CupertinoColors.destructiveRed,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 24),

              GestureDetector(
                onTap: _signUp,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  decoration: BoxDecoration(
                    color: CupertinoColors.white,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Center(
                    child: Text(
                      'SIGN UP',
                      style: TextStyle(
                        color: CupertinoColors.black,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required String placeholder,
    required IconData icon,
    bool obscure = false,
    Widget? suffix,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(11),
      ),
      child: CupertinoTextField(
        controller: controller,
        placeholder: placeholder,
        placeholderStyle:
        const TextStyle(color: Color(0xFF48484A), fontSize: 15),
        style: const TextStyle(color: CupertinoColors.white, fontSize: 15),
        obscureText: obscure,
        prefix: Padding(
          padding: const EdgeInsets.only(left: 14),
          child: Icon(icon, color: const Color(0xFF636366), size: 18),
        ),
        suffix: suffix,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
        decoration: const BoxDecoration(),
      ),
    );
  }
}