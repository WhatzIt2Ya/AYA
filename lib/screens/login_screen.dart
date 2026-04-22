import 'package:flutter/material.dart';
import '../services/auth_services.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool isLogin = true;
  final email = TextEditingController();
  final password = TextEditingController();
  final name = TextEditingController();
  final familyId = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("AYA Login")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            TextField(controller: email, decoration: const InputDecoration(labelText: "Email")),
            TextField(controller: password, decoration: const InputDecoration(labelText: "Password"), obscureText: true),

            if (!isLogin) ...[
              TextField(controller: name, decoration: const InputDecoration(labelText: "Your Name")),
              TextField(controller: familyId, decoration: const InputDecoration(labelText: "Family ID")),
            ],

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () async {
                try {
                  if (isLogin) {
                    await AuthService().signIn(email.text.trim(), password.text.trim());
                  } else {
                    await AuthService().signUp(
                      email: email.text.trim(),
                      password: password.text.trim(),
                      displayName: name.text.trim(),
                      familyId: familyId.text.trim(),
                    );
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              },
              child: Text(isLogin ? "Log In" : "Sign Up"),
            ),

            TextButton(
              onPressed: () => setState(() => isLogin = !isLogin),
              child: Text(isLogin ? "Create account" : "Already have an account? Log in"),
            )
          ],
        ),
      ),
    );
  }
}
