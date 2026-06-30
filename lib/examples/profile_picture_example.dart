import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:final_project_/services/profile_picture_service.dart';
import 'package:final_project_/widgets/profile_picture_widget.dart';


/// Example 1: Using the ProfilePictureWidget (Recommended - Easiest)
class ProfilePictureWidgetExample extends StatefulWidget {
  @override
  State<ProfilePictureWidgetExample> createState() =>
      _ProfilePictureWidgetExampleState();
}

class _ProfilePictureWidgetExampleState
    extends State<ProfilePictureWidgetExample> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile Picture Widget')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Display and edit profile picture
            ProfilePictureWidget(
              userId: 'user123',
              radius: 60,
              editable: true,
              onPictureUpdated: () {
                print('Profile picture updated!');
              },
            ),
            const SizedBox(height: 20),
            const Text('Tap the camera icon to change picture'),
          ],
        ),
      ),
    );
  }
}

/// Example 2: Manual implementation with ProfilePictureService
class ManualProfilePictureExample extends StatefulWidget {
  @override
  State<ManualProfilePictureExample> createState() =>
      _ManualProfilePictureExampleState();
}

class _ManualProfilePictureExampleState
    extends State<ManualProfilePictureExample> {
  final ProfilePictureService _profileService = ProfilePictureService();
  final ImagePicker _imagePicker = ImagePicker();
  bool _isLoading = false;
  String? _profilePictureUrl;

  @override
  void initState() {
    super.initState();
    _loadProfilePicture();
  }

  Future<void> _loadProfilePicture() async {
    try {
      final url = await _profileService.getCurrentUserProfilePictureUrl();
      setState(() => _profilePictureUrl = url);
    } catch (e) {
      print('Error loading profile picture: $e');
    }
  }

  Future<void> _uploadProfilePicture() async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (pickedFile == null) return;

      setState(() => _isLoading = true);

      final imageFile = File(pickedFile.path);
      final imageUrl =
          await _profileService.uploadProfilePictureToStorage(imageFile);

      setState(() {
        _profilePictureUrl = imageUrl;
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile picture uploaded successfully')),
      );
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manual Profile Picture')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 60,
              backgroundColor: Colors.grey.shade300,
              backgroundImage: _profilePictureUrl != null
                  ? NetworkImage(_profilePictureUrl!)
                  : null,
              child: _profilePictureUrl == null
                  ? Icon(Icons.person, size: 60, color: Colors.grey.shade600)
                  : null,
            ),
            const SizedBox(height: 20),
            _isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton.icon(
                    onPressed: _uploadProfilePicture,
                    icon: const Icon(Icons.upload),
                    label: const Text('Upload Picture'),
                  ),
          ],
        ),
      ),
    );
  }
}

/// Example 3: Advanced usage with streaming
class StreamingProfilePictureExample extends StatefulWidget {
  final String userId;

  const StreamingProfilePictureExample({required this.userId});

  @override
  State<StreamingProfilePictureExample> createState() =>
      _StreamingProfilePictureExampleState();
}

class _StreamingProfilePictureExampleState
    extends State<StreamingProfilePictureExample> {
  final ProfilePictureService _profileService = ProfilePictureService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Streaming Profile Picture')),
      body: Center(
        child: StreamBuilder<String?>(
          stream: _profileService.streamProfilePictureUrl(widget.userId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const CircularProgressIndicator();
            }

            if (snapshot.hasError) {
              return Text('Error: ${snapshot.error}');
            }

            final imageUrl = snapshot.data;

            return CircleAvatar(
              radius: 60,
              backgroundColor: Colors.grey.shade300,
              backgroundImage:
                  imageUrl != null ? NetworkImage(imageUrl) : null,
              child: imageUrl == null
                  ? Icon(Icons.person, size: 60, color: Colors.grey.shade600)
                  : null,
            );
          },
        ),
      ),
    );
  }
}

/// Example 4: Complete profile page with picture management
class CompleteProfilePageExample extends StatefulWidget {
  @override
  State<CompleteProfilePageExample> createState() =>
      _CompleteProfilePageExampleState();
}

class _CompleteProfilePageExampleState
    extends State<CompleteProfilePageExample> {
  final ProfilePictureService _profileService = ProfilePictureService();
  Map<String, dynamic>? _userProfile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    try {
      final profile = await _profileService.getCurrentUserProfile();
      setState(() {
        _userProfile = profile;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      print('Error loading profile: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Profile picture with edit capability
            ProfilePictureWidget(
              userId: _userProfile?['uid'] ?? '',
              radius: 70,
              editable: true,
              onPictureUpdated: _loadUserProfile,
            ),
            const SizedBox(height: 20),

            // User info
            Text(
              _userProfile?['name'] ?? 'User',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _userProfile?['email'] ?? '',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 30),

            // Profile info card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Profile Information',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildInfoRow('Phone', _userProfile?['phone'] ?? 'N/A'),
                    _buildInfoRow('Location', _userProfile?['location'] ?? 'N/A'),
                    _buildInfoRow(
                      'Member Since',
                      _userProfile?['createdAt']?.toString() ?? 'N/A',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value, style: TextStyle(color: Colors.grey.shade600)),
        ],
      ),
    );
  }
}
