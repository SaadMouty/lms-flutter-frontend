import 'package:flutter/material.dart';
import 'package:teachercourse/helper/TokenStorage.dart';
import 'package:teachercourse/services/user_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);
  static String id = 'Home Screen';
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, dynamic>? userData;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    try {
      final profile = await UserService.getProfile();
      setState(() {
        userData = profile;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load profile: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Home")),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : userData == null
              ? const Center(child: Text("No user data found!"))
              : Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Welcome, ${userData!['full_name'] ?? ''}",
                        style: const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      Text("Email: ${userData!['email'] ?? ''}"),
                      Text(
                          "Specialization: ${userData!['specialization'] ?? ''}"),
                      Text("Bio: ${userData!['bio'] ?? ''}"),
                      const SizedBox(height: 32),
                      ElevatedButton(
                        onPressed: () async {
                          String? token = await TokenStorage.getToken();
                          print('Saved token: $token');
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(token != null
                                  ? "Token موجود ✅"
                                  : "لا يوجد توكن ❌"),
                            ),
                          );
                        },
                        child: const Text("Print Token"),
                      ),
                    ],
                  ),
                ),
    );
  }
}
