import 'package:flutter/material.dart';
import 'login.dart';
import 'signup.dart';

class LoginSignupScreen extends StatefulWidget {
  const LoginSignupScreen({super.key});

  @override
  State<LoginSignupScreen> createState() => _LoginSignupScreenState();
}

class _LoginSignupScreenState extends State<LoginSignupScreen> {
  bool isLogin = true;

  void toggle(bool value) {
    setState(() => isLogin = value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: 20),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                child: Row(
                  spacing: 10,
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => toggle(true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isLogin ? Colors.blue : Colors.grey[300],
                          foregroundColor: isLogin ? Colors.white : Colors.black,
                        ),
                        child: const Text("Login"),
                      ),
                    ),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => toggle(false),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: !isLogin ? Colors.blue : Colors.grey[300],
                          foregroundColor: !isLogin ? Colors.white : Colors.black,
                        ),
                        child: const Text("Sign Up"),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: isLogin ? const Login() : const Signup(),
                ),
              ),
            ],
          ),
        )
      ),
    );
  }
}