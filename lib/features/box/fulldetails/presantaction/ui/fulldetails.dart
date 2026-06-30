import 'package:final_project_/features/box/home/presentation/ui/home_screen.dart';
import 'package:final_project_/features/box/message/presentation/ui/message.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'dart:typed_data';

import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:final_project_/services/cloudinary_service.dart';
import 'dart:ui'; // For ImageFilter
import 'package:url_launcher/url_launcher.dart';

class Fulldetails extends StatefulWidget {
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
  final List<XFile>? images;
  final String? description;
  final String? possession;
  final String? propertyage;
  final String? ownerId;
  final String? ownerName;
  final String? ownerImage;
  final List<String>? networkImages;
  final String? locationName;
  final String? ownerPhone;

  const Fulldetails({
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
    this.images,
    this.description,
    this.possession,
    this.propertyage,
    this.ownerId,
    this.ownerName,
    this.ownerImage,
    this.networkImages,
    this.locationName,
    this.ownerPhone,
  });

  @override
  State<Fulldetails> createState() => FulldetailsState();
}

class FulldetailsState extends State<Fulldetails> {
  bool isFavorite = false;
  bool isExpanded = false;
  bool isLoading = false;

  final databaseRef = FirebaseDatabase.instance.ref("properties");

  final Color bgColor = Colors.transparent;
  final Color navyColor = const Color(0xFF06142B);
  final Color blackTextColor = const Color(0xFF111111);
  final Color grayTextColor = const Color(0xFF7A7A7A);
  final Color goldColor = const Color(0xFFB08D57);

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

  Future<void> saveProperty() async {
    if (isLoading) return;
    setState(() {
      isLoading = true;
    });
    try {
      List<String> imageUrls = await uploadImages();
      String userId = FirebaseAuth.instance.currentUser?.uid ?? "";
      String propertyId = DateTime.now().millisecondsSinceEpoch.toString();

      String ownerPhone = "";
      if (userId.isNotEmpty) {
        final userSnap = await FirebaseDatabase.instance.ref().child('users').child(userId).child('phone').get();
        if (userSnap.exists && userSnap.value != null) {
          ownerPhone = userSnap.value.toString();
        }
      }

      await databaseRef.child(propertyId).set({
        "userId": userId,
        "ownerId": userId,
        "ownerName": FirebaseAuth.instance.currentUser?.displayName ?? "",
        "ownerImage": FirebaseAuth.instance.currentUser?.photoURL ?? "",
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
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Saved Successfully")));
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomeScreen()));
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
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      body: Container(
        decoration: const BoxDecoration(
          color: Colors.transparent,
        ),
        child: Stack(
          children: [
            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeroSection(),
                  _buildPropertyHeader(),
                  _buildPropertyStatsGrid(),
                  _buildOverviewSection(),
                  _buildDetailedSpecs(),
                  _buildLocationSection(),
                  const SizedBox(height: 120),
                ],
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildBottomActionBar(),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      leading: Padding(
        padding: const EdgeInsets.only(left: 16.0, top: 8, bottom: 8),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withOpacity(0.3)),
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
        ),
      ),
      title: Text(
        "Avenue Elite",
        style: GoogleFonts.inter(color: Colors.white,
          fontSize: 16,
          letterSpacing: 2.0,
          fontWeight: FontWeight.bold,
          shadows: [Shadow(color: Colors.black.withOpacity(0.5), blurRadius: 10)],
        ),
      ),
      actions: [
        _buildAppBarAction(
          icon: Icons.share_outlined,
          color: Colors.white,
          onTap: () {},
        ),
        const SizedBox(width: 12),
      ],
    );
  }

  Widget _buildAppBarAction({required IconData icon, required Color color, required VoidCallback onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withOpacity(0.3)),
            ),
            child: IconButton(icon: Icon(icon, color: color, size: 20), onPressed: onTap),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroSection() {
    return Column(
      children: [
        Stack(
          children: [
            FadeInDown(
              duration: const Duration(milliseconds: 400),
              child: SizedBox(
                height: 500,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (widget.images != null && widget.images!.isNotEmpty && !kIsWeb)
                      Image.file(File(widget.images![0].path), fit: BoxFit.cover)
                    else if (widget.networkImages != null && widget.networkImages!.isNotEmpty)
                      Image.network(widget.networkImages![0], fit: BoxFit.cover)
                    else
                      const Image(
                        image: NetworkImage("https://images.unsplash.com/photo-1613490493576-7fde63acd811?q=80&w=2071&auto=format&fit=crop"),
                        fit: BoxFit.cover,
                      ),
                    
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.5),
                            Colors.transparent,
                            bgColor.withOpacity(0.9),
                            bgColor,
                          ],
                          stops: const [0.0, 0.5, 0.85, 1.0],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            Positioned(
              bottom: 24,
              left: 0,
              right: 0,
              child: SizedBox(
                height: 80,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  children: [
                    if (widget.images != null && widget.images!.isNotEmpty)
                      ...widget.images!.take(5).map((img) => _buildGalleryItem(img.path)).toList()
                    else if (widget.networkImages != null && widget.networkImages!.isNotEmpty)
                      ...widget.networkImages!.take(5).map((imgUrl) => _buildGalleryItem(imgUrl)).toList()
                    else ...[
                      _buildGalleryItem("https://images.unsplash.com/photo-1600121848594-d8644e57abab?q=80&w=2070&auto=format&fit=crop"),
                      _buildGalleryItem("https://images.unsplash.com/photo-1600566753190-17f0bb2a6c3e?q=80&w=2070&auto=format&fit=crop"),
                      _buildGalleryItem("https://images.unsplash.com/photo-1584622650111-993a426fbf0a?q=80&w=2070&auto=format&fit=crop"),
                      _buildGalleryItem("https://images.unsplash.com/photo-1552321554-5fefe8c9ef14?q=80&w=1974&auto=format&fit=crop"),
                    ]
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGalleryItem(String path) {
    return Container(
      width: 110,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: path.startsWith('http')
            ? Image.network(path, fit: BoxFit.cover)
            : (kIsWeb
                ? FutureBuilder<Uint8List>(
                    future: XFile(path).readAsBytes(),
                    builder: (context, snapshot) {
                      if (snapshot.hasData) return Image.memory(snapshot.data!, fit: BoxFit.cover);
                      return const Center(child: CircularProgressIndicator());
                    },
                  )
                : Image.file(File(path), fit: BoxFit.cover)),
      ),
    );
  }

  Widget _buildPropertyHeader() {
    return FadeInUp(
      delay: const Duration(milliseconds: 200),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: navyColor.withOpacity(0.05),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: navyColor.withOpacity(0.1)),
              ),
              child: Text(
                (widget.listingType ?? "READY TO MOVE").toUpperCase(),
                style: GoogleFonts.inter(color: navyColor, fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w500),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.propertyTitle ?? "The Obsidian Sanctuary",
              style: GoogleFonts.inter(fontSize: 32, height: 1.2, fontWeight: FontWeight.bold, color: blackTextColor),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.location_on, color: goldColor, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.locationName ?? "Beverly Hills, Los Angeles, CA",
                    style: GoogleFonts.inter(color: grayTextColor, fontSize: 15, fontWeight: FontWeight.w400),
                  ),
                ),
                GestureDetector(
                  onTap: () {},
                  child: Text(
                    "View on Map",
                    style: GoogleFonts.inter(color: navyColor, fontSize: 14, fontWeight: FontWeight.w500, decoration: TextDecoration.underline),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              "₹${(widget.price ?? '4,250,000').replaceAll('₹', '').replaceAll('\$', '').trim()}",
              style: GoogleFonts.inter(fontSize: 36, fontWeight: FontWeight.w600, color: navyColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPropertyStatsGrid() {
    return FadeInUp(
      delay: const Duration(milliseconds: 300),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 16.0),
                    child: _buildGridStat(Icons.bed_outlined, "Bedrooms", widget.bedroom ?? "5"),
                  ),
                ),
                Container(height: 48, width: 1, color: Colors.grey.withOpacity(0.2)),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16.0),
                    child: _buildGridStat(Icons.bathtub_outlined, "Bathrooms", widget.bathroom ?? "6"),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Divider(color: Colors.grey.withOpacity(0.2), height: 1),
            ),
            Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 16.0),
                    child: _buildGridStat(Icons.square_foot_outlined, "Area", "${widget.builtarea?.replaceAll(RegExp(r'(sq\s*ft|sqft|sq\.ft)', caseSensitive: false), '').trim() ?? '8,500'} sq ft"),
                  ),
                ),
                Container(height: 48, width: 1, color: Colors.grey.withOpacity(0.2)),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16.0),
                    child: _buildGridStat(Icons.directions_car_outlined, "Parking", widget.parkingValue ?? "4 cars"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridStat(IconData icon, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: navyColor.withOpacity(0.05),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: navyColor, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label.toUpperCase(),
                style: GoogleFonts.inter(fontSize: 11, letterSpacing: 1.2, color: grayTextColor, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: blackTextColor),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOverviewSection() {
    return FadeInUp(
      delay: const Duration(milliseconds: 500),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Property Description",
              style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w600, color: blackTextColor),
            ),
            const SizedBox(height: 16),
            Text(
              widget.description ?? "An architectural masterpiece offering unparalleled luxury and sophistication. This property boasts panoramic views, exquisite finishes, and a serene atmosphere tailored for the elite.",
              maxLines: isExpanded ? 20 : 4,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(color: grayTextColor, height: 1.6, fontSize: 15, fontWeight: FontWeight.w400),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => setState(() => isExpanded = !isExpanded),
              child: Text(
                isExpanded ? "Read Less" : "Read More",
                style: GoogleFonts.inter(color: goldColor, fontWeight: FontWeight.w600, fontSize: 14, letterSpacing: 0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailedSpecs() {
    return FadeInUp(
      delay: const Duration(milliseconds: 600),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.6),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withOpacity(0.5)),
                boxShadow: [
                  BoxShadow(
                    color: navyColor.withOpacity(0.04),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Specifications",
                    style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w600, color: blackTextColor),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            _buildSpecRow("Type", widget.propertyType ?? "Villa"),
                            const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
                            _buildSpecRow("Furnishing", widget.furnishingValue ?? "Fully Furnished"),
                            const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
                            _buildSpecRow("Age", widget.propertyage ?? "New Construction"),
                            const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
                            _buildSpecRow("Listing", widget.listingType ?? "Sale"),
                          ],
                        ),
                      ),
                      Container(width: 1, height: 200, color: Colors.grey.withOpacity(0.2), margin: const EdgeInsets.symmetric(horizontal: 24)),
                      Expanded(
                        child: Column(
                          children: [
                            _buildSpecRow("Floors", widget.floor ?? "2"),
                            const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
                            _buildSpecRow("Possession", widget.possession ?? "Immediate"),
                            const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
                            _buildSpecRow("Facing", widget.facingValue ?? "East"),
                            const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
                            _buildSpecRow("Title", "Clear Title"),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSpecRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: GoogleFonts.inter(
            fontSize: 10,
            letterSpacing: 1.0,
            color: grayTextColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: blackTextColor,
          ),
        ),
      ],
    );
  }

  Widget _buildLocationSection() {
    return FadeInUp(
      delay: const Duration(milliseconds: 700),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Location",
              style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w600, color: blackTextColor),
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Stack(
                children: [
                  SizedBox(
                    height: 220,
                    width: double.infinity,
                    child: GoogleMap(
                      initialCameraPosition: CameraPosition(
                        target: widget.location ?? const LatLng(34.0736, -118.4004),
                        zoom: 14,
                      ),
                      zoomControlsEnabled: false,
                      scrollGesturesEnabled: false,
                      mapType: MapType.normal,
                    ),
                  ),
                  Positioned.fill(
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: navyColor.withOpacity(0.9),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: navyColor.withOpacity(0.3),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.location_on, color: Colors.white, size: 24),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 16,
                    left: 16,
                    right: 16,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.85),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  widget.locationName ?? "Beverly Hills, CA",
                                  style: GoogleFonts.inter(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: blackTextColor,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: navyColor,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  "View in Maps",
                                  style: GoogleFonts.inter(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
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
            ),
          ],
        ),
      ),
    );
  }



  Future<void> makePhoneCall(String phoneNumber) async {
    final Uri uri = Uri.parse('tel:$phoneNumber');

    print("Calling: $phoneNumber");

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      print("Cannot launch dialer");
    }
  }

  Widget _buildBottomActionBar() {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.85),
            border: Border(top: BorderSide(color: Colors.grey.withOpacity(0.1))),
          ),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    print("Call button tapped");
                    print("ownerPhone: ${widget.ownerPhone}");
                    final String numberToCall = (widget.ownerPhone != null && widget.ownerPhone!.trim().isNotEmpty)
                        ? widget.ownerPhone!
                        : "9876543210";
                    print("Initiating call to: $numberToCall");
                    makePhoneCall(numberToCall);
                  },
                  child: Container(
                    height: 56,
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: navyColor, width: 1.5),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      "Call",
                      style: GoogleFonts.inter(
                        color: navyColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    print("Message button tapped");
                    print("ownerId: ${widget.ownerId}");
                    print("ownerName: ${widget.ownerName}");
                    print("ownerImage: ${widget.ownerImage}");

                    final String finalOwnerId = widget.ownerId?.trim() ?? "";

                    if (finalOwnerId.isNotEmpty) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => MessagesScreen(
                            activeChatIndex: 1,
                            receiverId: finalOwnerId,
                            receiverName: widget.ownerName?.isNotEmpty == true ? widget.ownerName! : "Owner",
                            receiverImage: widget.ownerImage ?? "",
                          ),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Owner information is missing. Cannot start chat."),
                          backgroundColor: Colors.redAccent,
                        ),
                      );
                    }
                  },
                  child: Container(
                    height: 56,
                    decoration: BoxDecoration(
                      color: navyColor,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: navyColor.withOpacity(0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      "Message",
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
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

