import 'dart:ui';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:final_project_/features/box/home/presentation/ui/home_screen.dart';
import 'package:final_project_/features/box/message/presentation/ui/message.dart';
import 'package:final_project_/features/box/Addproperty/property_type/presentation/ui/property_type.dart';
import 'package:final_project_/features/box/profile_page/presentaction/ui/profile.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:final_project_/features/login_registation/presentation/ui/login.dart';

class favorites_page extends StatefulWidget {
  const favorites_page({super.key});

  @override
  State<favorites_page> createState() => _favorites_pageState();
}

class _favorites_pageState extends State<favorites_page> {
  int _selectedFilterIndex = 0;
  final int _currentIndex = 1;
  DatabaseReference? _favoriteRef;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final Color _ivoryBg = const Color(0xFFFBF9F6);
  final Color _charcoal = const Color(0xFF1E1E1E);
  final Color _subtext = const Color(0xFF8B8B8B);

  final List<Map<String, dynamic>> _filters = [
    {'label': 'All Saved', 'type': 'all'},
    {'label': 'Houses', 'type': 'house'},
    {'label': 'Apartments', 'type': 'apartment'},
    {'label': 'Plots', 'type': 'plot'},
    {'label': 'Commercial', 'type': 'commercial'},
  ];

  @override
  void initState() {
    super.initState();
    String userId = _auth.currentUser?.uid ?? "";
    if (userId.isNotEmpty) {
      _favoriteRef = FirebaseDatabase.instance.ref("favorites").child(userId).child("properties");
    }
  }

  @override
  Widget build(BuildContext context) {
    String userId = _auth.currentUser?.uid ?? "";
    if (userId.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFF8F8F8),
                Color(0xFFF1F1F1),
                Color(0xFFE7E7E7),
                Color(0xFFDADADA),
                Color(0xFFC8C8C8),
                Color(0xFFB8B8B8),
              ],
              stops: [0.0, 0.2, 0.4, 0.6, 0.8, 1.0],
            ),
          ),
          child: SafeArea(
            child: _buildNotLoggedInState(),
          ),
        ),
        bottomNavigationBar: _buildBottomNavBar(),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: Container(
        decoration: const BoxDecoration(
          color: Colors.transparent,
        ),
        child: SafeArea(
          bottom: false,
        child: StreamBuilder<DatabaseEvent>(
          stream: _favoriteRef!.onValue,
          builder: (context, snapshot) {
            List<Map<String, dynamic>> favoriteList = [];

            if (snapshot.hasData && snapshot.data?.snapshot.value != null) {
              final data = snapshot.data!.snapshot.value;
              if (data is Map) {
                data.forEach((key, value) {
                  if (value != null && value is Map) {
                    favoriteList.add({
                      "favoriteId": key.toString(),
                      "image": value["image"] ?? "https://images.unsplash.com/photo-1600596542815-ffad4c1539a9?q=80&w=800",
                      "title": value["title"] ?? "Untitled Estate",
                      "price": value["price"] ?? "Request Pricing",
                      "location": value["location"] ?? "Undisclosed Location",
                      "beds": value["beds"] ?? 0,
                      "baths": value["baths"] ?? 0,
                      "sqft": value["sqft"] ?? 0,
                      "propertyType": value["propertyType"] ?? "house",
                      "listingType": value["listingType"] ?? "Sale",
                      "createdAt": value["createdAt"] ?? DateTime.now().toIso8601String(),
                    });
                  }
                });
                favoriteList.sort((a, b) {
                  String aTime = a["createdAt"]?.toString() ?? "";
                  String bTime = b["createdAt"]?.toString() ?? "";
                  return bTime.compareTo(aTime);
                });
              }
            }

            return Column(
              children: [
                _buildHeader(),
                _buildFilterSection(),
                Expanded(
                  child: Builder(
                    builder: (context) {
                      if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
                        return _buildLoadingState();
                      }
                      if (snapshot.hasError) {
                        return _buildErrorState(snapshot.error.toString());
                      }

                      List<Map<String, dynamic>> filteredList = favoriteList;
                      if (_selectedFilterIndex != 0) {
                        String type = _filters[_selectedFilterIndex]['type'].toString().toLowerCase();
                        filteredList = favoriteList.where((property) {
                          return property['propertyType'].toString().trim().toLowerCase() == type;
                        }).toList();
                      }

                      if (filteredList.isEmpty && _selectedFilterIndex == 0) {
                        return _buildEmptyState();
                      }

                      return ListView(
                        padding: const EdgeInsets.only(bottom: 120),
                        children: [
                          if (filteredList.isNotEmpty) _buildListHeader(filteredList.length),
                          if (filteredList.isEmpty) _buildEmptyState(),
                          ...filteredList.map((prop) => FadeInUp(child: _buildPropertyCard(prop))).toList(),
                        ],
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
        ),
        ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildHeader() {
    return FadeInDown(
      duration: const Duration(milliseconds: 600),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 30, 24, 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Saved Properties",
              style: GoogleFonts.playfairDisplay(
                fontSize: 34,
                fontWeight: FontWeight.w800,
                color: _charcoal,
                letterSpacing: -0.5,
              ),
            ),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: _charcoal.withOpacity(0.1)),
                color: Colors.white,
              ),
              child: Icon(Icons.search, color: _charcoal, size: 22),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterSection() {
    return FadeIn(
      delay: const Duration(milliseconds: 300),
      child: Container(
        height: 44,
        margin: const EdgeInsets.only(bottom: 20, top: 10),
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: _filters.length,
          itemBuilder: (context, index) {
            bool isSelected = _selectedFilterIndex == index;
            return GestureDetector(
              onTap: () => setState(() => _selectedFilterIndex = index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(horizontal: 22),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected ? _charcoal : Colors.transparent,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: isSelected ? _charcoal : _charcoal.withOpacity(0.1)),
                  boxShadow: isSelected
                      ? [BoxShadow(color: _charcoal.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))]
                      : [],
                ),
                child: Text(
                  _filters[index]['label'],
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? Colors.white : _charcoal.withOpacity(0.6),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildListHeader(int count) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      child: Text(
        "$count Saved Residences",
        style: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: _subtext,
        ),
      ),
    );
  }

  Widget _buildPropertyCard(Map<String, dynamic> property) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => LuxuryPropertyPreview(property: property)));
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: _charcoal.withOpacity(0.06),
              blurRadius: 24,
              offset: const Offset(0, 12),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Hero(
                  tag: 'img_${property["favoriteId"]}',
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                    child: Image.network(
                      property['image'],
                      height: 240,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  top: 16,
                  right: 16,
                  child: GestureDetector(
                    onTap: () => _removeFavorite(property),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white.withOpacity(0.3)),
                          ),
                          child: const Icon(Icons.favorite, color: Colors.white, size: 20),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 16,
                  left: 16,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.4),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: Colors.white.withOpacity(0.2)),
                        ),
                        child: Text(
                          property['price'],
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

              ],
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    property['title'],
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: _charcoal,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    property['location'],
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: _subtext,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildPropertyFeature(Icons.bed_outlined, "${property['beds']} Beds"),
                      _buildPropertyFeature(Icons.bathtub_outlined, "${property['baths']} Baths"),
                      _buildPropertyFeature(Icons.square_foot_outlined, "${property['sqft']} Sqft"),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPropertyFeature(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 18, color: _charcoal),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: _charcoal,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return FadeInUp(
      child: Container(
        padding: const EdgeInsets.all(40),
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 40),
            Icon(Icons.villa_outlined, size: 80, color: _charcoal.withOpacity(0.1)),
            const SizedBox(height: 24),
            Text(
              "No saved residences yet.",
              style: GoogleFonts.playfairDisplay(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: _charcoal,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "Curate your personal luxury property collection.",
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 15,
                color: _subtext,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomeScreen()));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _charcoal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                elevation: 0,
              ),
              child: Text("Explore Estates", style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotLoggedInState() {
    return FadeInUp(
      child: Container(
        padding: const EdgeInsets.all(40),
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 40),
            Icon(Icons.lock_outline_rounded, size: 80, color: _charcoal.withOpacity(0.1)),
            const SizedBox(height: 24),
            Text(
              "Please Login",
              style: GoogleFonts.playfairDisplay(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: _charcoal,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "Log in to view and manage your saved properties.",
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 15,
                color: _subtext,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => login_page()));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _charcoal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                elevation: 0,
              ),
              child: Text("Log In", style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(
        color: Color(0xFF1E1E1E),
        strokeWidth: 3,
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 48),
          const SizedBox(height: 16),
          Text(
            'Error: $error',
            style: GoogleFonts.inter(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Future<void> _removeFavorite(Map<String, dynamic> property) async {
    try {
      await FavoritesService.removeFavorite(property['favoriteId']);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                const SizedBox(width: 12),
                Expanded(child: Text('${property['title']} removed', style: GoogleFonts.inter())),
              ],
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: _charcoal,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to remove from favorites', style: GoogleFonts.inter()),
            backgroundColor: _charcoal,
          ),
        );
      }
    }
  }

  Widget _buildBottomNavBar() {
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
          unselectedItemColor: const Color(0xFF07152B),
          showSelectedLabels: false,
          showUnselectedLabels: false,
          elevation: 0,
          onTap: (index) {
            if (index == _currentIndex) return;
            if (index == 0) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => HomeScreen()),
              );
            } else if (index == 1) {
              // Already on favorites
            } else if (index == 2) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const PropertyTypes()),
              );
            } else if (index == 3) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const MessagesScreen(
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
                MaterialPageRoute(builder: (context) => const Profile_page()),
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
    );
  }

  BottomNavigationBarItem _buildBottomNavItem(IconData icon, int index) {
    bool isSelected = _currentIndex == index;
    const Color darkNavy = Color(0xFF07152B);
    return BottomNavigationBarItem(
      icon: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? darkNavy : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(
          icon,
          color: isSelected ? Colors.white : darkNavy.withOpacity(0.6),
        ),
      ),
      label: "",
    );
  }
}

// ================= PROPERTY PREVIEW SCREEN =================

class LuxuryPropertyPreview extends StatelessWidget {
  final Map<String, dynamic> property;
  
  const LuxuryPropertyPreview({super.key, required this.property});

  @override
  Widget build(BuildContext context) {
    final Color charcoal = const Color(0xFF1E1E1E);
    final Color ivoryBg = const Color(0xFFFBF9F6);
    final Color subtext = const Color(0xFF8B8B8B);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Hero(
                  tag: 'img_${property["favoriteId"]}',
                  child: Image.network(
                    property['image'],
                    height: MediaQuery.of(context).size.height * 0.55,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: charcoal.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              property['listingType'].toString().toUpperCase(),
                              style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: charcoal, letterSpacing: 1),
                            ),
                          ),
                          Text(
                            property['price'],
                            style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w800, color: charcoal),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        property['title'],
                        style: GoogleFonts.playfairDisplay(fontSize: 32, fontWeight: FontWeight.w800, color: charcoal, height: 1.1),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.location_on_outlined, size: 16, color: subtext),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              property['location'],
                              style: GoogleFonts.inter(fontSize: 15, color: subtext, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildDetailFeature(Icons.bed_outlined, "${property['beds']}", "Beds", charcoal, subtext),
                          _buildDetailFeature(Icons.bathtub_outlined, "${property['baths']}", "Baths", charcoal, subtext),
                          _buildDetailFeature(Icons.square_foot_outlined, "${property['sqft']}", "Sq.Ft.", charcoal, subtext),
                        ],
                      ),
                      const SizedBox(height: 40),
                      Text(
                        "About this estate",
                        style: GoogleFonts.playfairDisplay(fontSize: 22, fontWeight: FontWeight.w700, color: charcoal),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "An architectural masterpiece offering unparalleled luxury and sophistication. This property features bespoke finishes, expansive views, and exclusive luxury amenities tailored for the elite.",
                        style: GoogleFonts.inter(fontSize: 15, height: 1.6, color: charcoal.withOpacity(0.7)),
                      ),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 110,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black.withOpacity(0.6), Colors.transparent],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildGlassButton(Icons.arrow_back_ios_new, () => Navigator.pop(context)),
                      Row(
                        children: [
                          _buildGlassButton(Icons.ios_share, () {}),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: ClipRRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.85),
                    border: Border(top: BorderSide(color: Colors.white.withOpacity(0.5))),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: ivoryBg,
                          shape: BoxShape.circle,
                          border: Border.all(color: charcoal.withOpacity(0.1)),
                        ),
                        child: Icon(Icons.panorama_outlined, color: charcoal),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: charcoal,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                            elevation: 0,
                          ),
                          child: Text("Contact Agent", style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withOpacity(0.3)),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailFeature(IconData icon, String value, String label, Color charcoal, Color subtext) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: charcoal.withOpacity(0.03),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 24, color: charcoal),
        ),
        const SizedBox(height: 8),
        Text(value, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: charcoal)),
        Text(label, style: GoogleFonts.inter(fontSize: 12, color: subtext)),
      ],
    );
  }
}

// ================= FAVORITES DATABASE SERVICE =================

class FavoritesService {
  static final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Helper to get current user ID
  static String? get _currentUserId => _auth.currentUser?.uid;

  /// Save a property to favorites
  static Future<void> saveFavorite({
    required String propertyId,
    required String title,
    required String price,
    required String location,
    required String image,
    required int beds,
    required int baths,
    required int sqft,
    required String propertyType,
    required String listingType,
  }) async {
    final uid = _currentUserId;
    if (uid == null || uid.isEmpty) {
      throw Exception("User is not authenticated");
    }

    try {
      final propertiesRef = _dbRef.child("favorites").child(uid).child("properties");
      
      final Map<String, dynamic> propertyData = {
        "favoriteId": propertyId,
        "userId": uid,
        "image": image,
        "title": title,
        "price": price,
        "location": location,
        "beds": beds,
        "baths": baths,
        "sqft": sqft,
        "propertyType": propertyType,
        "listingType": listingType.toLowerCase().trim(),
        "createdAt": DateTime.now().toIso8601String(),
      };

      // 1. Save the property under favorites/userId/properties/propertyId
      await propertiesRef.child(propertyId).set(propertyData);

      // 2. Automatically update totalFavorites with the current number of saved properties
      await _updateTotalFavoritesCount(uid);
    } catch (e) {
      debugPrint("Error saving favorite: $e");
      rethrow;
    }
  }

  /// Remove a property from favorites
  static Future<void> removeFavorite(String propertyId) async {
    final uid = _currentUserId;
    if (uid == null || uid.isEmpty) {
      throw Exception("User is not authenticated");
    }

    try {
      final propertiesRef = _dbRef.child("favorites").child(uid).child("properties");

      // 1. Delete it from favorites/userId/properties/propertyId
      await propertiesRef.child(propertyId).remove();

      // 2. Recalculate and update totalFavorites.
      await _updateTotalFavoritesCount(uid);
    } catch (e) {
      debugPrint("Error removing favorite: $e");
      rethrow;
    }
  }

  /// Get total favorites count
  static Future<int> getTotalFavorites([String? userId]) async {
    final uid = userId ?? _currentUserId;
    if (uid == null || uid.isEmpty) {
      return 0;
    }

    try {
      final propertiesSnapshot = await _dbRef.child("favorites").child(uid).child("properties").get();
      if (propertiesSnapshot.exists && propertiesSnapshot.value != null) {
        final data = propertiesSnapshot.value;
        if (data is Map) {
          return data.length;
        }
      }
      return 0;
    } catch (e) {
      debugPrint("Error getting total favorites: $e");
      return 0;
    }
  }

  /// Recalculates and updates the totalFavorites value in DB
  static Future<void> _updateTotalFavoritesCount(String uid) async {
    final count = await getTotalFavorites(uid);
    await _dbRef.child("favorites").child(uid).child("totalFavorites").set(count);
  }
}

