import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart'; // <- Add this to pubspec.yaml

class SuspendedScreen extends StatelessWidget {
  const SuspendedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.red.shade50,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Lottie.asset(
                'assets/locked.json', // <-- Add Lottie animation file
                height: 180,
                repeat: true,
              ),
              const SizedBox(height: 20),
              const Text(
                "Access Denied",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.redAccent,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "Your account has been suspended or not approved yet.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.black87),
              ),
              const SizedBox(height: 10),
              const Text(
                "Contact support at:",
                style: TextStyle(fontSize: 15, color: Colors.black54),
              ),
              const SizedBox(height: 6),
              SelectableText(
                "tuktukcupb@gmail.com",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.deepPurple,
                  decoration: TextDecoration.underline,
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.arrow_back),
                label: const Text("Back to Login"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
