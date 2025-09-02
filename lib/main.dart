import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const MyApp());
}

const String currentAppVersion = "1.0.0"; // Set your current version here
const String versionCheckUrl =
    "https://codersao.in/autoapp-api/version.php"; // Update if needed

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Future<bool> checkAppVersion() async {
    try {
      final response = await http
          .get(Uri.parse(versionCheckUrl))
          .timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final latest = data['latest_version'];
        final forceUpdate = data['force_update'] ?? false;
        if (currentAppVersion != latest && forceUpdate) {
          return false; // Need to update
        }
        return true;
      }
    } catch (e) {
      // Server not reachable
    }
    return false; // Assume update required if cannot connect
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tuk Tuk AUTO',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: Colors.white,
        useMaterial3: true,
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 2,
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
        ),
      ),
      home: FutureBuilder<bool>(
        future: checkAppVersion(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasData && snapshot.data == true) {
            return const SplashScreen();
          } else {
            return const ForceUpdateScreen();
          }
        },
      ),
    );
  }
}

class ForceUpdateScreen extends StatelessWidget {
  const ForceUpdateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: AlertDialog(
          title: const Text("Update Required"),
          content: const Text(
            "A new version of the app is available. Please update to continue.",
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                // TODO: Replace this with your Play Store / APK URL
                // You can use url_launcher to open the link
              },
              child: const Text("Update Now"),
            ),
          ],
        ),
      ),
    );
  }
}
