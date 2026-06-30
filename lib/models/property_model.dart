

class PropertyModel {
  final String propertyId;
  final String userId;
  final String propertyType; // House, Apartment, Plot, Commercial
  final String title;
  final String description;
  final double price;
  final String status; // Active, Inactive, Sold
  final int bedrooms;
  final int bathrooms;
  final int floors;
  final int garage;
  final double totalArea;
  final double builtUpArea;
  final String facing;
  final String furnishing;
  final String country;
  final String state;
  final String city;
  final String fullAddress;
  final String landmark;
  final String pincode;
  final List<String> amenities;
  final List<String> images;
  final String featuredImage;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  PropertyModel({
    required this.propertyId,
    required this.userId,
    required this.propertyType,
    required this.title,
    required this.description,
    required this.price,
    required this.status,
    required this.bedrooms,
    required this.bathrooms,
    required this.floors,
    required this.garage,
    required this.totalArea,
    required this.builtUpArea,
    required this.facing,
    required this.furnishing,
    required this.country,
    required this.state,
    required this.city,
    required this.fullAddress,
    required this.landmark,
    required this.pincode,
    required this.amenities,
    required this.images,
    required this.featuredImage,
    this.createdAt,
    this.updatedAt,
  });

  /// Convert PropertyModel to JSON for Firestore
  Map<String, dynamic> toJson() {
    return {
      'propertyId': propertyId,
      'userId': userId,
      'propertyType': propertyType,
      'title': title,
      'description': description,
      'price': price,
      'status': status,
      'bedrooms': bedrooms,
      'bathrooms': bathrooms,
      'floors': floors,
      'garage': garage,
      'totalArea': totalArea,
      'builtUpArea': builtUpArea,
      'facing': facing,
      'furnishing': furnishing,
      'country': country,
      'state': state,
      'city': city,
      'fullAddress': fullAddress,
      'landmark': landmark,
      'pincode': pincode,
      'amenities': amenities,
      'images': images,
      'featuredImage': featuredImage,
      'createdAt': createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
    };
  }

  /// Create PropertyModel from Firestore document
  factory PropertyModel.fromJson(Map<String, dynamic> json) {
    return PropertyModel(
      propertyId: json['propertyId'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      propertyType: json['propertyType'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? 'Active',
      bedrooms: json['bedrooms'] as int? ?? 0,
      bathrooms: json['bathrooms'] as int? ?? 0,
      floors: json['floors'] as int? ?? 0,
      garage: json['garage'] as int? ?? 0,
      totalArea: (json['totalArea'] as num?)?.toDouble() ?? 0.0,
      builtUpArea: (json['builtUpArea'] as num?)?.toDouble() ?? 0.0,
      facing: json['facing'] as String? ?? '',
      furnishing: json['furnishing'] as String? ?? '',
      country: json['country'] as String? ?? '',
      state: json['state'] as String? ?? '',
      city: json['city'] as String? ?? '',
      fullAddress: json['fullAddress'] as String? ?? '',
      landmark: json['landmark'] as String? ?? '',
      pincode: json['pincode'] as String? ?? '',
      amenities: List<String>.from(json['amenities'] as List<dynamic>? ?? []),
      images: List<String>.from(json['images'] as List<dynamic>? ?? []),
      featuredImage: json['featuredImage'] as String? ?? '',
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt'].toString()) : null,
    );
  }

  /// Create a copy of PropertyModel with updated fields
  PropertyModel copyWith({
    String? propertyId,
    String? userId,
    String? propertyType,
    String? title,
    String? description,
    double? price,
    String? status,
    int? bedrooms,
    int? bathrooms,
    int? floors,
    int? garage,
    double? totalArea,
    double? builtUpArea,
    String? facing,
    String? furnishing,
    String? country,
    String? state,
    String? city,
    String? fullAddress,
    String? landmark,
    String? pincode,
    List<String>? amenities,
    List<String>? images,
    String? featuredImage,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PropertyModel(
      propertyId: propertyId ?? this.propertyId,
      userId: userId ?? this.userId,
      propertyType: propertyType ?? this.propertyType,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      status: status ?? this.status,
      bedrooms: bedrooms ?? this.bedrooms,
      bathrooms: bathrooms ?? this.bathrooms,
      floors: floors ?? this.floors,
      garage: garage ?? this.garage,
      totalArea: totalArea ?? this.totalArea,
      builtUpArea: builtUpArea ?? this.builtUpArea,
      facing: facing ?? this.facing,
      furnishing: furnishing ?? this.furnishing,
      country: country ?? this.country,
      state: state ?? this.state,
      city: city ?? this.city,
      fullAddress: fullAddress ?? this.fullAddress,
      landmark: landmark ?? this.landmark,
      pincode: pincode ?? this.pincode,
      amenities: amenities ?? this.amenities,
      images: images ?? this.images,
      featuredImage: featuredImage ?? this.featuredImage,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
