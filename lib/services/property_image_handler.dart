import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:final_project_/services/firebase_storage_service.dart';
import 'package:final_project_/services/firestore_service.dart';

class PropertyImageHandler {
  final FirebaseStorageService _storageService = FirebaseStorageService();
  final FirestoreService _firestoreService = FirestoreService();
  final ImagePicker _imagePicker = ImagePicker();

  /// Pick multiple images from gallery
  Future<List<File>> pickMultipleImages() async {
    try {
      final List<XFile> pickedFiles = await _imagePicker.pickMultiImage(
        imageQuality: 80,
      );

      return pickedFiles.map((file) => File(file.path)).toList();
    } catch (e) {
      throw Exception('Failed to pick images: $e');
    }
  }

  /// Pick single image from gallery
  Future<File?> pickSingleImage() async {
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

  /// Upload property images and save to Firestore
  Future<void> uploadPropertyImages({
    required List<File> imageFiles,
    required String propertyId,
    required int featuredImageIndex,
  }) async {
    try {
      // Upload all images to Firebase Storage
      List<String> imageUrls = await _storageService.uploadPropertyImages(
        imageFiles: imageFiles,
        propertyId: propertyId,
      );

      // Get featured image URL
      String featuredImageUrl = imageUrls[featuredImageIndex];

      // Save URLs to Firestore
      await _firestoreService.updatePropertyImages(
        propertyId: propertyId,
        imageUrls: imageUrls,
        featuredImageUrl: featuredImageUrl,
      );
    } catch (e) {
      throw Exception('Failed to upload property images: $e');
    }
  }

  /// Add more images to existing property
  Future<void> addMoreImages({
    required List<File> newImageFiles,
    required String propertyId,
  }) async {
    try {
      // Get existing images
      List<String> existingImages =
          await _storageService.getPropertyImagesUrls(propertyId);

      // Upload new images
      List<String> newImageUrls = await _storageService.uploadPropertyImages(
        imageFiles: newImageFiles,
        propertyId: propertyId,
      );

      // Combine all images
      List<String> allImages = [...existingImages, ...newImageUrls];

      // Update Firestore with all images
      await _firestoreService.updatePropertyImages(
        propertyId: propertyId,
        imageUrls: allImages,
        featuredImageUrl: allImages.first,
      );
    } catch (e) {
      throw Exception('Failed to add more images: $e');
    }
  }

  /// Delete specific image from property
  Future<void> deletePropertyImage({
    required String imageUrl,
    required String propertyId,
  }) async {
    try {
      // Delete from Firebase Storage
      await _storageService.deletePropertyImage(imageUrl: imageUrl);

      // Get remaining images
      List<String> remainingImages =
          await _storageService.getPropertyImagesUrls(propertyId);

      // Remove the deleted image from list
      remainingImages.removeWhere((url) => url == imageUrl);

      // Update Firestore
      if (remainingImages.isNotEmpty) {
        await _firestoreService.updatePropertyImages(
          propertyId: propertyId,
          imageUrls: remainingImages,
          featuredImageUrl: remainingImages.first,
        );
      }
    } catch (e) {
      throw Exception('Failed to delete property image: $e');
    }
  }

  /// Replace all property images
  Future<void> replaceAllImages({
    required List<File> newImageFiles,
    required String propertyId,
    required List<String> oldImageUrls,
    required int featuredImageIndex,
  }) async {
    try {
      // Delete all old images
      for (String url in oldImageUrls) {
        try {
          await _storageService.deletePropertyImage(imageUrl: url);
        } catch (e) {
          print('Warning: Failed to delete old image: $e');
        }
      }

      // Upload new images
      await uploadPropertyImages(
        imageFiles: newImageFiles,
        propertyId: propertyId,
        featuredImageIndex: featuredImageIndex,
      );
    } catch (e) {
      throw Exception('Failed to replace property images: $e');
    }
  }

  /// Get property images URLs
  Future<List<String>> getPropertyImages(String propertyId) async {
    try {
      return await _storageService.getPropertyImagesUrls(propertyId);
    } catch (e) {
      throw Exception('Failed to get property images: $e');
    }
  }

  /// Set featured image for property
  Future<void> setFeaturedImage({
    required String propertyId,
    required String imageUrl,
  }) async {
    try {
      List<String> images =
          await _storageService.getPropertyImagesUrls(propertyId);

      await _firestoreService.updatePropertyImages(
        propertyId: propertyId,
        imageUrls: images,
        featuredImageUrl: imageUrl,
      );
    } catch (e) {
      throw Exception('Failed to set featured image: $e');
    }
  }
}
