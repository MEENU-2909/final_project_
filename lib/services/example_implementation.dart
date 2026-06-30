// This file shows practical examples of how to use the Firebase services
// Copy and adapt these examples to your screens

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:final_project_/services/profile_image_handler.dart';
import 'package:final_project_/services/property_image_handler.dart';
import 'package:final_project_/services/firestore_service.dart';
import 'package:final_project_/models/user_model.dart';
import 'package:final_project_/models/property_model.dart';

// ==================== EXAMPLE 1: Upload Profile Image ====================

class ProfileImageUploadExample {
  final ProfileImageHandler _imageHandler = ProfileImageHandler();
  final FirestoreService _firestoreService = FirestoreService();

  Future<void> uploadProfileImageExample(BuildContext context) async {
    try {
      // Get current user
      User? currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      // Pick image from gallery
      File? imageFile = await _imageHandler.pickImageFromGallery();

      if (imageFile == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No image selected')),
        );
        return;
      }

      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 20),
              Text('Uploading profile image...'),
            ],
          ),
        ),
      );

      // Upload image
      String imageUrl = await _imageHandler.uploadProfileImage(
        imageFile: imageFile,
        userId: currentUser.uid,
      );

      Navigator.pop(context); // Close loading dialog

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Profile image uploaded successfully')),
      );

      print('Profile image URL: $imageUrl');
    } catch (e) {
      Navigator.pop(context); // Close loading dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }
}

// ==================== EXAMPLE 2: Create User Profile ====================

class CreateUserProfileExample {
  final FirestoreService _firestoreService = FirestoreService();

  Future<void> createUserProfileExample(BuildContext context) async {
    try {
      User? currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      // Create user model
      UserModel user = UserModel(
        uid: currentUser.uid,
        email: currentUser.email ?? '',
        fullName: 'John Doe',
        phoneNumber: '+1234567890',
        bio: 'Real estate professional',
        isVerified: false,
      );

      // Save to Firestore
      await _firestoreService.createUser(user);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('User profile created successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }
}

// ==================== EXAMPLE 3: Upload Property Images ====================

class PropertyImageUploadExample {
  final PropertyImageHandler _imageHandler = PropertyImageHandler();

  Future<void> uploadPropertyImagesExample(
    BuildContext context,
    String propertyId,
  ) async {
    try {
      // Pick multiple images
      List<File> imageFiles = await _imageHandler.pickMultipleImages();

      if (imageFiles.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No images selected')),
        );
        return;
      }

      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 20),
              Text('Uploading ${imageFiles.length} images...'),
            ],
          ),
        ),
      );

      // Upload images
      await _imageHandler.uploadPropertyImages(
        imageFiles: imageFiles,
        propertyId: propertyId,
        featuredImageIndex: 0, // First image as featured
      );

      Navigator.pop(context); // Close loading dialog

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Property images uploaded successfully')),
      );
    } catch (e) {
      Navigator.pop(context); // Close loading dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }
}

// ==================== EXAMPLE 4: Create Property Listing ====================

class CreatePropertyListingExample {
  final FirestoreService _firestoreService = FirestoreService();

  Future<void> createPropertyListingExample(
    BuildContext context,
    String propertyId,
    List<String> imageUrls,
  ) async {
    try {
      User? currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      // Create property model
      PropertyModel property = PropertyModel(
        propertyId: propertyId,
        userId: currentUser.uid,
        propertyType: 'House',
        title: 'Beautiful 3 BHK Villa',
        description: 'Spacious villa with modern amenities',
        price: 5000000,
        status: 'Active',
        bedrooms: 3,
        bathrooms: 2,
        floors: 2,
        garage: 1,
        totalArea: 2500,
        builtUpArea: 1800,
        facing: 'North',
        furnishing: 'Semi-furnished',
        country: 'India',
        state: 'Maharashtra',
        city: 'Mumbai',
        fullAddress: '123 Main Street, Mumbai',
        landmark: 'Near Central Park',
        pincode: '400001',
        amenities: ['Swimming Pool', 'Gym', 'Garden', 'Security'],
        images: imageUrls,
        featuredImage: imageUrls.isNotEmpty ? imageUrls.first : '',
      );

      // Save to Firestore
      await _firestoreService.createProperty(property);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Property listing created successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }
}

// ==================== EXAMPLE 5: Display User Properties ====================

class UserPropertiesListExample extends StatelessWidget {
  final FirestoreService _firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    User? currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      return Scaffold(
        appBar: AppBar(title: Text('My Properties')),
        body: Center(child: Text('Please login first')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text('My Properties')),
      body: StreamBuilder<List<PropertyModel>>(
        stream: _firestoreService.getPropertiesStream(userId: currentUser.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          List<PropertyModel> properties = snapshot.data ?? [];

          if (properties.isEmpty) {
            return Center(child: Text('No properties found'));
          }

          return ListView.builder(
            itemCount: properties.length,
            itemBuilder: (context, index) {
              PropertyModel property = properties[index];
              return Card(
                margin: EdgeInsets.all(8),
                child: ListTile(
                  leading: property.featuredImage.isNotEmpty
                      ? Image.network(
                          property.featuredImage,
                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,
                        )
                      : Icon(Icons.image),
                  title: Text(property.title),
                  subtitle: Text('₹${property.price}'),
                  trailing: Icon(Icons.arrow_forward),
                  onTap: () {
                    // Navigate to property details
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ==================== EXAMPLE 6: Display User Profile ====================

class UserProfileDisplayExample extends StatelessWidget {
  final FirestoreService _firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    User? currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      return Scaffold(
        appBar: AppBar(title: Text('Profile')),
        body: Center(child: Text('Please login first')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text('Profile')),
      body: StreamBuilder<UserModel?>(
        stream: _firestoreService.getUserStream(currentUser.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          UserModel? user = snapshot.data;

          if (user == null) {
            return Center(child: Text('User not found'));
          }

          return SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                // Profile Image
                if (user.profileImage != null && user.profileImage!.isNotEmpty)
                  CircleAvatar(
                    radius: 60,
                    backgroundImage: NetworkImage(user.profileImage!),
                  )
                else
                  CircleAvatar(
                    radius: 60,
                    child: Icon(Icons.person, size: 60),
                  ),
                SizedBox(height: 20),

                // User Info
                Text(
                  user.fullName ?? 'No name',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(user.email),
                SizedBox(height: 8),
                if (user.phoneNumber != null)
                  Text('Phone: ${user.phoneNumber}'),
                SizedBox(height: 20),

                // Bio
                if (user.bio != null && user.bio!.isNotEmpty)
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(user.bio!),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ==================== EXAMPLE 7: Search Properties ====================

class SearchPropertiesExample {
  final FirestoreService _firestoreService = FirestoreService();

  Future<void> searchPropertiesExample(String query) async {
    try {
      List<PropertyModel> results =
          await _firestoreService.searchProperties(query);
      print('Found ${results.length} properties');
      for (PropertyModel property in results) {
        print('- ${property.title}: ₹${property.price}');
      }
    } catch (e) {
      print('Error: $e');
    }
  }
}

// ==================== EXAMPLE 8: Filter Properties ====================

class FilterPropertiesExample {
  final FirestoreService _firestoreService = FirestoreService();

  Future<void> filterPropertiesExample() async {
    try {
      // Get all houses in Mumbai between 1M and 5M
      List<PropertyModel> properties =
          await _firestoreService.getAllProperties(
        propertyType: 'House',
        city: 'Mumbai',
        minPrice: 1000000,
        maxPrice: 5000000,
      );

      print('Found ${properties.length} properties');
    } catch (e) {
      print('Error: $e');
    }
  }
}

// ==================== EXAMPLE 9: Manage Favorites ====================

class ManageFavoritesExample {
  final FirestoreService _firestoreService = FirestoreService();

  Future<void> addToFavoritesExample(
    String userId,
    String propertyId,
  ) async {
    try {
      await _firestoreService.addToFavorites(
        userId: userId,
        propertyId: propertyId,
      );
      print('Added to favorites');
    } catch (e) {
      print('Error: $e');
    }
  }

  Future<void> removeFromFavoritesExample(
    String userId,
    String propertyId,
  ) async {
    try {
      await _firestoreService.removeFromFavorites(
        userId: userId,
        propertyId: propertyId,
      );
      print('Removed from favorites');
    } catch (e) {
      print('Error: $e');
    }
  }

  Future<void> getUserFavoritesExample(String userId) async {
    try {
      List<PropertyModel> favorites =
          await _firestoreService.getUserFavorites(userId);
      print('Found ${favorites.length} favorite properties');
    } catch (e) {
      print('Error: $e');
    }
  }
}
