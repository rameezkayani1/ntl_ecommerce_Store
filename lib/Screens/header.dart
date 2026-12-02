import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ProfileHeader extends StatefulWidget {
  const _ProfileHeader();

  @override
  State<_ProfileHeader> createState() => _ProfileHeaderState();
}

class _ProfileHeaderState extends State<_ProfileHeader> {
  String name = 'Ayesha Khan';
  String email = 'ayesha.khan@email.com';
  String? profileImage;

  final ImagePicker picker = ImagePicker();

  final TextEditingController nameController = TextEditingController();

  final TextEditingController emailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  // LOAD PROFILE
  Future<void> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      name = prefs.getString('profile_name') ?? 'Ayesha Khan';
      email = prefs.getString('profile_email') ?? 'ayesha.khan@email.com';
      profileImage = prefs.getString('profile_image');
    });
  }

  // PICK AND SAVE IMAGE AS BASE64
  Future<void> pickProfileImage() async {
    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
        maxWidth: 600,
        maxHeight: 600,
      );

      if (image == null) return;

      final bytes = await File(image.path).readAsBytes();
      final base64Image = base64Encode(bytes);

      final prefs = await SharedPreferences.getInstance();

      await prefs.setString('profile_image', base64Image);

      if (!mounted) return;

      setState(() {
        profileImage = base64Image;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Profile image updated!')));
    } catch (e) {
      debugPrint('Image picker error: $e');
    }
  }

  // SAVE PROFILE
  Future<void> saveProfile() async {
    final newName = nameController.text.trim();
    final newEmail = emailController.text.trim();

    if (newName.isEmpty || newEmail.isEmpty || !newEmail.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid name and email')),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('profile_name', newName);
    await prefs.setString('profile_email', newEmail);

    if (!mounted) return;

    setState(() {
      name = newName;
      email = newEmail;
    });

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated successfully!')),
    );
  }

  // EDIT PROFILE DIALOG
  void editProfile() {
    nameController.text = name;
    emailController.text = email;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Profile'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(onPressed: saveProfile, child: const Text('Save')),
          ],
        );
      },
    );
  }

  // PROFILE AVATAR
  Widget profileAvatar(Color primary) {
    return GestureDetector(
      onTap: pickProfileImage,
      child: Stack(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: primary.withOpacity(0.12),
            backgroundImage: profileImage != null
                ? MemoryImage(base64Decode(profileImage!))
                : null,
            child: profileImage == null
                ? Text(
                    name.isNotEmpty
                        ? name
                              .trim()
                              .split(' ')
                              .map((e) => e[0])
                              .take(2)
                              .join()
                              .toUpperCase()
                        : 'U',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: primary,
                    ),
                  )
                : null,
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.blue,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.camera_alt,
                color: Colors.white,
                size: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          profileAvatar(primary),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(email, style: const TextStyle(color: Colors.black54)),
              ],
            ),
          ),
          OutlinedButton(onPressed: editProfile, child: const Text('Edit')),
        ],
      ),
    );
  }
}
