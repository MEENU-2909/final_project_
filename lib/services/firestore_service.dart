import 'package:firebase_database/firebase_database.dart';
import 'package:final_project_/models/user_model.dart';
import 'package:final_project_/models/property_model.dart';

class FirestoreService {
  final DatabaseReference _database = FirebaseDatabase.instance.ref();

  Future<void> updateUserProfileImage({
    required String userId,
    required String imageUrl,
  }) async {
    try {
      await _database.child('users').child(userId).update({
        'image': imageUrl,
      });
    } catch (e) {
      throw Exception('Failed to update user profile image: $e');
    }
  }

  Future<void> createUser(UserModel user) async {
    try {
      await _database.child('users').child(user.uid).set(user.toJson());
    } catch (e) {
      throw Exception('Failed to create user: $e');
    }
  }

  Future<void> createProperty(PropertyModel property) async {
    try {
      await _database.child('properties').child(property.propertyId).set(property.toJson());
    } catch (e) {
      throw Exception('Failed to create property: $e');
    }
  }

  Stream<List<PropertyModel>> getPropertiesStream({required String userId}) {
    return _database
        .child('properties')
        .orderByChild('userId')
        .equalTo(userId)
        .onValue
        .map((event) {
      final value = event.snapshot.value;
      if (value is Map) {
        return value.entries.map((entry) {
          final item = _normalizeMap(entry.value);
          return PropertyModel.fromJson(item);
        }).toList();
      }
      return <PropertyModel>[];
    });
  }

  Stream<UserModel?> getUserStream(String userId) {
    return _database.child('users').child(userId).onValue.map((event) {
      final value = event.snapshot.value;
      if (value is Map) {
        return UserModel.fromJson(_normalizeMap(value));
      }
      return null;
    });
  }

  Future<List<PropertyModel>> searchProperties(String query) async {
    try {
      final snapshot = await _database.child('properties').get();
      if (snapshot.exists && snapshot.value is Map) {
        final data = snapshot.value as Map;
        return data.values
            .map((item) => PropertyModel.fromJson(_normalizeMap(item)))
            .where((property) {
              final normalizedQuery = query.toLowerCase();
              return property.title.toLowerCase().contains(normalizedQuery) ||
                  property.description.toLowerCase().contains(normalizedQuery) ||
                  property.city.toLowerCase().contains(normalizedQuery) ||
                  property.state.toLowerCase().contains(normalizedQuery);
            })
            .toList();
      }
      return <PropertyModel>[];
    } catch (e) {
      throw Exception('Failed to search properties: $e');
    }
  }

  Future<List<PropertyModel>> getAllProperties({
    String? propertyType,
    String? city,
    double? minPrice,
    double? maxPrice,
  }) async {
    try {
      final snapshot = await _database.child('properties').get();
      if (snapshot.exists && snapshot.value is Map) {
        final data = snapshot.value as Map;
        return data.values
            .map((item) => PropertyModel.fromJson(_normalizeMap(item)))
            .where((property) {
              if (propertyType != null && property.propertyType != propertyType) {
                return false;
              }
              if (city != null && property.city != city) {
                return false;
              }
              if (minPrice != null && property.price < minPrice) {
                return false;
              }
              if (maxPrice != null && property.price > maxPrice) {
                return false;
              }
              return true;
            })
            .toList();
      }
      return <PropertyModel>[];
    } catch (e) {
      throw Exception('Failed to load properties: $e');
    }
  }

  Future<void> addToFavorites({
    required String userId,
    required String propertyId,
  }) async {
    try {
      await _database
          .child('favorites')
          .child(userId)
          .child('properties')
          .child(propertyId)
          .set({'favoriteId': propertyId});
      final favoritesSnapshot = await _database
          .child('favorites')
          .child(userId)
          .child('properties')
          .get();
      if (favoritesSnapshot.exists && favoritesSnapshot.value is Map) {
        await _database
            .child('favorites')
            .child(userId)
            .child('totalFavorites')
            .set((favoritesSnapshot.value as Map).length);
      }
    } catch (e) {
      throw Exception('Failed to add to favorites: $e');
    }
  }

  Future<void> removeFromFavorites({
    required String userId,
    required String propertyId,
  }) async {
    try {
      await _database
          .child('favorites')
          .child(userId)
          .child('properties')
          .child(propertyId)
          .remove();
      final favoritesSnapshot = await _database
          .child('favorites')
          .child(userId)
          .child('properties')
          .get();
      await _database
          .child('favorites')
          .child(userId)
          .child('totalFavorites')
          .set(favoritesSnapshot.exists && favoritesSnapshot.value is Map
              ? (favoritesSnapshot.value as Map).length
              : 0);
    } catch (e) {
      throw Exception('Failed to remove from favorites: $e');
    }
  }

  Future<List<PropertyModel>> getUserFavorites(String userId) async {
    try {
      final snapshot = await _database
          .child('favorites')
          .child(userId)
          .child('properties')
          .get();
      if (snapshot.exists && snapshot.value is Map) {
        final favorites = snapshot.value as Map;
        final propertyIds = favorites.keys.map((key) => key.toString()).toList();
        final futures = propertyIds.map((id) async {
          final propertySnapshot =
              await _database.child('properties').child(id).get();
          if (propertySnapshot.exists && propertySnapshot.value is Map) {
            return PropertyModel.fromJson(_normalizeMap(propertySnapshot.value));
          }
          return null;
        });
        return (await Future.wait(futures)).whereType<PropertyModel>().toList();
      }
      return <PropertyModel>[];
    } catch (e) {
      throw Exception('Failed to load user favorites: $e');
    }
  }

  Future<void> updatePropertyImages({
    required String propertyId,
    required List<String> imageUrls,
    required String featuredImageUrl,
  }) async {
    try {
      await _database.child('properties').child(propertyId).update({
        'images': imageUrls,
        'featuredImage': featuredImageUrl,
      });
    } catch (e) {
      throw Exception('Failed to update property images: $e');
    }
  }

  Map<String, dynamic> _normalizeMap(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value.map((key, value) => MapEntry(key.toString(), value)));
    }
    return <String, dynamic>{};
  }
}
