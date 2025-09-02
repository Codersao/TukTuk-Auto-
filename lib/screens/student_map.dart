import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'login_screen.dart';
import 'profile_screen.dart';
import 'events_screen.dart';
// ✅ IMPORTANT: Add this import

const String baseUrl = "https://codersao.in/autoapp-api";

class StudentMap extends StatefulWidget {
  final Map user;
  const StudentMap({super.key, required this.user});

  @override
  State<StudentMap> createState() => _StudentMapState();
}

class _StudentMapState extends State<StudentMap> {
  List drivers = [];
  LatLng? requestedLocation;
  Timer? _timer;
  Timer? requestMarkerTimer;
  late final MapController _mapController;

  final LatLng studentLocation = LatLng(30.136439, 74.789963); // CUPB

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    fetchDrivers();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) => fetchDrivers());
  }

  @override
  void dispose() {
    _timer?.cancel();
    requestMarkerTimer?.cancel();
    super.dispose();
  }

  Future<void> fetchDrivers() async {
    final response = await http.get(Uri.parse('$baseUrl/get_locations.php'));
    if (response.statusCode == 200) {
      setState(() => drivers = jsonDecode(response.body));
    }
  }

  Future<void> requestAutoAt(LatLng pos) async {
    final response = await http.post(
      Uri.parse('$baseUrl/request_auto.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "student_id": widget.user['id'],
        "lat": pos.latitude,
        "lng": pos.longitude,
      }),
    );

    final result = jsonDecode(response.body);
    if (result['success']) {
      setState(() => requestedLocation = pos);
      requestMarkerTimer?.cancel();
      requestMarkerTimer = Timer(const Duration(minutes: 3), () {
        setState(() => requestedLocation = null);
      });
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result['success'] ? "✅ Auto Requested" : "❌ Request Failed",
        ),
        backgroundColor: result['success'] ? Colors.green : Colors.red,
      ),
    );
  }

  void onMapTap(LatLng tapped) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Request Auto"),
        content: const Text("Do you want to request an auto at this location?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              requestAutoAt(tapped);
            },
            child: const Text("Request"),
          ),
        ],
      ),
    );
  }

  void findNearestAuto() {
    double minDistance = double.infinity;
    LatLng? nearest;

    for (var driver in drivers) {
      if (driver['is_online'] == 1) {
        final lat = double.tryParse(driver['lat'].toString()) ?? 0.0;
        final lng = double.tryParse(driver['lng'].toString()) ?? 0.0;
        final dist = const Distance().as(
          LengthUnit.Meter,
          studentLocation,
          LatLng(lat, lng),
        );
        if (dist < minDistance) {
          minDistance = dist;
          nearest = LatLng(lat, lng);
        }
      }
    }

    if (nearest != null) {
      _mapController.move(nearest, 17.5);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("No online auto found.")));
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final name = widget.user['name'] ?? '';
    final dpUrl = widget.user['dp_url'] ?? '';
    final gender = (widget.user['gender'] ?? '').toLowerCase();

    ImageProvider dpImage;
    if (dpUrl.isNotEmpty) {
      dpImage = NetworkImage(dpUrl);
    } else if (gender == 'female') {
      dpImage = const AssetImage("assets/default_female.png");
    } else if (gender == 'other') {
      dpImage = const AssetImage("assets/default_other.png");
    } else {
      dpImage = const AssetImage("assets/default_male.png");
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("CUPB AutoApp"),
        actions: [
          IconButton(
            icon: const Icon(Icons.campaign),
            tooltip: "Events",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EventsScreen()),
              );
            },
          ),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProfileScreen(user: widget.user),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.only(right: 15),
              child: CircleAvatar(radius: 18, backgroundImage: dpImage),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: logout,
            tooltip: "Logout",
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              center: studentLocation,
              zoom: 16,
              onTap: (_, latLng) => onMapTap(latLng),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.autoapp',
              ),
              MarkerLayer(
                markers: [
                  ...drivers.map<Marker>((driver) {
                    final lat =
                        double.tryParse(driver['lat'].toString()) ?? 0.0;
                    final lng =
                        double.tryParse(driver['lng'].toString()) ?? 0.0;
                    final tag = driver['location_tag'] ?? '';
                    final online = driver['is_online'] == 1;
                    final name = driver['name'] ?? 'Auto';

                    return Marker(
                      point: LatLng(lat, lng),
                      width: 120,
                      height: 70,
                      child: GestureDetector(
                        onTap: () {
                          showModalBottomSheet(
                            context: context,
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(20),
                              ),
                            ),
                            builder: (_) => Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    "Auto Driver: $name",
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text("Location: $tag"),
                                  Text(
                                    "Status: ${online ? "Online" : "Offline"}",
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                        child: Column(
                          children: [
                            Icon(
                              Icons.directions_car,
                              color: online ? Colors.green : Colors.red,
                              size: 30,
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.5),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                tag,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  if (requestedLocation != null)
                    Marker(
                      point: requestedLocation!,
                      width: 80,
                      height: 80,
                      child: const Icon(
                        Icons.location_pin,
                        size: 50,
                        color: Colors.purple,
                      ),
                    ),
                ],
              ),
            ],
          ),

          // Welcome Banner
          Positioned(
            top: 10,
            left: 15,
            right: 15,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[900] : Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: isDark ? Colors.black : Colors.grey.shade400,
                    blurRadius: 8,
                    offset: const Offset(2, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProfileScreen(user: widget.user),
                        ),
                      );
                    },
                    child: CircleAvatar(radius: 18, backgroundImage: dpImage),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Hi $name! You're at CUPB 🏫",
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Find Auto Button
          Positioned(
            bottom: 20,
            right: 20,
            child: FloatingActionButton.extended(
              onPressed: findNearestAuto,
              icon: const Icon(Icons.location_searching),
              label: const Text("Find Auto"),
            ),
          ),
        ],
      ),
    );
  }
}
