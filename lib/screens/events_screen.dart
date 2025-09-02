import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'video_player_screen.dart';
import 'pdf_viewer_screen.dart'; // make sure this exists

const String baseUrl = "https://codersao.in/autoapp-api";

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  List events = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchEvents();
  }

  Future<void> fetchEvents() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/get_events.php"));
      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        setState(() {
          events = data;
          isLoading = false;
        });
      } else {
        throw Exception("Failed to load events");
      }
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error loading events: $e")));
    }
  }

  bool _isImage(String url) =>
      url.toLowerCase().endsWith(".jpg") ||
      url.toLowerCase().endsWith(".jpeg") ||
      url.toLowerCase().endsWith(".png");

  bool _isVideo(String url) =>
      url.toLowerCase().endsWith(".mp4") ||
      url.toLowerCase().endsWith(".webm") ||
      url.toLowerCase().endsWith(".mov");

  bool _isPDF(String url) => url.toLowerCase().endsWith(".pdf");

  void _openFullImage(String imageUrl) {
    showDialog(
      context: context,
      builder: (_) =>
          Dialog(child: InteractiveViewer(child: Image.network(imageUrl))),
    );
  }

  void _openFile(String fileUrl) {
    if (_isImage(fileUrl)) {
      _openFullImage(fileUrl);
    } else if (_isVideo(fileUrl)) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => VideoPlayerScreen(videoUrl: fileUrl)),
      );
    } else if (_isPDF(fileUrl)) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PDFViewerScreen(pdfUrl: fileUrl)),
      );
    } else {
      launchUrl(Uri.parse(fileUrl), mode: LaunchMode.externalApplication);
    }
  }

  void _shareFile(String url) {
    Share.share("Check this out: $url");
  }

  Widget _buildCustomAdCard() {
    return Card(
      color: Colors.orange[50],
      margin: const EdgeInsets.symmetric(vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 4,
      child: ListTile(
        leading: const Icon(Icons.campaign, color: Colors.deepOrange, size: 40),
        title: const Text("🔥 CUPB TechFest 2025"),
        subtitle: const Text("Don't miss workshops, events & mega prizes!"),
        trailing: const Icon(Icons.arrow_forward_ios, color: Colors.deepOrange),
        onTap: () {
          launchUrl(
            Uri.parse("https://cupb.ac.in/techfest"),
            mode: LaunchMode.externalApplication,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("🎉 CUPB Events")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : events.isEmpty
          ? const Center(child: Text("No events found."))
          : ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: events.length + 1,
              itemBuilder: (context, index) {
                if (index == 1) return _buildCustomAdCard();

                final eventIndex = index > 1 ? index - 1 : index;
                if (eventIndex >= events.length) return const SizedBox();

                final event = events[eventIndex];
                final title = event['title'] ?? 'Untitled';
                final fileUrl = event['image_url'] ?? '';
                final description = event['description'] ?? '';
                final date = event['date'] ?? '';

                if (fileUrl.isEmpty ||
                    Uri.tryParse(fileUrl)?.isAbsolute != true) {
                  return const SizedBox();
                }

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  elevation: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_isImage(fileUrl))
                        GestureDetector(
                          onTap: () => _openFullImage(fileUrl),
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(15),
                            ),
                            child: Image.network(
                              fileUrl,
                              height: 200,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  const Icon(Icons.broken_image, size: 80),
                            ),
                          ),
                        )
                      else if (_isVideo(fileUrl))
                        GestureDetector(
                          onTap: () => _openFile(fileUrl),
                          child: const Padding(
                            padding: EdgeInsets.all(20),
                            child: Center(
                              child: Icon(
                                Icons.play_circle_fill,
                                size: 80,
                                color: Colors.blue,
                              ),
                            ),
                          ),
                        )
                      else
                        ListTile(
                          leading: _isPDF(fileUrl)
                              ? const Icon(
                                  Icons.picture_as_pdf,
                                  color: Colors.red,
                                )
                              : const Icon(Icons.insert_drive_file),
                          title: Text(fileUrl.split('/').last),
                          trailing: IconButton(
                            icon: const Icon(Icons.open_in_new),
                            onPressed: () => _openFile(fileUrl),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (description.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  description,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ),
                            if (date.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  date,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(
                          right: 8,
                          bottom: 6,
                          top: 4,
                        ),
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: IconButton(
                            icon: const Icon(Icons.share),
                            onPressed: () => _shareFile(fileUrl),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
