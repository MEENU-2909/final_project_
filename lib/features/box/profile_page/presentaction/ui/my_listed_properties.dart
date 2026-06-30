import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';

const Color darkNavy = Color(0xFF07152B);
const Color softWhite = Color(0xFFF6F5F2);

class MyListedPropertiesPage extends StatefulWidget {
  const MyListedPropertiesPage({super.key});

  @override
  State<MyListedPropertiesPage> createState() => _MyListedPropertiesPageState();
}

class _MyListedPropertiesPageState extends State<MyListedPropertiesPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _propertiesRef =
      FirebaseDatabase.instance.ref().child('properties');

  List<Map<dynamic, dynamic>> _myProperties = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchMyProperties();
  }

  void _fetchMyProperties() {
    User? user = _auth.currentUser;
    if (user == null) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
      return;
    }

    _propertiesRef.onValue.listen((event) {
      final snapshot = event.snapshot;
      List<Map<dynamic, dynamic>> tempProperties = [];

      if (snapshot.exists && snapshot.value != null) {
        Map data = snapshot.value as Map;

        data.forEach((key, value) {
          if (value is Map) {
            String ownerId = value["ownerId"]?.toString() ?? "";
            if (ownerId == user.uid) {
              // Add key as propertyId if needed
              value['key'] = key;
              tempProperties.add(value);
            }
          }
        });
      }

      if (mounted) {
        setState(() {
          _myProperties = tempProperties;
          _isLoading = false;
        });
      }
    });
  }

  Future<void> _deleteProperty(String propertyKey) async {
    try {
      await _propertiesRef.child(propertyKey).remove();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Property deleted successfully",
            style: GoogleFonts.inter(),
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Delete failed: $e",
            style: GoogleFonts.inter(),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: softWhite,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "My Listed Properties",
          style: GoogleFonts.playfairDisplay(
            color: darkNavy,
            fontWeight: FontWeight.w700,
            fontSize: 22,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: darkNavy))
          : _myProperties.isEmpty
              ? _buildEmptyState()
              : _buildPropertiesList(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: FadeInUp(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.home_work_outlined, size: 80, color: Colors.grey.shade400),
            const SizedBox(height: 20),
            Text(
              "No Properties Found",
              style: GoogleFonts.playfairDisplay(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: darkNavy,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "You haven't listed any properties yet.",
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPropertiesList() {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: _myProperties.length,
      itemBuilder: (context, index) {
        final property = _myProperties[index];
        return FadeInUp(
          delay: Duration(milliseconds: index * 100),
          child: _buildPropertyCard(property),
        );
      },
    );
  }

  Widget _buildPropertyCard(Map<dynamic, dynamic> property) {
    String title = property['propertyTitle'] ?? property['title'] ?? "Luxury Property";
    String price = property['price']?.toString() ?? "Price on Request";
    String location = (property['location'] == null ||
            property['location'].toString().trim().isEmpty ||
            property['location'].toString() == "Unknown Location")
        ? "Location Not Added"
        : property['location'].toString();
    String status = property['status']?.toString().toUpperCase() ?? "ACTIVE";

    // Handling images appropriately if available
    List<dynamic>? images = property['images'] as List<dynamic>?;
    String? imageUrl = (images != null && images.isNotEmpty) ? images[0].toString() : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image Section
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
            child: SizedBox(
              height: 180,
              width: double.infinity,
              child: imageUrl != null && imageUrl.startsWith('http')
                  ? Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          _buildImagePlaceholder(),
                    )
                  : _buildImagePlaceholder(),
            ),
          ),
          
          // Details Section
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: darkNavy,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: status == "ACTIVE"
                                ? Colors.green.shade50
                                : Colors.orange.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            status,
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: status == "ACTIVE"
                                  ? Colors.green.shade700
                                  : Colors.orange.shade700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                title: Text(
                                  "Delete Property",
                                  style: GoogleFonts.playfairDisplay(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                content: Text(
                                  "Are you sure you want to delete this property?",
                                  style: GoogleFonts.inter(),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                    child: Text(
                                      "Cancel",
                                      style: GoogleFonts.inter(
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: () async {
                                      Navigator.pop(context);
                                      await _deleteProperty(
                                        property['key'],
                                      );
                                    },
                                    child: Text(
                                      "Delete",
                                      style: GoogleFonts.inter(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.delete_outline,
                              color: Colors.red.shade700,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 16, color: Colors.grey.shade500),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        location,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Divider(color: Colors.grey.shade100),
                const SizedBox(height: 12),
                Text(
                  "₹ $price",
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFB08D57), // Gold accent
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      color: Colors.grey.shade200,
      child: Center(
        child: Icon(Icons.image_not_supported_outlined, size: 40, color: Colors.grey.shade400),
      ),
    );
  }
}
