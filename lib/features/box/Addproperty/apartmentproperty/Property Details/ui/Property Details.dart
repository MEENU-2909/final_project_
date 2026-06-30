import 'package:final_project_/features/box/home/presentation/ui/home_screen.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'dart:typed_data';
import 'dart:convert';
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:final_project_/services/cloudinary_service.dart';

class PropertyDetailsScreen extends StatefulWidget {
  final String? propertyType;
  final String? listingType;
  final String? price;
  final String? propertyTitle;
  final String? bathroom;
  final String? bedroom;
  final String? floor;
  final String? builtarea;
  final String? landarea;
  final String? parkingValue;
  final String? furnishingValue;
  final String? facingValue;
  final LatLng? location;
  final String? locationName;
  final List<XFile>? images;
  final String? description;
    final String? possession;
  final String? propertyage;
  

  const PropertyDetailsScreen({
    super.key,
    this.propertyType,
    this.listingType,
    this.price,
    this.propertyTitle,
    this.bathroom,
    this.bedroom,
    this.floor,
    this.builtarea,
    this.landarea,
    this.parkingValue,
    this.furnishingValue,
    this.facingValue,
    this.location,
    this.locationName,
    this.images,
    this.description,
         this.possession,
     this.propertyage,
  });

  @override
  State<PropertyDetailsScreen> createState() => _PropertyDetailsScreenState();
}

class _PropertyDetailsScreenState extends State<PropertyDetailsScreen> {
  bool isFavorite = false;
  bool isExpanded = false;
  bool isLoading = false;

  final databaseRef = FirebaseDatabase.instance.ref("properties");

  // Upload Images using Cloudinary
  Future<List<String>> uploadImages() async {
    List<String> imageUrls = [];

    if (widget.images == null || widget.images!.isEmpty) {
      return imageUrls;
    }

    try {
      List<File> imageFiles = widget.images!.map((xfile) => File(xfile.path)).toList();
      imageUrls = await CloudinaryService.uploadMultipleImages(imageFiles);
    } catch (e) {
      debugPrint("UPLOAD ERROR: $e");
    }

    return imageUrls;
  }

  // Save Property Data

  Future<void> saveProperty() async {

  if (isLoading) return;

  setState(() {
    isLoading = true;
  });

  try {

    // Upload images to Cloudinary
    List<String> imageUrls = await uploadImages();

      String userId = FirebaseAuth.instance.currentUser?.uid ?? "";
      String propertyId = DateTime.now().millisecondsSinceEpoch.toString();

      String ownerPhone = "";
      String ownerName = "";
      String ownerImage = "";

      if (userId.isNotEmpty) {
        final userSnap = await FirebaseDatabase.instance.ref().child('users').child(userId).get();
        if (userSnap.exists && userSnap.value != null) {
          final userData = Map<String, dynamic>.from(userSnap.value as Map);
          ownerPhone = userData['phone']?.toString() ?? "";
          ownerName = userData['name']?.toString() ?? "";
          ownerImage = userData['image']?.toString() ?? "";
        }
      }

      await databaseRef.child(propertyId).set({
        "userId": FirebaseAuth.instance.currentUser!.uid,
        "ownerId": FirebaseAuth.instance.currentUser!.uid,
        "ownerName": ownerName,
        "ownerImage": ownerImage,
        "ownerPhone": ownerPhone,
        "propertyId": propertyId,
        "propertyType": widget.propertyType ?? "",
        "listingType": widget.listingType ?? "",
        "price": widget.price ?? "",
        "propertyTitle": widget.propertyTitle ?? "",
        "bathroom": widget.bathroom ?? "",
        "bedroom": widget.bedroom ?? "",
        "floor": widget.floor ?? "",
        "builtarea": widget.builtarea ?? "",
        "landarea": widget.landarea ?? "",
        "parkingValue": widget.parkingValue ?? "",
        "furnishingValue": widget.furnishingValue ?? "",
        "facingValue": widget.facingValue ?? "",
        "latitude": widget.location?.latitude ?? 0.0,
        "longitude": widget.location?.longitude ?? 0.0,
        "location": widget.locationName ?? "",
        "images": imageUrls,
        "createdAt": DateTime.now().toIso8601String(),
        "description": widget.description ?? "",
        "possession": widget.possession ?? "",
        "propertyage": widget.propertyage ?? "",
      });

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Saved Successfully"),
      ),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => HomeScreen(),
      ),
    );

  } catch (e) {

    setState(() {
      isLoading = false;
    });

    debugPrint(e.toString());
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImageGallery(),
            _buildPropertyOverview(),
            _buildPropertyFeaturesCard(),
            _buildLocationPreviewCard(),
            _buildPropertyDescription(),
            _buildPropertySpecifications(),
            const SizedBox(height: 30),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomStickyButton(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0.5,
      shadowColor: Colors.black12,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios_new,
          color: Colors.black87,
          size: 20,
        ),
        onPressed: () => Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => HomeScreen()),
        ),
      ),
      centerTitle: true,
      title: Text(
        "Property Details",
        style: GoogleFonts.outfit(
          color: Colors.black87,
          fontWeight: FontWeight.w600,
          fontSize: 18,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.share_outlined, color: Colors.black87),
          onPressed: () {},
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  int _selectedImageIndex = 0;
  final PageController _pageController = PageController();

  Widget _buildImageGallery() {
    final hasLocalImages = widget.images != null && widget.images!.isNotEmpty;
    final totalImages = hasLocalImages ? widget.images!.length : 4;
    
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SizedBox(
                  height: 220,
                  width: double.infinity,
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() {
                        _selectedImageIndex = index;
                      });
                    },
                    itemCount: totalImages,
                    itemBuilder: (context, index) {
                      if (hasLocalImages) {
                        final file = File(widget.images![index].path);
                        return kIsWeb 
                          ? FutureBuilder<Uint8List>(
                              future: widget.images![index].readAsBytes(),
                              builder: (context, snapshot) {
                                if (snapshot.hasData) {
                                  return Image.memory(snapshot.data!, fit: BoxFit.cover);
                                }
                                return const Center(child: CircularProgressIndicator());
                              },
                            )
                          : Image.file(file, fit: BoxFit.cover);
                      } else {
                        final fallbacks = [
                          "https://images.unsplash.com/photo-1613490493576-7fde63acd811?q=80&w=2071&auto=format&fit=crop",
                          "https://images.unsplash.com/photo-1600121848594-d8644e57abab?q=80&w=2070&auto=format&fit=crop",
                          "https://images.unsplash.com/photo-1600566753190-17f0bb2a6c3e?q=80&w=2070&auto=format&fit=crop",
                          "https://images.unsplash.com/photo-1584622650111-993a426fbf0a?q=80&w=2070&auto=format&fit=crop",
                        ];
                        return Image.network(fallbacks[index % fallbacks.length], fit: BoxFit.cover);
                      }
                    },
                  ),
                ),
              ),
              Positioned(
                bottom: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    "${_selectedImageIndex + 1}/$totalImages",
                    style: GoogleFonts.outfit(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 70,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            scrollDirection: Axis.horizontal,
            itemCount: totalImages,
            itemBuilder: (context, index) {
              final isSelected = _selectedImageIndex == index;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedImageIndex = index;
                    _pageController.animateToPage(
                      index,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  });
                },
                child: Container(
                  width: 70,
                  margin: const EdgeInsets.symmetric(horizontal: 4.0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? Colors.black : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: hasLocalImages
                      ? (kIsWeb
                          ? FutureBuilder<Uint8List>(
                              future: widget.images![index].readAsBytes(),
                              builder: (context, snapshot) {
                                if (snapshot.hasData) {
                                  return Image.memory(snapshot.data!, fit: BoxFit.cover);
                                }
                                return const Center(child: CircularProgressIndicator());
                              },
                            )
                          : Image.file(File(widget.images![index].path), fit: BoxFit.cover))
                      : Image.network(
                          [
                            "https://images.unsplash.com/photo-1613490493576-7fde63acd811?q=80&w=2071&auto=format&fit=crop",
                            "https://images.unsplash.com/photo-1600121848594-d8644e57abab?q=80&w=2070&auto=format&fit=crop",
                            "https://images.unsplash.com/photo-1600566753190-17f0bb2a6c3e?q=80&w=2070&auto=format&fit=crop",
                            "https://images.unsplash.com/photo-1584622650111-993a426fbf0a?q=80&w=2070&auto=format&fit=crop",
                          ][index % 4],
                          fit: BoxFit.cover,
                        ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPropertyOverview() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  widget.propertyTitle ?? "Modern 3 BHK House",
                  style: GoogleFonts.outfit(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  widget.listingType ?? "Ready to Move",
                  style: GoogleFonts.outfit(
                    color: Colors.green[700],
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            "₹ ${widget.price ?? '75,00,000'}",
            style: GoogleFonts.outfit(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.location_on_outlined, color: Colors.black54, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  widget.locationName ?? "Location Not Added",
                  style: GoogleFonts.outfit(
                    color: Colors.black54,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {},
                child: Text(
                  "View on Map",
                  style: GoogleFonts.outfit(
                    color: Colors.blue[700],
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPropertyFeaturesCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 15,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildFeatureItem(Icons.bed_outlined, "${widget.bedroom ?? '3'} Bedrooms"),
            _buildFeatureItem(Icons.bathtub_outlined, "${widget.bathroom ?? '3'} Bathrooms"),
            _buildFeatureItem(Icons.square_foot_outlined, "${widget.builtarea ?? '1450'} Sq Ft"),
            _buildFeatureItem(Icons.directions_car_outlined, "${widget.parkingValue ?? '2'} Parking"),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String value) {
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.black87, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationPreviewCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Location Preview",
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                SizedBox(
                  height: 180,
                  width: double.infinity,
                  child: widget.location != null
                      ? GoogleMap(
                          initialCameraPosition: CameraPosition(
                            target: widget.location!,
                            zoom: 15,
                          ),
                          markers: {
                            Marker(
                              markerId: const MarkerId("selected_loc"),
                              position: widget.location!,
                            ),
                          },
                          zoomControlsEnabled: false,
                          scrollGesturesEnabled: false,
                          zoomGesturesEnabled: false,
                          rotateGesturesEnabled: false,
                          tiltGesturesEnabled: false,
                          myLocationButtonEnabled: false,
                        )
                      : Image.network(
                          "https://images.unsplash.com/photo-1524661135-423995f22d0b?q=80&w=2074&auto=format&fit=crop",
                          fit: BoxFit.cover,
                        ),
                ),
                Positioned.fill(
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Colors.black,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.location_on,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 12,
                  left: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.locationName != null && widget.locationName!.isNotEmpty
                                    ? widget.locationName!
                                    : "Location Not Added",
                                style: GoogleFonts.outfit(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: Colors.black87,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: Colors.black,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.navigation_outlined,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPropertyDescription() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Property Description",
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 10),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 300),
            firstCurve: Curves.easeInOut,
            secondCurve: Curves.easeInOut,
            crossFadeState: isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            firstChild: Text(
              widget.description ?? "No description provided for this premium property. Located in a luxurious area offering breathtaking views and elite neighborhood, perfect for a modern lifestyle.",
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.outfit(
                color: Colors.black54,
                height: 1.6,
                fontSize: 14,
              ),
            ),
            secondChild: Text(
              widget.description ?? "No description provided for this premium property. Located in a luxurious area offering breathtaking views and elite neighborhood, perfect for a modern lifestyle.",
              style: GoogleFonts.outfit(
                color: Colors.black54,
                height: 1.6,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: () => setState(() => isExpanded = !isExpanded),
            child: Text(
              isExpanded ? "Read Less" : "Read More",
              style: GoogleFonts.outfit(
                color: Colors.black87,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }



  Widget _buildPropertySpecifications() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Property Specifications",
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey[100]!),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                _buildSpecRow("Property Type", widget.propertyType ?? "Independent House"),
                const Divider(height: 24, thickness: 0.8),
                _buildSpecRow("Listing Type", widget.listingType ?? "Resale"),
                const Divider(height: 24, thickness: 0.8),
                _buildSpecRow("Furnishing", widget.furnishingValue ?? "Semi-Furnished"),
                const Divider(height: 24, thickness: 0.8),
                _buildSpecRow("Floors", widget.floor ?? "G + 2 Floors"),
                const Divider(height: 24, thickness: 0.8),
                _buildSpecRow("Age of Property", widget.propertyage ?? "2–5 Years"),
                const Divider(height: 24, thickness: 0.8),
                _buildSpecRow("Possession", widget.possession ?? "Immediate"),
                const Divider(height: 24, thickness: 0.8),
                _buildSpecRow("Facing", widget.facingValue ?? "East Facing"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.outfit(
            fontSize: 14,
            color: Colors.black54,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.outfit(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomStickyButton() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton.icon(
            onPressed: isLoading ? null : saveProperty,
            icon: isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : const Icon(Icons.cloud_upload_outlined, color: Colors.white),
            label: Text(
              isLoading ? "POSTING..." : "Post Property",
              style: GoogleFonts.outfit(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              elevation: 0,
            ),
          ),
        ),
      ),
    );
  }
}
