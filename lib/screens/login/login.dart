import 'package:flutter/material.dart';
import 'package:grind/screens/login/SignInForm.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: const EdgeInsets.all(30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            const FlutterLogo(size: 300),
            const Text("Growth Requires Intentional Non-stop Disclipline"),
            const SignInForm(),
          ],
        ),
      ),
    );
  }
}
