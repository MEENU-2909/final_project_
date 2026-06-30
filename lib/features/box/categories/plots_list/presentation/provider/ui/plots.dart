import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'dart:ui';
import 'package:firebase_database/firebase_database.dart';
import 'package:final_project_/features/box/fulldetails/presantaction/ui/fulldetails.dart';
import 'package:final_project_/features/box/home/presentation/ui/home_screen.dart';
import 'package:final_project_/features/box/favorites/presentaction/ui/favorite.dart';
import 'package:final_project_/features/box/Addproperty/property_type/presentation/ui/property_type.dart';
import 'package:final_project_/features/box/message/presentation/ui/message.dart';

class PlotList extends StatefulWidget {
  final int initialFilterIndex;
  const PlotList({super.key, this.initialFilterIndex = 0});

  @override
  State<PlotList> createState() => _PlotListState();
}

class _PlotListState extends State<PlotList> {
  final DatabaseReference propertyRef = FirebaseDatabase.instance.ref("properties");
  late int _selectedFilterIndex;
  int _currentIndex = 0;
  final List<String> _filters = ['All Plots', 'Sale' , 'Rent'];

  @override
  void initState() {
    super.initState();
    _selectedFilterIndex = widget.initialFilterIndex;
  }

  @override
  Widget build(BuildContext context) {
    const Color backgroundOffWhite = Color(0xFFFDFCFB);
    const Color deepNavy = Color(0xFF0A1D37);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Colors.transparent,
        ),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
        slivers: [
          _buildAppBar(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 32),
                  _buildHeroHeading(),
                  const SizedBox(height: 16),
                 
                  const SizedBox(height: 32),
                  _buildFilterPills(),
                  const SizedBox(height: 48),
                 
                 
                  
                  // Firebase Realtime Plot Feed
                  StreamBuilder<DatabaseEvent>(
                    stream: propertyRef.onValue,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: Center(child: CircularProgressIndicator(color: deepNavy)),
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
                              "No Plot Properties Available",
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
                      List<Map<String, dynamic>> plotList = [];

                      data.forEach((key, value) {
                        String propertyStatus = value["listingType"]?.toString().toLowerCase() ?? 
                                                value["propertyStatus"]?.toString().toLowerCase() ?? "";
                        bool showProperty = false;

                        if (_selectedFilterIndex == 0) {
                          showProperty = value["propertyType"] == "Plot";
                        } else if (_selectedFilterIndex == 1) {
                          showProperty = value["propertyType"] == "Plot" && propertyStatus.contains("sale");
                        } else if (_selectedFilterIndex == 2) {
                          showProperty = value["propertyType"] == "Plot" && propertyStatus.contains("rent");
                        }

                        if (showProperty) {
                          plotList.add({
                            "id": key,
                            "image": (value["images"] != null && value["images"].isNotEmpty)
                                ? value["images"][0]
                                : "https://images.unsplash.com/photo-1500382017468-9049fed747ef?q=80&w=1000",
                            "title": value["propertyTitle"] ?? "Prime Plot",
                            "price": value["price"] ?? "Price on Request",
                            "location": (value["location"] == null ||
                                    value["location"].toString().trim().isEmpty ||
                                    value["location"].toString() == "Unknown Location")
                                ? "Location Not Added"
                                : value["location"],
                            "landArea": value["landarea"] ?? "0",
                            "facing": value["facingValue"] ?? "Unknown",
                            "description": value["description"] ?? "Exceptional land opportunity for visionary development.",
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

                      if (plotList.isEmpty) {
                        return SizedBox(
                          width: double.infinity,
                          height: MediaQuery.of(context).size.height * 0.5,
                          child: const Center(
                            child: Text(
                              "No Plot Properties Available",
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
                        itemCount: plotList.length,
                        itemBuilder: (context, index) {
                          final property = plotList[index];
                          return  PropertyCard(
                            property: property,
                          );
                        },
                      );
                    },
                  ),

                  const SizedBox(height: 48),
                  
                  const SizedBox(height: 48),
                  
                  const SizedBox(height: 120),
                ],
              ),
            ),
          ),
        ],
      ),
      ),
      extendBody: true,
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      pinned: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF0A1D37), size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      centerTitle: true,
      title: Text(
        'AVENUE ELITE',
        style: GoogleFonts.outfit(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
          color: const Color(0xFF0A1D37),
        ),
      ),
      actions: const [
        Padding(
          padding: EdgeInsets.only(right: 16.0),
          child: CircleAvatar(
            radius: 18,
            backgroundColor: Color(0xFF0A1D37),
            child: Icon(Icons.person_outline, size: 20, color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildHeroHeading() {
    return FadeInLeft(
      duration: const Duration(milliseconds: 800),
      child: Text(
        "Plots",
        style: GoogleFonts.playfairDisplay(
          fontSize: 48,
          fontWeight: FontWeight.w900,
          height: 1.1,
          color: const Color(0xFF0A1D37),
        ),
      ),
    );
  }

  

  Widget _buildFilterPills() {
    return SizedBox(
      height: 45,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _filters.length,
        itemBuilder: (context, index) {
          bool isSelected = _selectedFilterIndex == index;
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () => setState(() => _selectedFilterIndex = index),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF0A1D37) : Colors.white,
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(color: const Color(0xFF0A1D37).withOpacity(0.1)),
                ),
                child: Text(
                  _filters[index],
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? Colors.white : const Color(0xFF0A1D37).withOpacity(0.5),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.playfairDisplay(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: const Color(0xFF0A1D37),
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
                MaterialPageRoute(builder: (context) => const favorites_page()),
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

class PropertyCard extends StatelessWidget {
  final Map<String, dynamic> property;

   PropertyCard({
    super.key,
    required this.property,
  });

  @override
  Widget build(BuildContext context) {
    const Color deepNavy = Color(0xFF0A1D37);
    String id = property['id'];
    String title = property['title'];
    String location = property['location'];
    String price = property['price'];
    String landArea = property['landArea'];
    String facing = property['facing'];
    String image = property['image'];
    String description = property['description'];

    return FadeInUp(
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
                bedroom: "0",
                bathroom: "0",
                builtarea: property["landArea"],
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
          margin: const EdgeInsets.only(bottom: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Hero(
                  tag: 'property_image_$id',
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(32),
                    child: Image.network(
                      image,
                      height: 350,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  top: 24,
                  right: 24,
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
                  bottom: 24,
                  left: 24,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      "$landArea Area",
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
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: deepNavy,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.location_on_outlined, size: 16, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              location,
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                color: Colors.grey[600],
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
                Text(
                  price,
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: deepNavy,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildInfoTag(Icons.explore_outlined, "Facing $facing"),
                const SizedBox(width: 12),
                _buildInfoTag(Icons.landscape_outlined, "Plot Terrain"),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              description,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.grey[700],
                height: 1.6,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        ),
      ),
    );
  }

  Widget _buildInfoTag(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF0A1D37).withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: const Color(0xFF0A1D37).withOpacity(0.7)),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF0A1D37).withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }
}





