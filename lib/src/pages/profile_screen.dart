import 'dart:io';

import 'package:consult/src/pages/change_password_screen.dart';
import 'package:consult/src/pages/edit_profile_screen.dart';
import 'package:consult/src/utils/theme_provider.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  Future<void> _pickAndUploadImage(BuildContext context) async {
  final user = FirebaseAuth.instance.currentUser!;
  final picker = ImagePicker();

  final pickedFile =
      await picker.pickImage(source: ImageSource.gallery);

  if (pickedFile == null) return;

  try {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Uploading image...")),
    );

    final file = File(pickedFile.path);

    final ref = FirebaseStorage.instance
        .ref()
        .child('profile_pictures')
        .child('${user.uid}.jpg');

    await ref.putFile(file);

    final downloadUrl = await ref.getDownloadURL();

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .update({'photoUrl': downloadUrl});

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Profile picture updated")),
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Error: $e")),
    );
  }
}

void _showThemeBottomSheet(BuildContext context) {
  final themeProvider =
      Provider.of<ThemeProvider>(context, listen: false);

  showModalBottomSheet(
    context: context,
    builder: (context) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [

          ListTile(
            title: const Text("System Default"),
            onTap: () {
              themeProvider.setTheme(ThemeMode.system);
              Navigator.pop(context);
            },
          ),

          ListTile(
            title: const Text("Light Mode"),
            onTap: () {
              themeProvider.setTheme(ThemeMode.light);
              Navigator.pop(context);
            },
          ),

          ListTile(
            title: const Text("Dark Mode"),
            onTap: () {
              themeProvider.setTheme(ThemeMode.dark);
              Navigator.pop(context);
            },
          ),
        ],
      );
    },
  );
}



  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;

    

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .snapshots(),
        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;

          final fullName = data['fullname'] ?? '';
          final email = data['email'] ?? '';
          final phone = data['phone'] ?? '';
          final photoUrl = data['photoUrl'];

          return SingleChildScrollView(
            child: Column(
              children: [

                // 🔵 PROFILE HEADER
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF2563EB), Color(0xFF1E40AF)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                  ),
                  child: Column(
                    children: [
                      GestureDetector(
  onTap: () async {
    await _pickAndUploadImage(context);
  },
  child: CircleAvatar(
    radius: 50,
    backgroundColor: Colors.white,
    backgroundImage:
        photoUrl != null ? NetworkImage(photoUrl) : null,
    child: photoUrl == null
        ? const Icon(Icons.camera_alt,
            size: 40, color: Colors.blue)
        : null,
  ),
),

                      const SizedBox(height: 15),
                      Text(
                        fullName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        email,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),

                      const SizedBox(height: 15),

ElevatedButton(
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.white,
    foregroundColor: Colors.blue,
  ),
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const EditProfileScreen(),
      ),
    );
  },
  child: const Text("Edit Profile"),
),

                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // 🔹 INFO SECTION
                _buildInfoTile(Icons.phone, "Phone", phone),

                const SizedBox(height: 20),

                // 🔹 STATS SECTION
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildStatCard(
                        "Applied",
                        FirebaseFirestore.instance
                            .collection('applications')
                            .where('userId',
                                isEqualTo: user.uid)
                            .snapshots(),
                      ),
                      _buildStatCard(
                        "Saved",
                        FirebaseFirestore.instance
                            .collection('saved_jobs')
                            .where('userId',
                                isEqualTo: user.uid)
                            .snapshots(),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // 🔴 LOGOUT BUTTON
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () async {
                      await FirebaseAuth.instance.signOut();
                      Navigator.pushReplacementNamed(
                          context, '/login');
                    },
                    child: const Text(
                      "Logout",
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                ListTile(
  leading: const Icon(Icons.lock),
  title: const Text("Change Password"),
  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ChangePasswordScreen(),
      ),
    );
  },
),

          const SizedBox(height: 30,),

           ListTile(
  leading: const Icon(Icons.dark_mode),
  title: const Text("Appearance"),
  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
  onTap: () {
    _showThemeBottomSheet(context);
  },
),


          const SizedBox(height: 30,)
              ],
            ),
          );
        },
      ),
    );
  }

    Widget _buildInfoTile(
      IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Card(
        child: ListTile(
          leading: Icon(icon, color: Colors.blue),
          title: Text(title),
          subtitle: Text(value.isEmpty ? "Not provided" : value),
        ),
      ),
    );
  }

  Widget _buildStatCard(
      String title, Stream<QuerySnapshot> stream) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: StreamBuilder<QuerySnapshot>(
            stream: stream,
            builder: (context, snapshot) {
              final count =
                  snapshot.hasData ? snapshot.data!.docs.length : 0;

              return Column(
                children: [
                  Text(
                    count.toString(),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(title),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}


