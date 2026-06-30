import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:final_project_/services/firebase_storage_service.dart';
import 'package:final_project_/services/firestore_service.dart';

class ProfileImageHandler {
  final FirebaseStorageService _storageService = FirebaseStorageService();
  final FirestoreService _firestoreService = FirestoreService();
  final ImagePicker _imagePicker = ImagePicker();

  /// Pick image from gallery
  Future<File?> pickImageFromGallery() async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (pickedFile != null) {
        return File(pickedFile.path);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to pick image: $e');
    }
  }

  /// Pick image from camera
  Future<File?> pickImageFromCamera() async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );

      if (pickedFile != null) {
        return File(pickedFile.path);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to capture image: $e');
    }
  }

  /// Upload profile image and save to Firestore
  Future<String> uploadProfileImage({
    required File imageFile,
    required String userId,
  }) async {
    try {
      // Upload to Firebase Storage and get URL
      String imageUrl = await _storageService.uploadProfileImage(
        imageFile: imageFile,
        userId: userId,
      );

      // Save URL to Firestore
      await _firestoreService.updateUserProfileImage(
        userId: userId,
        imageUrl: imageUrl,
      );

      return imageUrl;
    } catch (e) {
      throw Exception('Failed to upload profile image: $e');
    }
  }

  /// Delete old profile image and upload new one
  Future<String> replaceProfileImage({
    required File newImageFile,
    required String userId,
    required String? oldImageUrl,
  }) async {
    try {
      // Delete old image if exists
      if (oldImageUrl != null && oldImageUrl.isNotEmpty) {
        try {
          await _storageService.deleteProfileImage(
            userId: userId,
            imageUrl: oldImageUrl,
          );
        } catch (e) {
          // Continue even if deletion fails
          print('Warning: Failed to delete old image: $e');
        }
      }

      // Upload new image
      return await uploadProfileImage(
        imageFile: newImageFile,
        userId: userId,
      );
    } catch (e) {
      throw Exception('Failed to replace profile image: $e');
    }
  }

  /// Get current profile image URL
  Future<String?> getProfileImageUrl(String userId) async {
    try {
      return await _storageService.getProfileImageUrl(userId);
    } catch (e) {
      throw Exception('Failed to get profile image URL: $e');
    }
  }
}
