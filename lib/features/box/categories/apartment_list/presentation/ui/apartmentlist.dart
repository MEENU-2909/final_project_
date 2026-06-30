import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'dart:ui';
import 'package:firebase_database/firebase_database.dart';
import 'package:final_project_/features/box/home/presentation/ui/home_screen.dart';
import 'package:final_project_/features/box/fulldetails/presantaction/ui/fulldetails.dart';
import 'package:final_project_/features/box/favorites/presentaction/ui/favorite.dart';
import 'package:final_project_/features/box/Addproperty/property_type/presentation/ui/property_type.dart';
import 'package:final_project_/features/box/message/presentation/ui/message.dart';
class ApartmentList extends StatefulWidget {
  final int initialCategoryIndex;
  const ApartmentList({super.key, this.initialCategoryIndex = 0});

  @override
  State<ApartmentList> createState() => _ApartmentListState();
}

class _ApartmentListState extends State<ApartmentList> {
  late int _selectedCategoryIndex;
  int _currentIndex = 0;
  final List<String> _categories = ['All Apartments', 'Sale' , 'Rent'];
  final DatabaseReference propertyRef = FirebaseDatabase.instance.ref("properties");

  @override
  void initState() {
    super.initState();
    _selectedCategoryIndex = widget.initialCategoryIndex;
  }

  @override
  Widget build(BuildContext context) {
    const Color backgroundOffWhite = Color(0xFFF8F9FA);
    const Color deepNavy = Color(0xFF0A192F);
    const Color accentGold = Color(0xFFC5A059);
    const Color mutedSage = Color(0xFF7D8C83);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Colors.transparent,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Premium Apartment Header ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    FadeInLeft(
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Icon(Icons.arrow_back_ios_new_rounded, color: deepNavy, size: 24),
                      ),
                    ),
                    FadeInDown(
                      child: Text(
                        "Avenue Elite",
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: deepNavy,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    FadeInRight(
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Icon(Icons.tune_rounded, color: deepNavy, size: 22),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    
                    const SizedBox(height: 12),
                    FadeInUp(
                      duration: const Duration(milliseconds: 1000),
                      child: Text(
                        "Apartments ",
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 42,
                          fontWeight: FontWeight.w800,
                          color: deepNavy,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // --- Category Filter Pills ---
              SizedBox(
                height: 45,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.only(left: 24),
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    bool isSelected = _selectedCategoryIndex == index;
                    return FadeInRight(
                      delay: Duration(milliseconds: 100 * index),
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedCategoryIndex = index),
                        child: Container(
                          margin: const EdgeInsets.only(right: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected ? deepNavy : Colors.white,
                            borderRadius: BorderRadius.circular(100),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: deepNavy.withOpacity(0.2),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    )
                                  ]
                                : [],
                          ),
                          child: Center(
                            child: Text(
                              _categories[index],
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                                color: isSelected ? Colors.white : deepNavy.withOpacity(0.5),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 40),

              // --- Firebase Realtime Apartment Feed ---
              
              const SizedBox(height: 24),

              StreamBuilder<DatabaseEvent>(
                stream: propertyRef.onValue,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.all(40.0),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(child: Text("Error: ${snapshot.error}"));
                  }

                  if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
                    return SizedBox(
                      height: MediaQuery.of(context).size.height * 0.5,
                      child: const Center(
                        child: Text(
                          "No Apartment Properties Available",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Colors.black45,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                    );
                  }

                  final data = snapshot.data!.snapshot.value as Map<dynamic, dynamic>;
                  List<Map<String, dynamic>> apartmentList = [];

                  data.forEach((key, value) {
                    String propertyStatus = value["listingType"]?.toString().toLowerCase() ?? 
                                            value["propertyStatus"]?.toString().toLowerCase() ?? "";
                    bool showProperty = false;

                    if (_selectedCategoryIndex == 0) {
                      showProperty = value["propertyType"] == "Apartment";
                    } else if (_selectedCategoryIndex == 1) {
                      showProperty = value["propertyType"] == "Apartment" && propertyStatus.contains("sale");
                    } else if (_selectedCategoryIndex == 2) {
                      showProperty = value["propertyType"] == "Apartment" && propertyStatus.contains("rent");
                    }

                    if (showProperty) {
                      apartmentList.add({
                        "id": key,
                        "image": (value["images"] != null && value["images"].isNotEmpty)
                            ? value["images"][0]
                            : "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?q=80&w=1000",
                        "title": value["propertyTitle"] ?? "Luxury Apartment",
                        "price": value["price"] ?? "Price on Request",
                        "location": (value["location"] == null ||
                                value["location"].toString().trim().isEmpty ||
                                value["location"].toString() == "Unknown Location")
                            ? "Location Not Added"
                            : value["location"],
                        "beds": int.tryParse(value["bedroom"].toString()) ?? 0,
                        "baths": int.tryParse(value["bathroom"].toString()) ?? 0,
                        "sqft": value["builtarea"] ?? "0",
                        "floor": value["floor"] ?? "0",
                        "furnished": value["furnishingValue"] ?? "Unfurnished",
                        "description": value["description"] ?? "No description available.",
                        "propertyType": value["propertyType"] ?? "",
                        "listingType": value["listingType"] ?? "",
                        "ownerId": value["userId"] ?? value["ownerId"] ?? "",
                        "ownerName": value["ownerName"] ?? "",
                        "ownerImage": value["ownerImage"] ?? "",
                        "ownerPhone": value["ownerPhone"]?.toString() ?? "",
                        "images": value["images"] != null ? List<String>.from(value["images"]) : <String>[],
                      });
                    }
                  });

                  if (apartmentList.isEmpty) {
                    return SizedBox(
                      height: MediaQuery.of(context).size.height * 0.5,
                      child: const Center(
                        child: Text(
                          "No Apartment Properties Available",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Colors.black45,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: apartmentList.length,
                    itemBuilder: (context, index) {
                      final property = apartmentList[index];
                      return Column(
                        children: [
                          _buildApartmentCard(property),
                          const SizedBox(height: 40),
                        ],
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 120),
            ],
          ),
        ),
      ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildApartmentCard(Map<String, dynamic> property) {
    const Color deepNavy = Color(0xFF0A192F);
    const Color mutedSage = Color(0xFF7D8C83);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: FadeInUp(
        child: GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => Fulldetails(
                  propertyType: property["propertyType"],
                  listingType: property["listingType"],
                  propertyTitle: property["title"],
                  price: property["price"],
                  bedroom: property["beds"].toString(),
                  bathroom: property["baths"].toString(),
                  builtarea: property["sqft"],
                  ownerId: property["ownerId"],
                  ownerName: property["ownerName"],
                  ownerImage: property["ownerImage"],
                  ownerPhone: property["ownerPhone"],
                  networkImages: property["images"],
                  description: property["description"],
                  locationName: property["location"],
                ),
              ),
            );
          },
          child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Hero(
                    tag: 'property_image_${property['id']}',
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(32),
                      child: Image.network(
                        property['image'],
                        height: 300,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 20,
                    right: 20,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.bookmark_border_rounded, color: deepNavy, size: 22),
                    ),
                  ),
                  Positioned(
                    bottom: 20,
                    left: 20,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        "Floor ${property['floor']}",
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: deepNavy,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            property['title'],
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: deepNavy,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          property['price'],
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: deepNavy,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.location_on_outlined, size: 16, color: mutedSage),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            property['location'],
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: mutedSage,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildFeature(Icons.bed_outlined, "${property['beds']} Beds"),
                        _buildFeature(Icons.bathtub_outlined, "${property['baths']} Baths"),
                        _buildFeature(Icons.square_foot_outlined, "${property['sqft']} SqFt"),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F4F8),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        property['furnished'],
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: deepNavy.withOpacity(0.7),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      property['description'],
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: deepNavy.withOpacity(0.6),
                        height: 1.5,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }

  Widget _buildFeature(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF0A192F).withOpacity(0.6)),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF0A192F).withOpacity(0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool isActive, int index) {
    const Color deepNavy = Color(0xFF0A192F);
    const Color mintGreen = Color(0xFFE8F5E9);

    return GestureDetector(
      onTap: () {
        if (index == 0) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => HomeScreen()),
          );
        } else if (index == 3) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const favorites_page()),
          );
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isActive ? mintGreen : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              icon,
              color: deepNavy.withOpacity(isActive ? 1.0 : 0.4),
              size: 24,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color: deepNavy.withOpacity(isActive ? 1.0 : 0.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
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
          unselectedItemColor: const Color(0xFF0A192F),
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
                MaterialPageRoute(builder: (context) => const favorites_page()),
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
              // Already on profile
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
    );
  }

  BottomNavigationBarItem _buildBottomNavItem(IconData icon, int index) {
    const Color darkNavy = Color(0xFF0A192F);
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