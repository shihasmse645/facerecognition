import 'package:flutter/material.dart';
import 'camera_verify_screen.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register Employee')),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const CameraVerifyScreen(),
              ),
            );
          },
          child: const Text("Open Camera"),
        ),
      ),
    );
  }
}
