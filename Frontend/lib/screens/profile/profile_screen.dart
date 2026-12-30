
import 'package:flutter/material.dart';

import '../../core/services/storage_service.dart';
import '../../core/services/user_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final UserService userService = UserService();

  Map<String, dynamic>? userData;
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      final userId = await StorageService.getUserId();

      if (userId == null) {
        throw Exception('User ID not found. Please login again.');
      }

      final response = await userService.getProfile(userId);

      if (!mounted) return;

      setState(() {
        userData = Map<String, dynamic>.from(response.data);
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Unable to load profile. Please try again.';
        isLoading = false;
      });

      debugPrint('Profile Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 50, color: Colors.red),
                      const SizedBox(height: 12),
                      Text(errorMessage!),
                      const SizedBox(height: 15),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            isLoading = true;
                            errorMessage = null;
                          });
                          loadProfile();
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _buildProfile(),
    );
  }

  Widget _buildProfile() {
    final name = userData?['full_name']?.toString() ?? 'Not available';
    final email = userData?['email']?.toString() ?? 'Not available';
    final faceRegistered = userData?['face_registered'] == true;

    return RefreshIndicator(
      onRefresh: loadProfile,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 25),

          CircleAvatar(
            radius: 55,
            backgroundColor: Colors.blue.shade100,
            child: Icon(
              Icons.person,
              size: 65,
              color: Colors.blue.shade800,
            ),
          ),

          const SizedBox(height: 18),

          Center(
            child: Text(
              name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 8),

          Center(
            child: Text(
              email,
              style: const TextStyle(color: Colors.grey),
            ),
          ),

          const SizedBox(height: 30),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text('Full Name'),
                  subtitle: Text(name),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: const Text('Email'),
                  subtitle: Text(email),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.face_outlined),
                  title: const Text('Face Registration'),
                  subtitle: Text(
                    faceRegistered ? 'Registered' : 'Not Registered',
                  ),
                  trailing: Icon(
                    faceRegistered ? Icons.check_circle : Icons.cancel,
                    color: faceRegistered ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
