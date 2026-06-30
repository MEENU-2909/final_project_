import 'dart:io';
import 'package:cloudinary_public/cloudinary_public.dart';

class CloudinaryService {
  // Initialize Cloudinary with the provided details
  static final cloudinary = CloudinaryPublic(
    'dwhblm6wj',
    'flutter_upload',
    cache: false,
  );

  /// Uploads a single image to Cloudinary and returns its secure URL.
  static Future<String?> uploadImage(File imageFile) async {
    try {
      CloudinaryResponse response = await cloudinary.uploadFile(
        CloudinaryFile.fromFile(imageFile.path, resourceType: CloudinaryResourceType.Image),
      );
      return response.secureUrl;
    } catch (e) {
      print('Error uploading single image to Cloudinary: $e');
      return null;
    }
  }

  /// Uploads multiple images to Cloudinary and returns a list of secure URLs.
  static Future<List<String>> uploadMultipleImages(List<File> imageFiles) async {
    List<String> imageUrls = [];
    try {
      for (var file in imageFiles) {
        String? url = await uploadImage(file);
        if (url != null) {
          imageUrls.add(url);
        }
      }
    } catch (e) {
      print('Error uploading multiple images to Cloudinary: $e');
    }
    return imageUrls;
  }
}
