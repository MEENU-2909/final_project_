import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:final_project_/features/box/home/presentation/ui/notification_bell.dart';
import 'edit_profile.dart';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'my_listed_properties.dart';

// Navigation imports
import 'package:final_project_/features/box/Addproperty/property_type/presentation/ui/property_type.dart';
import 'package:final_project_/features/box/favorites/presentaction/ui/favorite.dart';
import 'package:final_project_/features/box/message/presentation/ui/message.dart';
import 'package:final_project_/features/box/home/presentation/ui/home_screen.dart';
import 'package:final_project_/features/login_registation/presentation/ui/login.dart';

const Color darkNavy = Color(0xFF07152B);
const Color softWhite = Color(0xFFF5F5F5);
const Color lightGray = Color(0xFFEDEDED);
const Color redAccent = Color(0xFFD32F2F);

class Profile_page extends StatefulWidget {
  const Profile_page({super.key});

  @override
  State<Profile_page> createState() => _Profile_pageState();
}

class _Profile_pageState extends State<Profile_page> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final DatabaseReference _usersRef = FirebaseDatabase.instance.ref().child(
    'users',
  );
  
  final DatabaseReference _propertiesRef = FirebaseDatabase.instance.ref().child(
    'properties',
  );

  final DatabaseReference _favoritesRef = FirebaseDatabase.instance.ref().child(
    'favorites',
  );

  // Profile data state
  String _name = "User";
  String _phone = "No Phone";
  String _email = "No Email";
  String? _imagePath;
  int _listedCount = 0;
  int _savedCount = 0;
  String _currentLocation = "Fetching location...";

  final int _currentIndex = 4;

  @override
  void initState() {
    super.initState();
    // Clear image cache to ensure fresh images load
    print('=== PROFILE PAGE: Clearing image cache ===');
    imageCache.clearLiveImages();
    imageCache.clear();
    _loadProfileData();
    _loadPropertyCount();
    _loadSavedPropertyCount();
    _fetchCurrentLocation();
  }

  Future<void> _fetchCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    try {
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => _currentLocation = "Location disabled");
        return;
      }

      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() => _currentLocation = "Location permission denied");
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() => _currentLocation = "Permission denied forever");
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
      );

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        String city = place.locality ?? place.subLocality ?? "";
        String state = place.administrativeArea ?? "";
        
        setState(() {
          if (city.isNotEmpty && state.isNotEmpty) {
            _currentLocation = "$city, $state";
          } else if (city.isNotEmpty) {
            _currentLocation = city;
          } else if (state.isNotEmpty) {
            _currentLocation = state;
          } else {
            _currentLocation = "Unknown Location";
          }
        });
      } else {
        setState(() => _currentLocation = "Location not found");
      }
    } catch (e) {
      setState(() => _currentLocation = "Location error");
      print("Error fetching location: $e");
    }
  }

  Future<void> _loadPropertyCount() async {
    User? user = _auth.currentUser;

    if (user == null) {
      print("NO USER LOGIN");
      return;
    }

    print("CURRENT USER UID: ${user.uid}");

    _propertiesRef.onValue.listen((event) {
      int count = 0;

      final snapshot = event.snapshot;

      print("SNAPSHOT: ${snapshot.value}");

      if (snapshot.exists && snapshot.value != null) {
        Map data = snapshot.value as Map;

        data.forEach((key, value) {
          print("PROPERTY DATA: $value");

          if (value is Map) {
            String ownerId = value["ownerId"]?.toString() ?? "";

            print("OWNER ID: $ownerId");

            if (ownerId == user.uid) {
              count++;
            }
          }
        });
      }

      print("FINAL COUNT: $count");

      if (mounted) {
        setState(() {
          _listedCount = count;
        });
      }
    });
  }

  Future<void> _loadSavedPropertyCount() async {
    User? user = _auth.currentUser;

    if (user == null) {
      print("NO USER LOGIN FOR FAVORITES");
      return;
    }

    print("CURRENT USER UID FOR FAVORITES: ${user.uid}");

    _favoritesRef.child(user.uid).child("properties").onValue.listen((event) {
      int count = 0;
      final snapshot = event.snapshot;

      print("FAVORITES SNAPSHOT: ${snapshot.value}");

      if (snapshot.exists && snapshot.value != null) {
        if (snapshot.value is Map) {
          Map data = snapshot.value as Map;
          count = data.length;
        }
      }

      print("TOTAL SAVED COUNT: $count");

      if (mounted) {
        setState(() {
          _savedCount = count;
        });
      }
    });
  }

  Future<void> _loadProfileData() async {
    User? user = _auth.currentUser;

    if (user == null) return;

    // Load from Realtime Database
    _usersRef.child(user.uid).onValue.listen((event) {
      final data = event.snapshot.value as Map?;

      if (data != null) {
        setState(() {
          _name = (data['name']?.toString().isNotEmpty == true) ? data['name'] : "User";
          _email = (data['email']?.toString().isNotEmpty == true) ? data['email'] : "No Email";
          _phone = (data['phone']?.toString().isNotEmpty == true) ? data['phone'] : "No Phone";

          String? imageUrl = data['image'] as String?;
          if (imageUrl != null && imageUrl.isNotEmpty) {
            _imagePath = imageUrl;
          }
        });
      }
    });
  }

  void _navigateToEditProfile() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const EditProfile()),
    );

    if (result != null && result is Map<String, dynamic>) {
      print('=== PROFILE PAGE: Returned from edit, clearing cache ===');

      // Clear image cache
      imageCache.clearLiveImages();
      imageCache.clear();

      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _name = result['name'] ?? _name;
        _phone = result['phone'] ?? _phone;
        _email = result['email'] ?? _email;
        _imagePath = null; // Reset to force reload
      });

      // Wait a moment then reload
      await Future.delayed(const Duration(milliseconds: 500));
      _loadProfileData();

      // Save all to prefs as well
      await prefs.setString('profile_name', _name);
      await prefs.setString('profile_email', _email);
      await prefs.setString('profile_phone', _phone);
      if (_imagePath != null) {
        await prefs.setString('profile_image', _imagePath!);
      }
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
            children: [
              _buildTopHeader(),
              _buildProfileAvatarSection(),
              _buildEditProfileButton(),
              const SizedBox(height: 32),
              _buildStatisticsGrid(),
              const SizedBox(height: 24),
              _buildMyPropertiesPremiumCard(),
              const SizedBox(height: 32),
              _buildSectionTitle("Activity"),
              _buildSettingsList([
                _buildMenuItem(Icons.chat_bubble_outline, "My Enquiries"),
                _buildMenuItem(Icons.favorite_border, "Saved Properties"),
                _buildMenuItem(Icons.history, "Recently Viewed"),
                _buildMenuItem(
                  Icons.calendar_today_outlined,
                  "Bookings & Visits",
                ),
              ]),
              const SizedBox(height: 24),
              _buildSectionTitle("Account Management"),
              _buildSettingsList([
                _buildMenuItem(Icons.star_outline, "My Reviews"),
                _buildMenuItem(Icons.payment, "Payments"),
                _buildMenuItem(Icons.settings_outlined, "Settings"),
              ]),
              const SizedBox(height: 24),
              _buildSectionTitle("Help"),
              _buildSettingsList([
                _buildMenuItem(Icons.help_outline, "Help & Support"),
                _buildMenuItem(Icons.info_outline, "About Avenue Elite"),
              ]),
              const SizedBox(height: 32),
              _buildLogoutButton(),
              const SizedBox(height: 40),
              _buildFooter(),
              const SizedBox(height: 100), // Space for floating bottom nav
            ],
          ),
        ),
      ),
      ),
      extendBody: true,
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildTopHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.location_on, color: darkNavy, size: 20),
              const SizedBox(width: 8),
              Text(
                _currentLocation,
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: darkNavy,
                ),
              ),
            ],
          ),
          const NotificationBell(),
        ],
      ),
    );
  }

  Widget _buildProfileAvatarSection() {
    return Column(
      children: [
        const SizedBox(height: 20),
        Stack(
          children: [
            Container(
              key: ValueKey(_imagePath), // Force rebuild when image changes
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
                image: _imagePath != null && _imagePath!.isNotEmpty
                    ? DecorationImage(
                        image: NetworkImage(_imagePath!),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: _imagePath == null || _imagePath!.isEmpty
                  ? Icon(Icons.person, size: 60, color: Colors.grey[400])
                  : null,
            ),
            Positioned(
              bottom: -4,
              right: -4,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: darkNavy,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(Icons.edit, color: Colors.white, size: 16),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          _name,
          style: GoogleFonts.playfairDisplay(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: darkNavy,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.email_outlined, size: 14, color: Colors.grey[600]),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                _email,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[600],
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.phone_outlined, size: 14, color: Colors.grey[600]),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                _phone,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[600],
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildEditProfileButton() {
    return GestureDetector(
      onTap: _navigateToEditProfile,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
        decoration: BoxDecoration(
          color: softWhite,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          "Edit Profile",
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: darkNavy,
          ),
        ),
      ),
    );
  }

  Widget _buildStatisticsGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 1.5,
        children: [
          _buildStatCard(_listedCount.toString(), "Listed"),
          _buildStatCard(_savedCount.toString(), "Saved"),
        ],
      ),
    );
  }

  Widget _buildStatCard(String value, String label) {
    return GestureDetector(
      onTap: () {
        if (label == "Listed") {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const MyListedPropertiesPage(),
            ),
          );
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: softWhite,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value,
              style: GoogleFonts.playfairDisplay(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: darkNavy,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMyPropertiesPremiumCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0),
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F203C), Color(0xFF07152B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: darkNavy.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "My Properties",
            style: GoogleFonts.playfairDisplay(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: _buildPremiumStat("ALL", _listedCount.toString())),
              Expanded(child: _buildPremiumStat("ACTIVE", _listedCount.toString())),
              Expanded(child: _buildPremiumStat("PENDING", "0")),
              Expanded(child: _buildPremiumStat("INACTIVE", "0")),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.playfairDisplay(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: Colors.white.withOpacity(0.6),
            letterSpacing: 1.0,
          ),
        ),
      ],
    );
  }

  Widget _buildPromotionalBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0),
      height: 160,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: const Color(0xFF07152B),
        image: _imagePath != null && _imagePath!.isNotEmpty
            ? DecorationImage(
                image: NetworkImage(_imagePath!),
                fit: BoxFit.cover,
              )
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          if (_imagePath == null || _imagePath!.isEmpty)
            Center(
              child: Icon(
                Icons.landscape,
                size: 64,
                color: Colors.white.withOpacity(0.1),
              ),
            ),

        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.grey[500],
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsList(List<Widget> items) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(children: items),
    );
  }

  Widget _buildMenuItem(IconData icon, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: softWhite,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: darkNavy, size: 20),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: darkNavy,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right, color: Colors.grey[400], size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: OutlinedButton(
        onPressed: () async {
          try {
            // Use FirebaseAuth.instance.signOut() for logout
            await FirebaseAuth.instance.signOut();

            // After successful logout, navigate to login screen and prevent user from going back
            if (context.mounted) {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => login_page(),
                ),
                (route) => false, // Remove all previous routes
              );
            }
          } catch (e) {
            // Show SnackBar if logout fails
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Failed to logout. Please try again.'),
                  backgroundColor: redAccent,
                ),
              );
            }
          }
        },
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: redAccent, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
          minimumSize: const Size(double.infinity, 0),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.logout, color: redAccent, size: 20),
            const SizedBox(width: 8),
            Text(
              "Logout",
              style: GoogleFonts.inter(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: redAccent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        Text(
          "Curated by Avenue Elite",
          style: GoogleFonts.playfairDisplay(
            fontSize: 14,
            fontStyle: FontStyle.italic,
            color: Colors.grey[500],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          "Version 2.4.0",
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: Colors.grey[400],
          ),
        ),
      ],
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
          unselectedItemColor: darkNavy,
          showSelectedLabels: false,
          showUnselectedLabels: false,
          elevation: 0,
          onTap: (index) {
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
    bool isSelected = _currentIndex == index;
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
