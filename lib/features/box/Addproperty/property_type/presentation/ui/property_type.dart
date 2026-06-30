import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';

import 'package:final_project_/features/box/Addproperty/apartmentproperty/add/presentaction/ui/add.dart';
import 'package:final_project_/features/box/Addproperty/commercial/add/presentaction/ui/add.dart';
import 'package:final_project_/features/box/Addproperty/homeproperty/add/presentaction/ui/add.dart';
import 'package:final_project_/features/box/Addproperty/plotproperty/add/presentaction/ui/add.dart';
import 'package:final_project_/features/box/home/presentation/ui/home_screen.dart';
import 'package:final_project_/features/box/favorites/presentaction/ui/favorite.dart';
import 'package:final_project_/features/box/message/presentation/ui/message.dart';
import 'package:final_project_/features/box/profile_page/presentaction/ui/profile.dart';

class PropertyTypes extends StatefulWidget {
  const PropertyTypes({super.key});

  @override
  State<PropertyTypes> createState() => _PropertyTypeScreenState();
}

class _PropertyTypeScreenState extends State<PropertyTypes> {
  int? selectedPropertyType;
  final int _currentIndex = 2;

  final Color _bgIvory = const Color(0xFFF5F3EF);
  final Color _navyOverlay = const Color(0xFF06142B);
  final Color _goldAccent = const Color(0xFFC8A96B);

  late final List<Map<String, dynamic>> properties;

  @override
  void initState() {
    super.initState();
    properties = [
      {
        "title": "House",
        "tag": "REFINED",
        "description": "Exclusive private estates and luxury villas.",
        "image": "https://images.unsplash.com/photo-1600596542815-ffad4c1539a9?q=80&w=800",
        "btnText": "Select Villa",
        "type": "House",
      },
      {
        "title": "Apartment",
        "tag": "URBAN",
        "description": "Premium skyline flats and multi-level penthouses.",
        "image": "https://images.unsplash.com/photo-1545324418-cc1a3fa10c00?q=80&w=800",
        "btnText": "Select Flats",
        "type": "Apartment",
      },
      {
        "title": "Plot",
        "tag": "ORGANIC",
        "description": "Prime land for bespoke architectural masterpieces.",
        "image": "https://images.unsplash.com/photo-1500382017468-9049fed747ef?q=80&w=800",
        "btnText": "Select Land",
        "type": "Plot",
      },
      {
        "title": "Commercial",
        "tag": "STRATEGIC",
        "description": "High-end commercial spaces and elite boutiques.",
        "image": "https://images.unsplash.com/photo-1497366216548-37526070297c?q=80&w=800",
        "btnText": "Select Office",
        "type": "Commercial",
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: _buildTopNav(),
      extendBody: true,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeroSection(),
              const SizedBox(height: 24),
              ...List.generate(properties.length, (index) {
                return FadeInUp(
                  delay: Duration(milliseconds: 100 * index),
                  child: _buildPropertyCard(index),
                );
              }),
              _buildFooter(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  PreferredSizeWidget _buildTopNav() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        "Avenue Elite",
        style: GoogleFonts.playfairDisplay(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: Colors.black,
          letterSpacing: 0.5,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.more_vert, color: Colors.black, size: 24),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildHeroSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeInDown(
            child: Text(
              "Property Type",
              style: GoogleFonts.playfairDisplay(
                fontSize: 42,
                fontWeight: FontWeight.w700,
                color: Colors.black,
                letterSpacing: -0.5,
              ),
            ),
          ),
          const SizedBox(height: 16),
          FadeInDown(
            delay: const Duration(milliseconds: 100),
            child: Text(
              "Choose the category that best represents your estate. Our curated collections ensure your listing reaches the right connoisseurs.",
              style: GoogleFonts.inter(
                fontSize: 15,
                color: Colors.black87,
                height: 1.6,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPropertyCard(int index) {
    final data = properties[index];
    final isSelected = selectedPropertyType == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedPropertyType = index;
        });
        Future.delayed(const Duration(milliseconds: 300), () => _handleContinue(index));
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        height: 380, // Tall cinematic card
        transform: Matrix4.identity()..scale(isSelected ? 1.02 : 1.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(36), // 30px+ as requested
          boxShadow: [
            BoxShadow(
              color: isSelected ? _navyOverlay.withOpacity(0.3) : Colors.black.withOpacity(0.1),
              blurRadius: isSelected ? 40 : 20,
              offset: Offset(0, isSelected ? 20 : 10),
            )
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(36),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Full Background Image
              Image.network(
                data['image'],
                fit: BoxFit.cover,
              ),
              // Cinematic Dark Gradient Overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _navyOverlay.withOpacity(0.9),
                      _navyOverlay.withOpacity(0.2),
                      Colors.transparent,
                      _navyOverlay.withOpacity(0.5),
                    ],
                    stops: const [0.0, 0.5, 0.7, 1.0],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                ),
              ),
              
              // Top Right Floating Tag
              Positioned(
                top: 24,
                right: 24,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withOpacity(0.3)),
                      ),
                      child: Text(
                        data['tag'],
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 2.0,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              
              // Bottom Content Area
              Positioned(
                bottom: 32,
                left: 24,
                right: 24,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data['title'],
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 36,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      data['description'],
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.8),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Floating Pill Button
                    Align(
                      alignment: Alignment.centerLeft,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                        decoration: BoxDecoration(
                          color: isSelected ? _goldAccent : Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: isSelected ? _goldAccent.withOpacity(0.4) : Colors.black.withOpacity(0.1),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            )
                          ]
                        ),
                        child: Text(
                          data['btnText'],
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isSelected ? Colors.white : Colors.black,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      child: FadeInUp(
        delay: const Duration(milliseconds: 800),
        child: Column(
          children: [
            Center(
              child: Text(
                "“The Curator’s Choice”",
                style: GoogleFonts.playfairDisplay(
                  fontSize: 18,
                  fontStyle: FontStyle.italic,
                  color: Colors.black54,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Privacy Policy",
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.black45,
                    decoration: TextDecoration.underline,
                  ),
                ),
                const SizedBox(width: 24),
                Text(
                  "Terms of Service",
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.black45,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 60), // Space for bottom nav
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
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
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const favorites_page()),
              );
            } else if (index == 2) {
              // Already on Add Property Type (PropertyTypes)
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

  void _handleContinue(int index) {
    final type = properties[index]['type'];
    Widget destination;

    if (type == "House") {
      destination = AddhomePropertyScreen(propertyType: type);
    } else if (type == "Apartment") {
      destination = AddapartmentPropertyScreen(propertyType: type);
    } else if (type == "Plot") {
      destination = AddPlotPropertyScreen(propertyType: type);
    } else {
      destination = AddCommercialPropertyScreen(propertyType: type);
    }

    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (context, animation, secondaryAnimation) => destination,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
      ),
    );
  }
}
