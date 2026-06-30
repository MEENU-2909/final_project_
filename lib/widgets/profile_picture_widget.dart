import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:final_project_/services/profile_picture_service.dart';

class ProfilePictureWidget extends StatefulWidget {
  final String userId;
  final double radius;
  final VoidCallback? onPictureUpdated;
  final bool editable;

  const ProfilePictureWidget({
    Key? key,
    required this.userId,
    this.radius = 50,
    this.onPictureUpdated,
    this.editable = false,
  }) : super(key: key);

  @override
  State<ProfilePictureWidget> createState() => _ProfilePictureWidgetState();
}

class _ProfilePictureWidgetState extends State<ProfilePictureWidget> {
  final ProfilePictureService _profileService = ProfilePictureService();
  final ImagePicker _imagePicker = ImagePicker();
  bool _isLoading = false;

  Future<void> _pickAndUploadImage() async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (pickedFile == null) return;

      setState(() => _isLoading = true);

      final imageFile = File(pickedFile.path);
      await _profileService.updateProfilePicture(imageFile);

      if (mounted) {
        setState(() => _isLoading = false);
        widget.onPictureUpdated?.call();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile picture updated successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _deleteProfilePicture() async {
    try {
      setState(() => _isLoading = true);
      await _profileService.deleteProfilePicture(widget.userId);

      if (mounted) {
        setState(() => _isLoading = false);
        widget.onPictureUpdated?.call();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile picture deleted')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _profileService.getProfilePictureUrl(widget.userId),
      builder: (context, snapshot) {
        return Stack(
          children: [
            CircleAvatar(
              radius: widget.radius,
              backgroundColor: Colors.grey.shade300,
              backgroundImage: snapshot.hasData && snapshot.data != null
                  ? NetworkImage(snapshot.data!)
                  : null,
              child: snapshot.hasData && snapshot.data != null
                  ? null
                  : Icon(
                      Icons.person,
                      size: widget.radius,
                      color: Colors.grey.shade600,
                    ),
            ),
            if (widget.editable)
              Positioned(
                bottom: 0,
                right: 0,
                child: _isLoading
                    ? Container(
                        width: widget.radius * 0.6,
                        height: widget.radius * 0.6,
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                              strokeWidth: 2,
                            ),
                          ),
                        ),
                      )
                    : GestureDetector(
                        onTap: () => _showEditOptions(context),
                        child: Container(
                          width: widget.radius * 0.6,
                          height: widget.radius * 0.6,
                          decoration: BoxDecoration(
                            color: Colors.blue,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
              ),
          ],
        );
      },
    );
  }

  void _showEditOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.image),
              title: const Text('Change Picture'),
              onTap: () {
                Navigator.pop(context);
                _pickAndUploadImage();
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Delete Picture', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _showDeleteConfirmation(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Profile Picture'),
        content: const Text('Are you sure you want to delete your profile picture?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteProfilePicture();
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
