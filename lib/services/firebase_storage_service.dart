import 'dart:io';
import 'package:firebase_database/firebase_database.dart';
import 'package:final_project_/services/cloudinary_service.dart';

class FirebaseStorageService {
  final DatabaseReference _database = FirebaseDatabase.instance.ref();

  Future<String> uploadProfileImage({
    required File imageFile,
    required String userId,
  }) async {
    final String? imageUrl = await CloudinaryService.uploadImage(imageFile);
    if (imageUrl == null) {
      throw Exception('Failed to upload profile image');
    }
    return imageUrl;
  }

  Future<void> deleteProfileImage({
    required String userId,
    required String imageUrl,
  }) async {
    // Cloudinary deletion is not implemented here.
    // If your backend supports deletion, implement it in this method.
    return;
  }

  Future<String?> getProfileImageUrl(String userId) async {
    try {
      final DatabaseEvent event =
          await _database.child('users').child(userId).child('image').once();
      return event.snapshot.value as String?;
    } catch (_) {
      return null;
    }
  }

  Future<List<String>> uploadPropertyImages({
    required List<File> imageFiles,
    required String propertyId,
  }) async {
    return await CloudinaryService.uploadMultipleImages(imageFiles);
  }

  Future<List<String>> getPropertyImagesUrls(String propertyId) async {
    // This method is intentionally left as a placeholder.
    // If property image paths are stored in the database, implement retrieval here.
    return [];
  }

  Future<void> deletePropertyImage({
    required String imageUrl,
  }) async {
    // Property image deletion is not implemented by default.
    return;
  }
}
