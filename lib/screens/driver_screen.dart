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

const String baseUrl = "https://codersao.in/autoapp-api";

class DriverScreen extends StatefulWidget {
  final Map user;
  const DriverScreen({super.key, required this.user});

  @override
  State<DriverScreen> createState() => _DriverScreenState();
}

class _DriverScreenState extends State<DriverScreen> {
  String? selectedPlace;
  bool isOnline = true;
  late final MapController _mapController;
  List requests = [];
  List allDrivers = [];
  Timer? _timer;

  final places = [
    "Main Gate",
    "Boys Hostel",
    "Girls Hostel",
    "Academic Building",
    "CUPRDF",
    "Porta Inner Rd",
    "Transit Academic Block",
  ];

  final locationCoordinates = {
    "Main Gate": {"lat": 30.127741, "lng": 74.790260},
    "Boys Hostel": {"lat": 30.140504, "lng": 74.794292},
    "Girls Hostel": {"lat": 30.141780, "lng": 74.793804},
    "Academic Building": {"lat": 30.136439, "lng": 74.789963},
    "CUPRDF": {"lat": 30.138453, "lng": 74.789200},
    "Porta Inner Rd": {"lat": 30.136842, "lng": 74.789302},
    "Transit Academic Block": {"lat": 30.137902, "lng": 74.787583},
  };

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    fetchRequests();
    fetchAllDrivers();
    _timer = Timer.periodic(const Duration(seconds: 20), (_) {
      fetchRequests();
      fetchAllDrivers();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> fetchRequests() async {
    final res = await http.get(Uri.parse("$baseUrl/get_requests.php"));
    if (res.statusCode == 200) {
      setState(() => requests = jsonDecode(res.body));
    }
  }

  Future<void> fetchAllDrivers() async {
    final res = await http.get(Uri.parse("$baseUrl/get_locations.php"));
    if (res.statusCode == 200) {
      setState(() => allDrivers = jsonDecode(res.body));
    }
  }

  Future<void> updateLocation() async {
    final loc = locationCoordinates[selectedPlace];
    if (loc == null) return;

    final response = await http.post(
      Uri.parse("$baseUrl/update_location.php"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "driver_id": widget.user['id'],
        "lat": loc["lat"],
        "lng": loc["lng"],
        "location_tag": selectedPlace,
        "is_online": isOnline ? 1 : 0,
      }),
    );
    final result = jsonDecode(response.body);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result['success'] ? "✅ Location Updated" : "❌ Update Failed",
        ),
        backgroundColor: result['success'] ? Colors.green : Colors.red,
      ),
    );
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (context.mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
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
        title: Text("Driver - $name"),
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
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: CircleAvatar(radius: 18, backgroundImage: dpImage),
            ),
          ),
          IconButton(icon: const Icon(Icons.logout), onPressed: logout),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(center: LatLng(30.136439, 74.789963), zoom: 16),
            children: [
              TileLayer(
                urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                userAgentPackageName: "com.example.autoapp",
              ),
              MarkerLayer(
                markers: [
                  // 🧑‍🎓 Student Requests (orange pin with tap dialog)
                  ...requests.map<Marker>((req) {
                    final lat = double.tryParse(req['lat'].toString()) ?? 0.0;
                    final lng = double.tryParse(req['lng'].toString()) ?? 0.0;
                    final studentName = req['name'] ?? "Unknown";
                    final department = req['department'] ?? "N/A";

                    return Marker(
                      point: LatLng(lat, lng),
                      width: 40,
                      height: 40,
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
                                  const Text(
                                    "📍 Student Request",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text("👤 Name: $studentName"),
                                  Text("🏢 Department: $department"),
                                ],
                              ),
                            ),
                          );
                        },
                        child: const Icon(
                          Icons.location_on,
                          size: 36,
                          color: Colors.orange,
                        ),
                      ),
                    );
                  }),

                  // 🚗 All Drivers (green/red car)
                  ...allDrivers.map<Marker>((driver) {
                    final lat =
                        double.tryParse(driver['lat'].toString()) ?? 0.0;
                    final lng =
                        double.tryParse(driver['lng'].toString()) ?? 0.0;
                    final tag = driver['location_tag'] ?? '';
                    final online = driver['is_online'] == 1;

                    return Marker(
                      point: LatLng(lat, lng),
                      width: 120,
                      height: 70,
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
                    );
                  }),
                ],
              ),
            ],
          ),
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Card(
                elevation: 5,
                color: Theme.of(context).cardColor.withOpacity(0.85),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "🗺️ Select your location:",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        value: selectedPlace,
                        hint: const Text("Select location"),
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                        ),
                        items: places.map((place) {
                          return DropdownMenuItem(
                            value: place,
                            child: Row(
                              children: [
                                const Icon(Icons.place, color: Colors.teal),
                                const SizedBox(width: 8),
                                Text(place),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (val) => setState(() => selectedPlace = val),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          const Text("🟢 Online Status: "),
                          Switch(
                            value: isOnline,
                            activeColor: Colors.green,
                            inactiveThumbColor: Colors.red,
                            onChanged: (val) => setState(() => isOnline = val),
                          ),
                          Text(
                            isOnline ? "Online" : "Offline",
                            style: TextStyle(
                              color: isOnline ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 30),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.update),
                          label: const Text("Update Location"),
                          onPressed: selectedPlace == null
                              ? null
                              : updateLocation,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
