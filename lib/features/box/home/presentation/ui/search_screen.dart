import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';
import 'package:geocoding/geocoding.dart' hide Location;

// Imports for listing and details screens
import 'package:final_project_/features/box/categories/house_list/presentaction/ui/houselist.dart';
import 'package:final_project_/features/box/categories/apartment_list/presentation/ui/apartmentlist.dart';
import 'package:final_project_/features/box/categories/commercial_list/presentaction/provider/ui/commerciallist.dart';
import 'package:final_project_/features/box/categories/plots_list/presentation/provider/ui/plots.dart';
import 'package:final_project_/features/box/fulldetails/presantaction/ui/fulldetails.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController propertyController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final Location _location = Location();
  final DatabaseReference _propertyRef = FirebaseDatabase.instance.ref("properties");
  
  String _locationName = "Kochi, Kerala";
  bool _isSearching = false;
  bool _hasSearched = false;
  List<Map<String, dynamic>> _searchResults = [];
  List<String> _recentSearches = ["House Sale", "Apartment Rent", "Kochi"];

  // Location search state
  List<String> _allLocations = [];
  List<String> _filteredLocations = [];
  final List<String> _propertyTypes = ["house", "apartment", "commercial", "plot"];

  // Colors based on luxury editorial style specifications
  final Color _primaryColor = const Color(0xFF07152B); // Dark Navy
  final Color _bgColor = const Color(0xFFF5F5F3);      // Soft Light Gray
  final Color _cardColor = const Color(0xFFFFFFFF);    // White
  final Color _accentColor = const Color(0xFFD6E4FF);  // Light Blue
  final Color _textSecondary = const Color(0xFF8A8A8A);// Soft Gray

  @override
  void initState() {
    super.initState();
    _initLocationDetection();
    _loadUniqueLocations();
  }

  @override
  void dispose() {
    propertyController.dispose();
    locationController.dispose();
    super.dispose();
  }

  Future<void> _initLocationDetection() async {
    try {
      bool serviceEnabled = await _location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await _location.requestService();
        if (!serviceEnabled) return;
      }

      PermissionStatus permissionGranted = await _location.hasPermission();
      if (permissionGranted == PermissionStatus.denied) {
        permissionGranted = await _location.requestPermission();
        if (permissionGranted != PermissionStatus.granted) return;
      }

      final LocationData locationData = await _location.getLocation();
      final double? lat = locationData.latitude;
      final double? lng = locationData.longitude;

      if (lat != null && lng != null) {
        List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);
        if (placemarks.isNotEmpty) {
          final Placemark pm = placemarks.first;
          setState(() {
            _locationName = "${pm.locality ?? pm.subAdministrativeArea ?? ''}, ${pm.administrativeArea ?? ''}";
            locationController.text = _locationName;
          });
        }
      }
    } catch (e) {
      debugPrint("Error detecting location: $e");
    }
  }

  void _loadUniqueLocations() {
    _propertyRef.get().then((DataSnapshot snapshot) {
      if (snapshot.value == null) return;
      Map<dynamic, dynamic> data = snapshot.value as Map<dynamic, dynamic>;
      Set<String> uniqueLocs = {};
      data.forEach((key, value) {
        if (value is Map) {
          String loc = value['location']?.toString().trim() ?? '';
          if (loc.isNotEmpty && loc != "Unknown Location" && loc != "Location Not Added") {
            uniqueLocs.add(loc);
          }
        }
      });
      setState(() {
        _allLocations = uniqueLocs.toList();
        _filteredLocations = _allLocations;
      });
    }).catchError((e) {
      debugPrint("Error loading locations: $e");
    });
  }

  void _filterLocations(String query) {
    if (query.trim().isEmpty) {
      setState(() {
        _filteredLocations = _allLocations;
      });
      return;
    }
    setState(() {
      _filteredLocations = _allLocations
          .where((loc) => loc.toLowerCase().contains(query.toLowerCase().trim()))
          .toList();
    });
  }

  void _showLocationSearchBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                height: MediaQuery.of(context).size.height * 0.75,
                decoration: BoxDecoration(
                  color: _bgColor,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, -10),
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Handle Bar
                    Center(
                      child: Container(
                        width: 40,
                        height: 5,
                        decoration: BoxDecoration(
                          color: _textSecondary.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Title
                    Text(
                      "Select Location",
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: _primaryColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Search Location Field
                    Container(
                      height: 54,
                      decoration: BoxDecoration(
                        color: _cardColor,
                        borderRadius: BorderRadius.circular(27),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.02),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: TextField(
                        onChanged: (value) {
                          _filterLocations(value);
                          setModalState(() {});
                        },
                        style: GoogleFonts.inter(fontSize: 14, color: _primaryColor),
                        decoration: InputDecoration(
                          hintText: "Search city, state, or area...",
                          hintStyle: GoogleFonts.inter(color: _textSecondary, fontSize: 13),
                          prefixIcon: Icon(Icons.search, color: _primaryColor, size: 20),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 17),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Location suggestion list
                    Expanded(
                      child: _filteredLocations.isEmpty
                          ? Center(
                              child: Text(
                                "No locations found",
                                style: GoogleFonts.inter(color: _textSecondary, fontSize: 14),
                              ),
                            )
                          : ListView.builder(
                              physics: const BouncingScrollPhysics(),
                              itemCount: _filteredLocations.length,
                              itemBuilder: (context, index) {
                                final loc = _filteredLocations[index];
                                return GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _locationName = loc;
                                      locationController.text = loc;
                                    });
                                    Navigator.pop(context);
                                  },
                                  child: Container(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                                    decoration: BoxDecoration(
                                      color: _cardColor,
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.02),
                                          blurRadius: 5,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(Icons.location_on_outlined, color: _primaryColor, size: 18),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            loc,
                                            style: GoogleFonts.inter(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: _primaryColor,
                                            ),
                                          ),
                                        ),
                                        Icon(Icons.arrow_forward_ios_rounded, color: _textSecondary, size: 12),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _performDoubleSearch() {
    final propQuery = propertyController.text.toLowerCase().trim();
    final locQuery = locationController.text.toLowerCase().trim();

    debugPrint("DEBUG: _performDoubleSearch triggered");
    debugPrint("DEBUG: Property Query: '$propQuery'");
    debugPrint("DEBUG: Location Query: '$locQuery'");

    if (propQuery.isEmpty && locQuery.isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
        _hasSearched = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _hasSearched = true;
    });

    _propertyRef.get().then((DataSnapshot snapshot) {
      if (snapshot.value == null) {
        setState(() {
          _searchResults = [];
          _isSearching = false;
        });
        return;
      }

      Map<dynamic, dynamic> data = snapshot.value as Map<dynamic, dynamic>;
      List<Map<String, dynamic>> results = [];

      data.forEach((key, value) {
        if (value is Map) {
          String propertyType = value['propertyType']?.toString().toLowerCase() ?? '';
          String location = value['location']?.toString().toLowerCase() ?? '';

          bool matchesProp = propQuery.isEmpty || propertyType.contains(propQuery);
          bool matchesLoc = locQuery.isEmpty || location.contains(locQuery);

          if (matchesProp && matchesLoc) {
            Map<String, dynamic> prop = Map<String, dynamic>.from(value);
            if (!prop.containsKey('propertyId')) {
              prop['propertyId'] = key;
            }
            results.add(prop);
          }
        }
      });

      setState(() {
        _searchResults = results;
        _isSearching = false;
      });
    }).catchError((e) {
      debugPrint("Search execution error: $e");
      setState(() {
        _isSearching = false;
      });
    });
  }

  void _onRecentSearchTap(String query) {
    String lowerQuery = query.toLowerCase();
    String detectedProp = "";

    for (var type in _propertyTypes) {
      if (lowerQuery.contains(type)) {
        detectedProp = type[0].toUpperCase() + type.substring(1);
        break;
      }
    }

    if (detectedProp.isNotEmpty) {
      propertyController.text = detectedProp;
      String remaining = query.replaceAll(RegExp(detectedProp, caseSensitive: false), "").trim();
      if (remaining.isNotEmpty) {
        locationController.text = remaining;
      } else {
        locationController.text = "";
      }
    } else {
      locationController.text = query;
      propertyController.text = "";
    }

    _performDoubleSearch();
  }

  void _addQueryToRecent(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    setState(() {
      _recentSearches.removeWhere((item) => item.toLowerCase() == trimmed.toLowerCase());
      _recentSearches.insert(0, trimmed);
      if (_recentSearches.length > 5) {
        _recentSearches.removeLast();
      }
    });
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
          child: Column(
          children: [
            // --- Header Section ---
            FadeInDown(
              duration: const Duration(milliseconds: 600),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.85),
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.black.withOpacity(0.03),
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back_ios_new_rounded, color: _primaryColor, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text(
                      "Avenue Elite",
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: _primaryColor,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
            ),

            // --- Scrollable Content ---
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- Hero Section ---
                    FadeInLeft(
                      duration: const Duration(milliseconds: 700),
                      child: Text(
                        "Search\nProperties",
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 52,
                          fontWeight: FontWeight.bold,
                          color: _primaryColor,
                          height: 1.15,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    FadeInLeft(
                      duration: const Duration(milliseconds: 800),
                      child: Text(
                        "Find your perfect place in the curated collection",
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 16,
                          fontStyle: FontStyle.italic,
                          color: _textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // --- Property Field ---
                    FadeInUp(
                      duration: const Duration(milliseconds: 600),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Property",
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: _primaryColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            height: 60,
                            decoration: BoxDecoration(
                              color: _cardColor,
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.04),
                                  blurRadius: 15,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: TextField(
                              controller: propertyController,
                              style: GoogleFonts.inter(
                                fontSize: 15,
                                color: _primaryColor,
                              ),
                              decoration: InputDecoration(
                                hintText: "Enter property type",
                                hintStyle: GoogleFonts.inter(
                                  color: _textSecondary,
                                  fontSize: 14,
                                ),
                                prefixIcon: Padding(
                                  padding: const EdgeInsets.only(left: 18, right: 12),
                                  child: Icon(Icons.search, color: _primaryColor, size: 22),
                                ),
                                suffixIcon: propertyController.text.isNotEmpty
                                    ? IconButton(
                                        icon: Icon(Icons.clear, color: _primaryColor),
                                        onPressed: () {
                                          propertyController.clear();
                                          setState(() {});
                                        },
                                      )
                                    : null,
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(vertical: 18),
                              ),
                              onChanged: (val) => setState(() {}),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // --- Location Field ---
                    FadeInUp(
                      duration: const Duration(milliseconds: 650),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Location",
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: _primaryColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            height: 60,
                            decoration: BoxDecoration(
                              color: _cardColor,
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.04),
                                  blurRadius: 15,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: TextField(
                              controller: locationController,
                              style: GoogleFonts.inter(
                                fontSize: 15,
                                color: _primaryColor,
                              ),
                              decoration: InputDecoration(
                                hintText: "Enter location",
                                hintStyle: GoogleFonts.inter(
                                  color: _textSecondary,
                                  fontSize: 14,
                                ),
                                prefixIcon: Padding(
                                  padding: const EdgeInsets.only(left: 18, right: 12),
                                  child: Icon(Icons.location_on, color: _primaryColor, size: 22),
                                ),
                                suffixIcon: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (locationController.text.isNotEmpty)
                                      IconButton(
                                        icon: Icon(Icons.clear, color: _primaryColor, size: 20),
                                        onPressed: () {
                                          locationController.clear();
                                          setState(() {});
                                        },
                                      ),
                                    IconButton(
                                      icon: Icon(Icons.my_location, color: _primaryColor, size: 20),
                                      onPressed: _initLocationDetection,
                                    ),
                                    const SizedBox(width: 10),
                                  ],
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(vertical: 18),
                              ),
                              onChanged: (val) => setState(() {}),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // --- Search Button ---
                    FadeInUp(
                      duration: const Duration(milliseconds: 700),
                      child: GestureDetector(
                        onTap: () {
                          debugPrint("DEBUG: Search Properties Button Tapped");
                          if (propertyController.text.trim().isNotEmpty || locationController.text.trim().isNotEmpty) {
                            if (propertyController.text.trim().isNotEmpty) {
                              _addQueryToRecent(propertyController.text);
                            }
                            if (locationController.text.trim().isNotEmpty) {
                              _addQueryToRecent(locationController.text);
                            }
                            _performDoubleSearch();
                          } else {
                            setState(() {
                              _hasSearched = false;
                              _searchResults = [];
                            });
                          }
                        },
                        child: Container(
                          width: double.infinity,
                          height: 58,
                          decoration: BoxDecoration(
                            color: _primaryColor,
                            borderRadius: BorderRadius.circular(29),
                            boxShadow: [
                              BoxShadow(
                                color: _primaryColor.withOpacity(0.15),
                                blurRadius: 15,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.search, color: Colors.white, size: 20),
                              const SizedBox(width: 10),
                              Text(
                                "Search Properties",
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // --- Dynamic Content Zone (Results or Filters) ---
                    if (_hasSearched) ...[
                      // --- Search Results Section ---
                      if (_isSearching)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 60),
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      else if (_searchResults.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 60),
                            child: Column(
                              children: [
                                Icon(Icons.search_off_rounded, size: 48, color: _textSecondary),
                                const SizedBox(height: 16),
                                Text(
                                  "No matching properties found",
                                  style: GoogleFonts.inter(
                                    fontSize: 15,
                                    color: _textSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        FadeInUp(
                          duration: const Duration(milliseconds: 500),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Search Results (${_searchResults.length})",
                                style: GoogleFonts.inter(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: _primaryColor,
                                ),
                              ),
                              const SizedBox(height: 16),
                              ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: _searchResults.length,
                                itemBuilder: (context, index) {
                                  return SearchResultCard(property: _searchResults[index]);
                                },
                              ),
                            ],
                          ),
                        ),
                    ] else ...[


                      // --- Recent Searches Section ---
                      if (_recentSearches.isNotEmpty) ...[
                        FadeInUp(
                          duration: const Duration(milliseconds: 800),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Recent Searches",
                                    style: GoogleFonts.inter(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: _primaryColor,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _recentSearches.clear();
                                      });
                                    },
                                    child: Text(
                                      "CLEAR ALL",
                                      style: GoogleFonts.inter(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: _textSecondary,
                                        letterSpacing: 1.0,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: _recentSearches.map((query) {
                                  return GestureDetector(
                                    onTap: () {
                                      _onRecentSearchTap(query);
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEBEBEB),
                                        borderRadius: BorderRadius.circular(20),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.03),
                                            blurRadius: 5,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            query,
                                            style: GoogleFonts.inter(
                                              fontSize: 13,
                                              color: _primaryColor,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          GestureDetector(
                                            onTap: () {
                                              setState(() {
                                                _recentSearches.remove(query);
                                              });
                                            },
                                            child: Icon(
                                              Icons.close,
                                              size: 14,
                                              color: _textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                      ],

                      // --- Search By Type Section ---
                      FadeInUp(
                        duration: const Duration(milliseconds: 900),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Search By Type",
                              style: GoogleFonts.playfairDisplay(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: _primaryColor,
                              ),
                            ),
                            const SizedBox(height: 16),
                            GridView.count(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              crossAxisCount: 2,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              childAspectRatio: 1.0,
                              children: [
                                SearchTypeCard(
                                  label: "House Sale",
                                  icon: Icons.home,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const houseList(initialCategoryIndex: 1)),
                                  ),
                                ),
                                SearchTypeCard(
                                  label: "House Rent",
                                  icon: Icons.vpn_key_rounded,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const houseList(initialCategoryIndex: 2)),
                                  ),
                                ),
                                SearchTypeCard(
                                  label: "Apartment Sale",
                                  icon: Icons.apartment,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const ApartmentList(initialCategoryIndex: 1)),
                                  ),
                                ),
                                SearchTypeCard(
                                  label: "Apartment Rent",
                                  icon: Icons.domain,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const ApartmentList(initialCategoryIndex: 2)),
                                  ),
                                ),
                                SearchTypeCard(
                                  label: "Commercial Sale",
                                  icon: Icons.business,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const CommercialList(initialCategoryIndex: 1)),
                                  ),
                                ),
                                SearchTypeCard(
                                  label: "Commercial Rent",
                                  icon: Icons.storefront,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const CommercialList(initialCategoryIndex: 2)),
                                  ),
                                ),
                                SearchTypeCard(
                                  label: "Plot Sale",
                                  icon: Icons.terrain,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const PlotList(initialFilterIndex: 1)),
                                  ),
                                ),
                                SearchTypeCard(
                                  label: "Plot Rent",
                                  icon: Icons.landscape,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => const PlotList(initialFilterIndex: 2)),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

class SearchTypeCard extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const SearchTypeCard({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  State<SearchTypeCard> createState() => _SearchTypeCardState();
}

class _SearchTypeCardState extends State<SearchTypeCard> {
  double _scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _scale = 0.95),
      onTapUp: (_) {
        setState(() => _scale = 1.0);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _scale = 1.0),
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Top Circular Icon Background
              Container(
                width: 50,
                height: 50,
                decoration: const BoxDecoration(
                  color: Color(0xFFF5F5F3),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  widget.icon,
                  color: const Color(0xFF07152B),
                  size: 24,
                ),
              ),
              const SizedBox(height: 16),
              // Bottom Uppercase Label
              Text(
                widget.label.toUpperCase(),
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF07152B),
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SearchResultCard extends StatelessWidget {
  final Map<String, dynamic> property;

  const SearchResultCard({super.key, required this.property});

  @override
  Widget build(BuildContext context) {
    final title = property['propertyTitle'] ?? 'Luxury Property';
    final price = "₹${property['price'] ?? 'Price on Request'}";
    final location = property['location'] ?? 'Location Not Added';
    final beds = "${property['bedroom'] ?? '0'} Beds";
    final baths = "${property['bathroom'] ?? '0'} Baths";
    final area = "${property['builtarea'] ?? '0'} sqft";
    final imageUrl = (property['images'] != null && property['images'].isNotEmpty)
        ? property['images'][0]
        : 'https://images.unsplash.com/photo-1600596542815-ffad4c1539a9?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80';

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => Fulldetails(
              propertyType: property['propertyType'],
              listingType: property['listingType'],
              price: property['price'],
              propertyTitle: property['propertyTitle'],
              bathroom: property['bathroom']?.toString(),
              bedroom: property['bedroom']?.toString(),
              floor: property['floor']?.toString(),
              builtarea: property['builtarea']?.toString(),
              landarea: property['landarea']?.toString(),
              parkingValue: property['parkingValue'],
              furnishingValue: property['furnishingValue'],
              facingValue: property['facingValue'],
              location: (property['latitude'] != null && property['longitude'] != null)
                  ? LatLng(
                      double.tryParse(property['latitude'].toString()) ?? 0.0,
                      double.tryParse(property['longitude'].toString()) ?? 0.0,
                    )
                  : null,
              images: null,
              description: property['description'],
              possession: property['possession'],
              propertyage: property['propertyage'],
              ownerId: property['userId'],
              ownerName: property['ownerName'],
              ownerImage: property['ownerImage'],
              networkImages: property['images'] != null
                  ? List<String>.from(property['images'])
                  : [],
              locationName: property['location'],
              ownerPhone: property['ownerPhone']?.toString(),
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Image
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                imageUrl,
                width: 90,
                height: 90,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 90,
                    height: 90,
                    color: Colors.grey[200],
                    child: const Icon(Icons.broken_image, color: Colors.grey),
                  );
                },
              ),
            ),
            const SizedBox(width: 16),
            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF07152B),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 12, color: Colors.grey),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        price,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF07152B),
                        ),
                      ),
                      Text(
                        "${beds.split(' ')[0]}B / ${baths.split(' ')[0]}T / ${area.split(' ')[0]}sf",
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: Colors.grey[500],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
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
}
