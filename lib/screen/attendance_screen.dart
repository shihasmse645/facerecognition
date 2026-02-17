import 'package:flutter/material.dart';
import 'camera_verify_screen.dart';

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mark Attendance')),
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
          child: const Text("Start Scan"),
        ),
      ),
    );
  }
}
