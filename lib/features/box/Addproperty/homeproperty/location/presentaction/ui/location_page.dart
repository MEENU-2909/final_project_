import 'package:final_project_/features/box/Addproperty/homeproperty/Details/DetailsScreen.dart';
import 'package:final_project_/features/box/Addproperty/homeproperty/add/presentaction/ui/add.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geocoding/geocoding.dart';
import 'package:google_fonts/google_fonts.dart';

class LocationPage extends StatelessWidget {
  final String price;
  final String propertyTitle;
  final String bathroom;
  final String bedroom;
  final String floor;
  final String builtarea;
  final String landarea;
  final String? parking;
  final String? furnishing;
  final String? facing;
  final String propertyType;
  final String listingType;
  final String? possession;
  final String? propertyage;

  const LocationPage({
    super.key,
    required this.propertyType,
    required this.listingType,
    required this.price,
    required this.propertyTitle,
    required this.bathroom,
    required this.bedroom,
    required this.floor,
    required this.builtarea,
    required this.landarea,
    this.parking,
    this.furnishing,
    this.facing,
    this.possession,
    this.propertyage,
  });

  @override
  Widget build(BuildContext context) {
    return AddPropertyLocationScreen(
      propertyType: propertyType,
      listingType: listingType,
      price: price,
      propertyTitle: propertyTitle,
      bathroom: bathroom,
      bedroom: bedroom,
      floor: floor,
      builtarea: builtarea,
      landarea: landarea,
      parking: parking,
      furnishing: furnishing,
      facing: facing,
      possession: possession,
      propertyage: propertyage,
    );
  }
}

class AddPropertyLocationScreen extends StatefulWidget {
  final String price;
  final String propertyTitle;
  final String bathroom;
  final String bedroom;
  final String floor;
  final String builtarea;
  final String landarea;
  final String? parking;
  final String? furnishing;
  final String? facing;
  final String propertyType;
  final String listingType;
  final String? possession;
  final String? propertyage;

  const AddPropertyLocationScreen({
    super.key,
    required this.propertyType,
    required this.listingType,
    required this.price,
    required this.propertyTitle,
    required this.bathroom,
    required this.bedroom,
    required this.floor,
    required this.builtarea,
    required this.landarea,
    this.parking,
    this.furnishing,
    this.facing,
    this.possession,
    this.propertyage,
  });

  @override
  State<AddPropertyLocationScreen> createState() =>
      _AddPropertyLocationScreenState();
}

class _AddPropertyLocationScreenState extends State<AddPropertyLocationScreen> {
  GoogleMapController? mapController;

  LatLng selectedLocation = const LatLng(9.9477, 76.2538);
  Set<Marker> markers = {};

  final TextEditingController searchController = TextEditingController();
  final TextEditingController locationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _setMarker(selectedLocation);
  }

  /// REVERSE GEOCODE
  Future<void> _reverseGeocode(LatLng position) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final List<String> parts = [];
        if (place.subLocality != null && place.subLocality!.isNotEmpty) {
          parts.add(place.subLocality!);
        }
        if (place.locality != null && place.locality!.isNotEmpty) {
          if (!parts.contains(place.locality)) {
            parts.add(place.locality!);
          }
        }
        if (place.administrativeArea != null && place.administrativeArea!.isNotEmpty) {
          if (!parts.contains(place.administrativeArea)) {
            parts.add(place.administrativeArea!);
          }
        }
        final address = parts.isNotEmpty ? parts.join(", ") : "";
        setState(() {
          locationController.text = address;
        });
      }
    } catch (e) {
      debugPrint("REVERSE GEOCODE ERROR: $e");
    }
  }

  /// SET MARKER
  void _setMarker(LatLng position) {
    setState(() {
      selectedLocation = position;
      markers = {
        Marker(
          markerId: const MarkerId("property"),
          position: position,
          draggable: true,
          onDragEnd: (newPosition) {
            _setMarker(newPosition);
          },
        ),
      };
    });
    _reverseGeocode(position);
  }

  /// SEARCH PLACE
  Future<void> _searchPlace() async {
    final place = searchController.text.trim();

    if (place.isEmpty) {
      print("Enter a place name");
      return;
    }

    try {
      final url =
          "https://maps.googleapis.com/maps/api/place/textsearch/json?query=$place&key=YOUR_API_KEY";

      final response = await http.get(Uri.parse(url));

      if (response.statusCode != 200) {
        print("HTTP Error: ${response.statusCode}");
        return;
      }

      final data = jsonDecode(response.body);

      print(data);

      if (data == null) {
        print("No data received");
        return;
      }

      if (data['results'] == null || data['results'].isEmpty) {
        print("No places found");
        return;
      }

      final result = data['results'][0];

      if (result['geometry'] == null ||
          result['geometry']['location'] == null) {
        print("Location not available");
        return;
      }

      final location = result['geometry']['location'];

      final lat = location['lat'];
      final lng = location['lng'];

      print("Latitude: $lat");
      print("Longitude: $lng");

      final newPos = LatLng(lat, lng);
      mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(newPos, 14),
      );

      _setMarker(newPos);
    } catch (e) {
      print("SEARCH ERROR: $e");
    }
  }

  /// GET CURRENT LOCATION
  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      _showMsg("Enable location services");
      return;
    }

    permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      _showMsg("Permission denied permanently");
      return;
    }

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    LatLng current = LatLng(position.latitude, position.longitude);

    mapController?.animateCamera(CameraUpdate.newLatLngZoom(current, 16));

    _setMarker(current);
  }

  /// SNACKBAR
  void _showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back, color: Colors.black),
        ),
        title: const Text(
          "Add Property",
          style: TextStyle(color: Colors.black),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Premium Horizontal Stepper
                _buildMultiStepIndicator(),
                const SizedBox(height: 24),

                const Text("Property on Map *"),

                const SizedBox(height: 10),

                /// MAP
                SizedBox(
                  height: 300,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Stack(
                      children: [
                        GoogleMap(
                          initialCameraPosition: CameraPosition(
                            target: selectedLocation,
                            zoom: 14,
                          ),
                          onMapCreated: (controller) {
                            mapController = controller;
                          },
                          markers: markers,
                          onTap: (position) {
                            _setMarker(position);
                          },
                          myLocationEnabled: true,
                          zoomControlsEnabled: true,
                        ),

                        /// SEARCH BAR
                        Positioned(
                          top: 10,
                          left: 10,
                          right: 70,
                          child: Container(
                            height: 45,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: const [
                                BoxShadow(color: Colors.black12, blurRadius: 5),
                              ],
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.search),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextField(
                                    controller: searchController,
                                    decoration: const InputDecoration(
                                      hintText: "Search place...",
                                      border: InputBorder.none,
                                    ),
                                    onSubmitted: (_) async {
                                      await _searchPlace();
                                    },
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.search),
                                  onPressed: () async {
                                    await _searchPlace();
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),

                        /// CURRENT LOCATION BUTTON
                        Positioned(
                          top: 10,
                          right: 10,
                          child: CircleAvatar(
                            backgroundColor: Colors.transparent,
                            child: IconButton(
                              icon: const Icon(
                                Icons.my_location,
                                color: Colors.blue,
                              ),
                              onPressed: _getCurrentLocation,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                const Text(
                  "Property Location *",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF07152B),
                  ),
                ),

                const SizedBox(height: 8),

                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextFormField(
                    controller: locationController,
                    decoration: InputDecoration(
                      hintText: "e.g. Kakkanad, Kochi, Kerala",
                      prefixIcon: const Icon(
                        Icons.location_on,
                        color: Color(0xFF07152B),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: Color(0xFF07152B), width: 1.5),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                Text(
                  "Lat: ${selectedLocation.latitude}\nLng: ${selectedLocation.longitude}",
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),

                const SizedBox(height: 20),

                // ✅ CONFIRM BUTTON
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      final address = locationController.text.trim();
                      if (address.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Property Location is required"),
                            backgroundColor: Color.fromARGB(255, 22, 22, 22),
                          ),
                        );
                        return;
                      }
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => DetailsScreen(
                                propertyType: widget.propertyType,
                                listingType: widget.listingType,
                                price: widget.price,
                                propertyTitle: widget.propertyTitle,
                                bathroom: widget.bathroom,
                                bedroom: widget.bedroom,
                                floor: widget.floor,
                                builtarea: widget.builtarea,
                                landarea: widget.landarea,
                                parkingValue: widget.parking,
                                furnishingValue: widget.furnishing,
                                facingValue: widget.facing,
                                location: selectedLocation,
                                locationName: address,
                                possession: widget.possession,
                                propertyage: widget.propertyage,
                              ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF07152B),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      "Next: Details →",
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMultiStepIndicator() {
    final steps = ["Basic", "Location", "Details", "Photos"];
    final currentStep = 1; // 0-indexed for Location page
    
    List<Widget> circleRow = [];
    List<Widget> textRow = [];
    
    const Color _navyBlue = Color(0xFF07152B);

    for (int i = 0; i < steps.length; i++) {
      final isCompleted = i < currentStep;
      final isActive = i == currentStep;
      
      Widget circleContent;
      Color circleColor;
      Color labelColor = (isActive || isCompleted) ? _navyBlue : Colors.grey.shade400;
      
      if (isCompleted) {
        circleColor = _navyBlue;
        circleContent = const Icon(Icons.check, size: 20, color: Colors.white);
      } else if (isActive) {
        circleColor = _navyBlue;
        circleContent = Text(
          (i + 1).toString(),
          style: GoogleFonts.inter(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        );
      } else {
        circleColor = const Color(0xFFEAEAEA);
        circleContent = Text(
          (i + 1).toString(),
          style: GoogleFonts.inter(
            color: Colors.grey.shade600,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        );
      }

      circleRow.add(
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: isActive || isCompleted ? 38 : 32,
          height: isActive || isCompleted ? 38 : 32,
          decoration: BoxDecoration(
            color: circleColor,
            shape: BoxShape.circle,
            boxShadow: isActive ? [
              BoxShadow(
                color: _navyBlue.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
            ] : null,
          ),
          alignment: Alignment.center,
          child: circleContent,
        ),
      );

      textRow.add(
        SizedBox(
          width: 58,
          child: Text(
            steps[i].toUpperCase(),
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
              color: labelColor,
              letterSpacing: 1.5,
            ),
          ),
        )
      );

      if (i < steps.length - 1) {
        circleRow.add(
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              height: 2,
              color: i < currentStep ? _navyBlue : const Color(0xFFEAEAEA),
            ),
          ),
        );
        textRow.add(
          const Expanded(child: SizedBox()),
        );
      }
    }

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: circleRow,
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: textRow,
        ),
      ],
    );
  }
}
