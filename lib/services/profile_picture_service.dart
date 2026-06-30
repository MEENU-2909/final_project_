import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:final_project_/services/cloudinary_service.dart';

class ProfilePictureService {
  final DatabaseReference _database = FirebaseDatabase.instance.ref();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<String> uploadProfilePictureToStorage(File imageFile) async {
    final String? imageUrl = await CloudinaryService.uploadImage(imageFile);
    if (imageUrl == null || imageUrl.isEmpty) {
      throw Exception('Failed to upload profile picture to storage');
    }
    return imageUrl;
  }

  Future<String> updateProfilePicture(File imageFile) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('User is not authenticated');
    }

    final String imageUrl = await uploadProfilePictureToStorage(imageFile);
    await _database.child('users').child(user.uid).update({
      'image': imageUrl,
    });
    return imageUrl;
  }

  Future<void> deleteProfilePicture(String userId) async {
    try {
      await _database.child('users').child(userId).update({
        'image': null,
      });
    } catch (e) {
      throw Exception('Failed to delete profile picture: $e');
    }
  }

  Future<String?> getProfilePictureUrl(String userId) async {
    try {
      final DatabaseEvent event =
          await _database.child('users').child(userId).child('image').once();
      return event.snapshot.value as String?;
    } catch (e) {
      throw Exception('Failed to read profile picture URL: $e');
    }
  }

  Future<String?> getCurrentUserProfilePictureUrl() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return getProfilePictureUrl(user.uid);
  }

  Stream<String?> streamProfilePictureUrl(String userId) {
    return _database.child('users').child(userId).child('image').onValue.map(
          (event) => event.snapshot.value as String?,
        );
  }

  Future<Map<String, dynamic>?> getCurrentUserProfile() async {
    final user = _auth.currentUser;
    if (user == null) {
      return null;
    }

    final DatabaseEvent event =
        await _database.child('users').child(user.uid).once();

    if (event.snapshot.value is Map) {
      return Map<String, dynamic>.from(event.snapshot.value as Map);
    }
    return null;
  }
}
