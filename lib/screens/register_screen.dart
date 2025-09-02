import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'login_screen.dart';

const String baseUrl = "https://codersao.in/autoapp-api";

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final pass = TextEditingController();
  final gender = TextEditingController();
  final dept = TextEditingController();
  final roll = TextEditingController();
  final dob = TextEditingController();
  final picker = ImagePicker();

  File? pickedImage;
  String? dpUrl;
  String role = 'student';
  String? message;
  bool loading = false;

  Future<void> pickImage() async {
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (picked != null) {
      setState(() {
        pickedImage = File(picked.path);
      });
      await uploadImage(pickedImage!);
    }
  }

  Future<void> uploadImage(File imageFile) async {
    final uri = Uri.parse('$baseUrl/upload_dp.php');
    final request = http.MultipartRequest('POST', uri)
      ..files.add(await http.MultipartFile.fromPath('dp', imageFile.path));
    final response = await request.send();

    final respStr = await response.stream.bytesToString();
    final jsonResp = jsonDecode(respStr);

    if (response.statusCode == 200 && jsonResp['success'] == true) {
      setState(() {
        dpUrl = jsonResp['dp_url'];
      });
    } else {
      setState(() {
        message = jsonResp['message'] ?? 'Failed to upload image';
      });
    }
  }

  Future<void> register() async {
    setState(() => loading = true);

    final response = await http.post(
      Uri.parse("$baseUrl/register.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "name": name.text,
        "phone": phone.text,
        "password": pass.text,
        "dp_url": dpUrl ?? "",
        "gender": gender.text,
        "department": dept.text,
        "roll_no": roll.text,
        "dob": dob.text,
        "role": role,
      }),
    );

    final result = jsonDecode(response.body);
    setState(() {
      loading = false;
      message = result['message'];
    });

    if (result['success']) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  ImageProvider getDefaultImageByGender(String gender) {
    switch (gender.toLowerCase()) {
      case 'male':
        return const AssetImage('assets/default_male.png');
      case 'female':
        return const AssetImage('assets/default_female.png');
      default:
        return const AssetImage('assets/default_other.png');
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedGender = gender.text.toLowerCase();

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                elevation: 12,
                color: Colors.white.withOpacity(0.95),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 32,
                  ),
                  child: Column(
                    children: [
                      const Text(
                        "Create Account",
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A237E),
                        ),
                      ),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: pickImage,
                        child: CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.grey.shade300,
                          backgroundImage: pickedImage != null
                              ? FileImage(pickedImage!)
                              : (dpUrl != null && dpUrl!.isNotEmpty
                                    ? NetworkImage(dpUrl!)
                                    : getDefaultImageByGender(selectedGender)),
                          child: (dpUrl == null && pickedImage == null)
                              ? const Icon(
                                  Icons.add_a_photo,
                                  size: 32,
                                  color: Colors.black54,
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildTextField(name, "Full Name"),
                      _buildTextField(
                        phone,
                        "Phone Number",
                        keyboard: TextInputType.phone,
                      ),
                      _buildTextField(pass, "Password", obscure: true),
                      _buildDropdown(gender, "Gender", [
                        "Male",
                        "Female",
                        "Other",
                      ]),
                      _buildTextField(dept, "Department"),
                      _buildTextField(roll, "Roll Number"),
                      _buildTextField(dob, "Date of Birth (yyyy-mm-dd)"),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        value: role,
                        decoration: const InputDecoration(
                          labelText: "Register as",
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        items: ["student", "driver"]
                            .map(
                              (e) => DropdownMenuItem(value: e, child: Text(e)),
                            )
                            .toList(),
                        onChanged: (val) => setState(() => role = val!),
                      ),
                      const SizedBox(height: 20),
                      if (message != null)
                        Text(
                          message!,
                          style: TextStyle(
                            color: message!.toLowerCase().contains("success")
                                ? Colors.green
                                : Colors.red,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: loading ? null : register,
                          icon: loading
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.app_registration),
                          label: Text(loading ? "Registering..." : "Register"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1A237E),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LoginScreen(),
                            ),
                          );
                        },
                        child: const Text("Already have an account? Login"),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    bool obscure = false,
    TextInputType keyboard = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboard,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  Widget _buildDropdown(
    TextEditingController controller,
    String label,
    List<String> items,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: DropdownButtonFormField<String>(
        value: controller.text.isNotEmpty ? controller.text : null,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
        items: items
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: (val) => setState(() => controller.text = val ?? ''),
      ),
    );
  }
}
