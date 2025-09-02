import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'events_screen.dart';
import 'string_extensions.dart';

class ProfileScreen extends StatefulWidget {
  final Map user;
  const ProfileScreen({super.key, required this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool hasUnreadEvents = true;

  void openEventsScreen() {
    setState(() {
      hasUnreadEvents = false;
    });

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EventsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.user['name'] ?? '';
    final email = widget.user['email'] ?? '';
    final userId = widget.user['id']?.toString() ?? '';
    final dpUrl = widget.user['dp_url'];

    // ✅ Safe gender handling
    final genderRaw = widget.user['gender'];
    final gender = (genderRaw ?? '').toString().toLowerCase().trim();

    // ✅ Fallback image based on gender
    ImageProvider fallbackImage = const AssetImage('assets/default_male.png');
    if (gender == 'female') {
      fallbackImage = const AssetImage('assets/default_female.png');
    } else if (gender == 'other') {
      fallbackImage = const AssetImage('assets/default_other.png');
    }

    final ImageProvider dpImage = (dpUrl != null && dpUrl.toString().isNotEmpty)
        ? NetworkImage(dpUrl)
        : fallbackImage;

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Profile"),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: "Edit Profile",
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Edit Profile coming soon...")),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 30),
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                CircleAvatar(radius: 60, backgroundImage: dpImage),
                IconButton(
                  icon: const Icon(Icons.camera_alt),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Upload DP feature coming soon."),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 15),
            Text(
              name,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Text(email, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 10),
            Text(
              "User ID: $userId",
              style: const TextStyle(color: Colors.grey),
            ),

            // ✅ Safe gender text
            Text(
              "Gender: ${gender.isEmpty ? 'N/A' : gender.capitalize()}",
              style: const TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 20),

            // 🔘 Events Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Stack(
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      minimumSize: const Size.fromHeight(50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.campaign),
                    label: const Text(
                      "View My Events",
                      style: TextStyle(fontSize: 16),
                    ),
                    onPressed: openEventsScreen,
                  ),
                  if (hasUnreadEvents)
                    const Positioned(
                      top: 5,
                      right: 10,
                      child: CircleAvatar(
                        radius: 6,
                        backgroundColor: Colors.red,
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 30),
            const Divider(),

            // 🔔 Events ListTile
            ListTile(
              leading: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.campaign, color: Colors.deepPurple),
                  if (hasUnreadEvents)
                    const Positioned(
                      right: -2,
                      top: -2,
                      child: CircleAvatar(
                        radius: 5,
                        backgroundColor: Colors.red,
                      ),
                    ),
                ],
              ),
              title: const Text(
                "My Events",
                style: TextStyle(color: Colors.deepPurple),
              ),
              onTap: openEventsScreen,
            ),

            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text("Settings"),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Settings coming soon...")),
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Logout", style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
