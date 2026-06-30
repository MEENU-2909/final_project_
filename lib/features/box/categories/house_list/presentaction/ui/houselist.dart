import 'package:final_project_/features/box/favorites/presentaction/ui/favorite.dart';
import 'package:final_project_/features/box/Addproperty/property_type/presentation/ui/property_type.dart';
import 'package:final_project_/features/box/message/presentation/ui/message.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'dart:ui';
import 'package:firebase_database/firebase_database.dart';
import 'package:final_project_/features/box/home/presentation/ui/home_screen.dart';
import 'package:final_project_/features/box/fulldetails/presantaction/ui/fulldetails.dart';

class houseList extends StatefulWidget {
  final int initialCategoryIndex;
  const houseList({super.key, this.initialCategoryIndex = 0});

  @override
  State<houseList> createState() => _houseListState();
}

class _houseListState extends State<houseList> {
  late int _selectedCategoryIndex;
  int _currentIndex = 0;
  final List<String> _categories = ['All Houses', 'Sale', 'Rent'];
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
    const Color mutedSage = Color(0xFF7D8C83);
    const Color accentGreen = Color(0xFF2D6A4F);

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
              // --- Top Navigation Bar ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    FadeInLeft(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => HomeScreen()),
                          );
                        },
                        child: Icon(Icons.arrow_back_ios_new_rounded, color: deepNavy, size: 28),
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
                        child: Icon(Icons.search_rounded, color: deepNavy, size: 22),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // --- Hero Text Section ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    FadeInUp(
                      duration: const Duration(milliseconds: 1000),
                      child: Text(
                        "Houses for you",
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

              // --- Luxury Property Feed ---
              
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
                          "No House Properties Available",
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
                  List<Map<String, dynamic>> houseList = [];

                  data.forEach((key, value) {
                    String propertyStatus = value["listingType"]?.toString().toLowerCase() ?? 
                                            value["propertyStatus"]?.toString().toLowerCase() ?? "";
                    bool showProperty = false;

                    if (_selectedCategoryIndex == 0) {
                      showProperty = value["propertyType"] == "House";
                    } else if (_selectedCategoryIndex == 1) {
                      showProperty = value["propertyType"] == "House" && propertyStatus.contains("sale");
                    } else if (_selectedCategoryIndex == 2) {
                      showProperty = value["propertyType"] == "House" && propertyStatus.contains("rent");
                    }

                    if (showProperty) {
                      houseList.add({
                        "id": key,
                        "image": (value["images"] != null && value["images"].isNotEmpty)
                            ? value["images"][0]
                            : "https://images.unsplash.com/photo-1560518883-ce09059eeffa?q=80&w=1000",
                        "title": value["propertyTitle"] ?? "Luxury Home",
                        "price": value["price"] ?? "Price on Request",
                        "location": (value["location"] == null ||
                                value["location"].toString().trim().isEmpty ||
                                value["location"].toString() == "Unknown Location")
                            ? "Location Not Added"
                            : value["location"],
                        "beds": int.tryParse(value["bedroom"].toString()) ?? 0,
                        "baths": int.tryParse(value["bathroom"].toString()) ?? 0,
                        "sqft": value["builtarea"] ?? "0",
                        "propertyType": value["propertyType"] ?? "",
                        "listingType": value["listingType"] ?? "",
                        "ownerId": value["userId"] ?? value["ownerId"] ?? "",
                        "ownerName": value["ownerName"] ?? "",
                        "ownerImage": value["ownerImage"] ?? "",
                        "ownerPhone": value["ownerPhone"]?.toString() ?? "",
                        "images": value["images"] != null ? List<String>.from(value["images"]) : <String>[],
                        "description": value["description"] ?? "",
                      });
                    }
                  });

                  if (houseList.isEmpty) {
                    return SizedBox(
                      height: MediaQuery.of(context).size.height * 0.5,
                      child: const Center(
                        child: Text(
                          "No House Properties Available",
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
                    itemCount: houseList.length,
                    itemBuilder: (context, index) {
                      final property = houseList[index];
                      return Column(
                        children: [
                          _buildFeedCard(
                            context: context,
                            property: property,
                            showBookmark: true,
                          ),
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

  Widget _buildBadge(String text, Color bgColor, Color textColor, {bool isGlass = false}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(100),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: isGlass ? 10 : 0, sigmaY: isGlass ? 10 : 0),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(100),
          ),
          child: Text(
            text,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: textColor,
              letterSpacing: 1.0,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSpecItem(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF0A192F).withOpacity(0.6)),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF0A192F).withOpacity(0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 15,
      width: 1,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      color: Colors.black.withOpacity(0.1),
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

  Widget _buildButton(String text, Color bgColor, Color textColor, {bool isOutlined = false, bool hasIcon = false}) {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: isOutlined ? Border.all(color: const Color(0xFF0A192F).withOpacity(0.1)) : null,
        boxShadow: !isOutlined
            ? [
                BoxShadow(
                  color: bgColor.withOpacity(0.2),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                )
              ]
            : [],
      ),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              text,
              style: GoogleFonts.inter(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            if (hasIcon) ...[
              const SizedBox(width: 8),
              Icon(Icons.arrow_forward_rounded, size: 18, color: textColor),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildFeedCard({
    required BuildContext context,
    required Map<String, dynamic> property,
    bool showBookmark = false,
    bool showMapButton = false,
  }) {
    String imageUrl = property["image"];
    String title = property["title"];
    String price = property["price"];
    String location = property["location"];
    int beds = property["beds"];
    int baths = property["baths"];
    String sqft = property["sqft"].toString();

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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Stack(
              children: [
                Hero(
                  tag: 'property_image_$title',
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: Image.network(
                      imageUrl,
                      height: 320,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                if (showBookmark)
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
                if (showMapButton)
                  Positioned(
                    bottom: 20,
                    right: 20,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.map_outlined, color: deepNavy, size: 22),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: deepNavy,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            color: mutedSage,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              location,
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                color: mutedSage,
                                fontWeight: FontWeight.w400,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  price,
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF2D6A4F),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildSpecItem(Icons.bed_outlined, "$beds Beds"),
                _buildDivider(),
                _buildSpecItem(Icons.bathtub_outlined, "$baths Baths"),
                _buildDivider(),
                _buildSpecItem(Icons.square_foot_outlined, "$sqft Sq Ft"),
              ],
            ),
          ],
        ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    const Color darkNavy = Color(0xFF0A192F);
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
          unselectedItemColor: darkNavy,
          showSelectedLabels: false,
          showUnselectedLabels: false,
          elevation: 0,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
            if (index == 0) {
              Navigator.pushReplacement(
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
                MaterialPageRoute(builder: (context) => const PropertyTypes()),
              );
            } else if (index == 3) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MessagesScreen(
                    activeChatIndex: 0,
                    receiverId: "",
                    receiverName: "",
                    receiverImage: "",
                  ),
                ),
              );
            } else if (index == 4) {
              // Profile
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
