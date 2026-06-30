

import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class WebImageUploader {
  static final ImagePicker _picker = ImagePicker();
  static final DatabaseReference _database = FirebaseDatabase.instance.ref();
  static final CloudinaryPublic _cloudinary = CloudinaryPublic(
    'dwhblm6wj',
    'flutter_upload',
    cache: false,
  );

  static Future<Widget> getProfileImageWidget(String userId, {double size = 120}) async {
    final DatabaseEvent event =
        await _database.child('users').child(userId).child('image').once();
    final String? imageUrl = event.snapshot.value as String?;

    return CircleAvatar(
      radius: size / 2,
      backgroundColor: Colors.grey.shade300,
      backgroundImage: imageUrl != null && imageUrl.isNotEmpty
          ? NetworkImage(imageUrl)
          : null,
      child: imageUrl == null || imageUrl.isEmpty
          ? Icon(Icons.person, size: size * 0.5, color: Colors.grey.shade600)
          : null,
    );
  }

  static Future<List<Widget>> getPropertyImagesWidgets(String propertyId, {double size = 80}) async {
    final DatabaseEvent event =
        await _database.child('properties').child(propertyId).child('images').once();
    final value = event.snapshot.value;
    final List<String> urls = [];

    if (value is List) {
      urls.addAll(value.whereType<String>());
    } else if (value is Map) {
      urls.addAll(value.values.whereType<String>());
    }

    return urls
        .map(
          (url) => Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              image: DecorationImage(
                image: NetworkImage(url),
                fit: BoxFit.cover,
              ),
            ),
          ),
        )
        .toList();
  }

  static Future<void> uploadProfileImage({
    required String userId,
    required BuildContext context,
  }) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (pickedFile == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No image selected')),
        );
        return;
      }

      final CloudinaryResponse response = await _cloudinary.uploadFile(
        CloudinaryFile.fromFile(pickedFile.path, resourceType: CloudinaryResourceType.Image),
      );

      final String imageUrl = response.secureUrl;
      await _database.child('users').child(userId).update({'image': imageUrl});

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile image uploaded successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error uploading profile image: $e')),
      );
    }
  }

  static Future<void> deleteProfileImage({
    required String userId,
    required BuildContext context,
  }) async {
    try {
      await _database.child('users').child(userId).update({'image': null});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile image deleted successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting profile image: $e')),
      );
    }
  }

  static Future<void> uploadPropertyImages({
    required String propertyId,
    required BuildContext context,
  }) async {
    try {
      final List<XFile>? pickedFiles = await _picker.pickMultiImage(imageQuality: 80);

      if (pickedFiles == null || pickedFiles.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No images selected')),
        );
        return;
      }

      final List<String> uploadedUrls = [];
      for (final pickedFile in pickedFiles) {
        final CloudinaryResponse response = await _cloudinary.uploadFile(
          CloudinaryFile.fromFile(pickedFile.path, resourceType: CloudinaryResourceType.Image),
        );
        uploadedUrls.add(response.secureUrl);
      }

      await _database.child('properties').child(propertyId).update({
        'images': uploadedUrls,
        'featuredImage': uploadedUrls.isNotEmpty ? uploadedUrls.first : '',
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Property images uploaded successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error uploading property images: $e')),
      );
    }
  }
}
