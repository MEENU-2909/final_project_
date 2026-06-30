import 'dart:ui';
import 'package:final_project_/features/box/home/presentation/ui/notification_bell.dart';
import 'package:final_project_/features/box/Addproperty/property_type/presentation/ui/property_type.dart';
import 'package:final_project_/features/box/categories/apartment_list/presentation/ui/apartmentlist.dart';
import 'package:final_project_/features/box/categories/commercial_list/presentaction/provider/ui/commerciallist.dart';
import 'package:final_project_/features/box/categories/house_list/presentaction/ui/houselist.dart';
import 'package:final_project_/features/box/categories/plots_list/presentation/provider/ui/plots.dart';
import 'package:final_project_/features/box/favorites/presentaction/ui/favorite.dart';
import 'package:final_project_/features/box/fulldetails/presantaction/ui/fulldetails.dart';
import 'package:final_project_/features/box/message/presentation/ui/message.dart';
import 'package:final_project_/features/box/profile_page/presentaction/ui/profile.dart';
import 'package:final_project_/features/box/home/presentation/ui/search_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';
import 'package:geocoding/geocoding.dart' hide Location;

const Color darkNavy = Color(0xFF07152B);
const Color softWhite = Color(0xFFF5F5F5);

class HomeScreen extends StatefulWidget {
  HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  GoogleMapController? mapController;
  final Location location = Location();
  LatLng? currentLocation;
  String locationName = "Fetching location...";

  final DatabaseReference propertyRef = FirebaseDatabase.instance.ref(
    "properties",
  );
  int _currentIndex = 0;
  int _activeCategoryIndex = 0;

  @override
  void initState() {
    super.initState();
    _initLocation();
  }

  @override
  void dispose() {
    mapController?.dispose();
    super.dispose();
  }

  Future<void> _initLocation() async {
    try {
      bool serviceEnabled;
      PermissionStatus permissionGranted;

      // Check GPS service
      serviceEnabled = await location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await location.requestService();
        if (!serviceEnabled) {
          setState(() {
            locationName = "Location unavailable";
          });
          return;
        }
      }

      // Check permission
      permissionGranted = await location.hasPermission();
      if (permissionGranted == PermissionStatus.denied) {
        permissionGranted = await location.requestPermission();
        if (permissionGranted != PermissionStatus.granted) {
          setState(() {
            locationName = "Location unavailable";
          });
          return;
        }
      }

      // Get location
      final LocationData locationData = await location.getLocation();
      final double? lat = locationData.latitude;
      final double? lng = locationData.longitude;

      if (lat != null && lng != null) {
        currentLocation = LatLng(lat, lng);

        // Reverse geocoding
        final List<Placemark> placemarks = await placemarkFromCoordinates(
          lat,
          lng,
        );
        if (placemarks.isNotEmpty) {
          final Placemark place = placemarks.first;
          setState(() {
            locationName =
                "${place.locality ?? ''}, ${place.administrativeArea ?? ''}";
            if (locationName.trim() == ",") {
              locationName = "Location unavailable";
            }
          });
        } else {
          setState(() {
            locationName = "Location unavailable";
          });
        }
      } else {
        setState(() {
          locationName = "Location unavailable";
        });
      }
    } catch (e) {
      debugPrint("Error fetching location: $e");
      setState(() {
        locationName = "Location unavailable";
      });
    }
  }

  final List<RealEstateCategory> propertyCategories = const [
    RealEstateCategory(
      label: 'House',
      icon: Icons.home_rounded,
      baseColor: Colors.deepOrange,
    ),
    RealEstateCategory(
      label: 'Apartment',
      icon: Icons.apartment_rounded,
      baseColor: Colors.blue,
    ),
    RealEstateCategory(
      label: 'Commercial',
      icon: Icons.storefront_rounded,
      baseColor: Colors.green,
    ),
    RealEstateCategory(
      label: 'Plot',
      icon: Icons.terrain_rounded,
      baseColor: Colors.amber,
    ),
  ];

  void openCategoryScreen(String category, BuildContext context) {
    if (category == "House" || category == "Houses") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const houseList()),
      );
    } else if (category == "Apartment" || category == "Apartments") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ApartmentList()),
      );
    } else if (category == "Plot" || category == "Plots") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const PlotList()),
      );
    } else if (category == "Commercial") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const CommercialList()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          color: Colors.transparent,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Location Header
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20.0,
                    vertical: 14.0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: const BoxDecoration(
                          color: Colors.transparent,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.location_on,
                              color: Colors.black,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            if (locationName == "Fetching location...") ...[
                              const SizedBox(
                                width: 12,
                                height: 12,
                                child: CircularProgressIndicator(
                                  strokeWidth: 1.5,
                                  color: Colors.black,
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            Text(
                              locationName,
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const NotificationBell(),
                    ],
                  ),
                ),

                // Search Bar Section
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20.0,
                    vertical: 10.0,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.02),
                                blurRadius: 15,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: TextField(
                            readOnly: true,
                            onTap: () {
                              Navigator.push(
                                context,
                                PageRouteBuilder(
                                  transitionDuration: const Duration(
                                    milliseconds: 400,
                                  ),
                                  pageBuilder:
                                      (
                                        context,
                                        animation,
                                        secondaryAnimation,
                                      ) => const SearchScreen(),
                                  transitionsBuilder: (
                                    context,
                                    animation,
                                    secondaryAnimation,
                                    child,
                                  ) {
                                    return FadeTransition(
                                      opacity: animation,
                                      child: child,
                                    );
                                  },
                                ),
                              );
                            },
                            decoration: InputDecoration(
                              hintText: 'Search for your dream',
                              hintStyle: GoogleFonts.inter(
                                color: Colors.grey[500],
                                fontSize: 14,
                              ),
                              prefixIcon: Icon(
                                Icons.search,
                                color: Colors.grey[600],
                              ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 16,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: darkNavy,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: darkNavy.withOpacity(0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.tune,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),

                // Categories Section
                Container(
                  color: Colors.transparent,
                  padding: const EdgeInsets.symmetric(vertical: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Categories',
                              style: GoogleFonts.playfairDisplay(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: darkNavy,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                // Navigation or action for See All
                              },
                              child: Text(
                                'SEE ALL',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: darkNavy,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        child: Row(
                          children: List.generate(propertyCategories.length, (
                            categoryIndex,
                          ) {
                            final category = propertyCategories[categoryIndex];
                            return Padding(
                              padding: EdgeInsets.only(
                                right:
                                    categoryIndex ==
                                            propertyCategories.length - 1
                                        ? 0
                                        : 16.0,
                              ),
                              child: CategoryCard(
                                category: category,
                                isSelected:
                                    _activeCategoryIndex == categoryIndex,
                                onTap: () {
                                  setState(() {
                                    _activeCategoryIndex = categoryIndex;
                                  });
                                  openCategoryScreen(category.label, context);
                                },
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),

                // Featured Properties Section
                Padding(
                  padding: const EdgeInsets.only(
                    top: 16.0,
                    left: 20.0,
                    right: 20.0,
                    bottom: 16.0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Featured Properties',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: darkNavy,
                        ),
                      ),
                    ],
                  ),
                ),

                // Property Cards Stream
                StreamBuilder(
                  stream: propertyRef.onValue,
                  builder: (context, AsyncSnapshot<DatabaseEvent> snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(30.0),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }

                    if (!snapshot.hasData ||
                        snapshot.data!.snapshot.value == null) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Text("No Properties Found"),
                        ),
                      );
                    }

                    Map<dynamic, dynamic> properties =
                        snapshot.data!.snapshot.value as Map<dynamic, dynamic>;
                    List propertyList = properties.values.toList();
                    propertyList.sort(
                      (a, b) => b['createdAt'].compareTo(a['createdAt']),
                    );

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20.0,
                        vertical: 8.0,
                      ),
                      itemCount: propertyList.length,
                      itemBuilder: (context, index) {
                        final property = propertyList[index];

                        return PropertyCard(
                          index: index,
                          propertyId: property['propertyId'] ?? "",
                          imageUrl:
                              (property['images'] != null &&
                                      property['images'].isNotEmpty)
                                  ? property['images'][0]
                                  : 'https://images.unsplash.com/photo-1600596542815-ffad4c1539a9?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80',
                          title: property['propertyTitle'] ?? "No Title",
                          price: "₹${property['price'] ?? '0'}",
                          location:
                              (property['location'] == null ||
                                      property['location']
                                          .toString()
                                          .trim()
                                          .isEmpty ||
                                      property['location'].toString() ==
                                          "Unknown Location")
                                  ? "Location Not Added"
                                  : property['location'],
                          bedrooms: "${property['bedroom'] ?? '0'} Beds",
                          bathrooms: "${property['bathroom'] ?? '0'} Baths",
                          area: "${property['builtarea'] ?? '0'} sqft",
                          propertyType: property['propertyType'] ?? "",
                          listingType: property['listingType'] ?? "",
                          ownerId: property['userId'] ?? "",
                          ownerName: property['ownerName'] ?? "",
                          ownerImage: property['ownerImage'] ?? "",
                          ownerPhone: property['ownerPhone']?.toString() ?? "",
                          imageUrls:
                              property['images'] != null
                                  ? List<String>.from(property['images'])
                                  : [],
                          description: property['description'] ?? "",
                          locationDetails:
                              (property['location'] == null ||
                                      property['location']
                                          .toString()
                                          .trim()
                                          .isEmpty ||
                                      property['location'].toString() ==
                                          "Unknown Location")
                                  ? "Location Not Added"
                                  : property['location'],
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: 100), // padding for floating bottom bar
              ],
            ),
          ),
        ),
      ),
      extendBody: true,
      bottomNavigationBar: Container(
        margin: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            currentIndex: _currentIndex,
            selectedItemColor: Colors.white,
            unselectedItemColor: darkNavy,
            showSelectedLabels: false,
            showUnselectedLabels: false,
            elevation: 0,
            onTap: (index) {
              setState(() {
                _currentIndex = index;
              });
              if (index == 0) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => HomeScreen()),
                );
              } else if (index == 1) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const favorites_page(),
                  ),
                );
              } else if (index == 2) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => PropertyTypes()),
                );
              } else if (index == 3) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) => MessagesScreen(
                          activeChatIndex: 0,
                          receiverId: "",
                          receiverName: "",
                          receiverImage: "",
                        ),
                  ),
                );
              } else if (index == 4) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => Profile_page()),
                );
              }
            },
            items: [
              _buildBottomNavItem(Icons.home_outlined, 0),
              _buildBottomNavItem(Icons.favorite_border, 1),
              _buildBottomNavItem(Icons.add_box_outlined, 2),
              _buildBottomNavItem(Icons.chat_bubble_outline, 3),
              _buildBottomNavItem(Icons.person_outline, 4),
            ],
          ),
        ),
      ),
    );
  }

  BottomNavigationBarItem _buildBottomNavItem(IconData icon, int index) {
    bool isSelected = _currentIndex == index;
    return BottomNavigationBarItem(
      icon: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? darkNavy : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(
          icon,
          color: isSelected ? Colors.white : darkNavy.withOpacity(0.5),
          size: 24,
        ),
      ),
      label: '',
    );
  }
}

class PropertyCard extends StatefulWidget {
  final int index;
  final String imageUrl;
  final String title;
  final String price;
  final String location;
  final String bedrooms;
  final String bathrooms;
  final String area;
  final String propertyId;
  final String propertyType;
  final String listingType;
  final String ownerId;
  final String ownerName;
  final String ownerImage;
  final String? ownerPhone;
  final List<String> imageUrls;
  final String description;
  final String locationDetails;

  const PropertyCard({
    super.key,
    required this.index,
    required this.imageUrl,
    required this.title,
    required this.price,
    required this.location,
    required this.bedrooms,
    required this.bathrooms,
    required this.area,
    required this.propertyId,
    required this.propertyType,
    required this.listingType,
    required this.ownerId,
    required this.ownerName,
    required this.ownerImage,
    this.ownerPhone,
    this.imageUrls = const [],
    this.description = "",
    this.locationDetails = "",
  });

  @override
  State<PropertyCard> createState() => _PropertyCardState();
}

class _PropertyCardState extends State<PropertyCard> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (context) => Fulldetails(
                  propertyType: widget.propertyType,
                  listingType: widget.listingType,
                  propertyTitle: widget.title,
                  price: widget.price,
                  bedroom: widget.bedrooms,
                  bathroom: widget.bathrooms,
                  builtarea: widget.area,
                  ownerId: widget.ownerId,
                  ownerName: widget.ownerName,
                  ownerImage: widget.ownerImage,
                  ownerPhone: widget.ownerPhone,
                  networkImages: widget.imageUrls,
                  description: widget.description,
                  locationName: widget.locationDetails,
                ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Stack
            Stack(
              clipBehavior: Clip.none,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                  child: Image.network(
                    widget.imageUrl,
                    height: 220,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                // Top Left Badge
                if (widget.listingType.isNotEmpty)
                  Positioned(
                    top: 16,
                    left: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF07152B),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        "FOR ${widget.listingType.toUpperCase()}",
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ),
                // Top Right Favorite
                Positioned(
                  top: 16,
                  right: 16,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: FavoriteButton(
                          propertyId: widget.propertyId,
                          imageUrl: widget.imageUrl,
                          title: widget.title,
                          price: widget.price,
                          location: widget.location,
                          bedrooms: widget.bedrooms,
                          bathrooms: widget.bathrooms,
                          area: widget.area,
                          propertyType: widget.propertyType,
                          listingType: widget.listingType,
                        ),
                      ),
                    ),
                  ),
                ),
                // Floating Price Tag
                Positioned(
                  bottom: -20,
                  left: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(20),
                        bottomRight: Radius.circular(20),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(5, 5),
                        ),
                      ],
                    ),
                    child: Text(
                      widget.price,
                      style: GoogleFonts.playfairDisplay(
                        color: Colors.black,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32), // space for floating price
            // Details
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 8.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF07152B),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        color: Colors.grey[500],
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          widget.location,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w400,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Features Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildFeatureItem(
                        Icons.king_bed_outlined,
                        widget.bedrooms,
                      ),
                      _buildFeatureItem(
                        Icons.bathtub_outlined,
                        widget.bathrooms,
                      ),
                      _buildFeatureItem(
                        Icons.square_foot_outlined,
                        widget.area,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.grey[500], size: 20),
        const SizedBox(width: 8),
        Text(
          text,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF07152B),
          ),
        ),
      ],
    );
  }
}

class FavoriteButton extends StatefulWidget {
  final String propertyId;
  final String imageUrl;
  final String title;
  final String price;
  final String location;
  final String bedrooms;
  final String bathrooms;
  final String area;
  final String propertyType;
  final String listingType;

  const FavoriteButton({
    super.key,
    required this.propertyId,
    required this.imageUrl,
    required this.title,
    required this.price,
    required this.location,
    required this.bedrooms,
    required this.bathrooms,
    required this.area,
    required this.propertyType,
    required this.listingType,
  });

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  bool _isFavorite = false;
  DatabaseReference? _favoriteRef;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final Color _charcoal = const Color(0xFF1E1E1E);

  @override
  void initState() {
    super.initState();
    String userId = _auth.currentUser?.uid ?? "";
    if (userId.isNotEmpty) {
      _favoriteRef = FirebaseDatabase.instance
          .ref("favorites")
          .child(userId)
          .child("properties");
      _checkIfFavorite();
    }
  }

  Future<void> _checkIfFavorite() async {
    if (widget.propertyId.isEmpty || _favoriteRef == null) return;
    try {
      final snapshot = await _favoriteRef!.child(widget.propertyId).get();
      if (mounted) {
        setState(() {
          _isFavorite = snapshot.exists;
        });
      }
    } catch (e) {
      debugPrint("Check favorite error: $e");
    }
  }

  Future<void> _toggleFavorite() async {
    String userId = _auth.currentUser?.uid ?? "";
    if (userId.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Please login to save favorites"),
            backgroundColor: _charcoal,
          ),
        );
      }
      return;
    }
    if (_isFavorite) {
      await _removeFavorite();
    } else {
      await _saveFavorite();
    }
  }

  Future<void> _saveFavorite() async {
    try {
      setState(() {
        _isFavorite = true;
      });

      String userId = _auth.currentUser?.uid ?? "";
      if (userId.isEmpty) return;

      await FavoritesService.saveFavorite(
        propertyId: widget.propertyId,
        title: widget.title,
        price: widget.price,
        location: widget.location,
        image: widget.imageUrl,
        beds: int.tryParse(widget.bedrooms.split(" ")[0]) ?? 0,
        baths: int.tryParse(widget.bathrooms.split(" ")[0]) ?? 0,
        sqft: int.tryParse(widget.area.split(" ")[0]) ?? 0,
        propertyType: widget.propertyType,
        listingType: widget.listingType,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("${widget.title} saved to favorites"),
            backgroundColor: _charcoal,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isFavorite = false;
        });
      }
      debugPrint("Favorite Save Error: $e");
    }
  }

  Future<void> _removeFavorite() async {
    setState(() {
      _isFavorite = false;
    });

    try {
      await FavoritesService.removeFavorite(widget.propertyId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${widget.title} removed from favorites'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: _charcoal,
            duration: const Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isFavorite = true;
        });
      }
      debugPrint("Favorite Remove Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggleFavorite,
      child: Icon(
        _isFavorite ? Icons.favorite : Icons.favorite_border,
        color: _isFavorite ? Colors.redAccent : Colors.white,
        size: 20,
      ),
    );
  }
}

// ================= REUSABLE REAL ESTATE CATEGORY COMPONENTS =================

class RealEstateCategory {
  final String label;
  final IconData icon;
  final Color baseColor;

  const RealEstateCategory({
    required this.label,
    required this.icon,
    required this.baseColor,
  });
}

class CategoryCard extends StatefulWidget {
  final RealEstateCategory category;
  final bool isSelected;
  final VoidCallback onTap;

  const CategoryCard({
    super.key,
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<CategoryCard> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() {
          _scale = 0.95;
        });
      },
      onTapUp: (_) {
        setState(() {
          _scale = 1.0;
        });
        widget.onTap();
      },
      onTapCancel: () {
        setState(() {
          _scale = 1.0;
        });
      },
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        child: Container(
          width: 90,
          height: 90,
          decoration: BoxDecoration(
            color: widget.isSelected ? const Color(0xFF07152B) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              if (!widget.isSelected)
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                widget.category.icon,
                color:
                    widget.isSelected ? Colors.white : const Color(0xFF07152B),
                size: 32,
              ),
              const SizedBox(height: 8),
              Text(
                widget.category.label,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight:
                      widget.isSelected ? FontWeight.w600 : FontWeight.w500,
                  color:
                      widget.isSelected
                          ? Colors.white
                          : const Color(0xFF07152B),
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
