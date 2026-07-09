import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:untitled/screens/login_signup/login_signup_screen.dart';

class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  final usernameCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();

  final firestore = FirebaseFirestore.instance;

  bool loading = false;

  Future<void> signup() async {
    final username = usernameCtrl.text.trim();
    final password = passwordCtrl.text.trim();

    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Fill all fields")),
      );
      return;
    }

    setState(() {
      loading = true;
    });

    try {
      final existingUser = await firestore
          .collection("users")
          .where("username", isEqualTo: username)
          .limit(1)
          .get();

      if (existingUser.docs.isNotEmpty) {
        setState(() {
          loading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Username already taken")),
        );
        return;
      }

      // CREATE NEW USER
      await firestore.collection("users").add({
        "username": username,
        "password": password,
        "role": "user",
        "currentRound": 1,
        "createdAt": FieldValue.serverTimestamp(),
      });

      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Signup Success")),
      );

      usernameCtrl.clear();
      passwordCtrl.clear();

      // IF THE REGISTRATION IS SUCCESS, REDIRECT BACK TO LOGIN PAGE
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => LoginSignupScreen(),
        ),
      );

    } catch (e) {
      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),

      child: Column(
        children: [
          TextField(
            controller: usernameCtrl,
            decoration: const InputDecoration(
              labelText: "Username",
            ),
          ),

          const SizedBox(height: 16),

          TextField(
            controller: passwordCtrl,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: "Password",
            ),
          ),

          const SizedBox(height: 20),

          ElevatedButton(
            onPressed: loading ? null : signup,
            child: loading
                ? const CircularProgressIndicator()
                : const Text("Create Account"),
          ),
        ],
      ),
    );
  }
}