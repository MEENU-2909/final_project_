import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

void main() {
  runApp(const LocationPage());
}

class LocationPage extends StatelessWidget {
  const LocationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AddPropertyLocationScreen(),
    );
  }
}

class AddPropertyLocationScreen extends StatefulWidget {
  @override
  State<AddPropertyLocationScreen> createState() =>
      _AddPropertyLocationScreenState();
}

class _AddPropertyLocationScreenState
    extends State<AddPropertyLocationScreen> {
  GoogleMapController? mapController;

  /// Default Location → Kochi
  LatLng selectedLocation = const LatLng(9.9477, 76.2538);

  Set<Marker> markers = {};

  String country = "India";
  String state = "Kerala";
  String city = "Kochi";
  String area = "Edappally";

  @override
  void initState() {
    super.initState();
    _setMarker(selectedLocation);
  }

  /// SET MARKER
  void _setMarker(LatLng position) {
    markers.clear();

    markers.add(
      Marker(
        markerId: const MarkerId("property"),
        position: position,
        draggable: true,
        onDragEnd: (newPosition) {
          setState(() {
            selectedLocation = newPosition;
          });
        },
      ),
    );
  }

  /// GET CURRENT LOCATION
  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    /// CHECK LOCATION SERVICE
    serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      _showMsg("Please enable location services");
      return;
    }

    /// CHECK PERMISSION
    permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      _showMsg("Location permission permanently denied");
      return;
    }

    /// GET POSITION
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    LatLng current = LatLng(
      position.latitude,
      position.longitude,
    );

    mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: current,
          zoom: 16,
        ),
      ),
    );

    setState(() {
      selectedLocation = current;
      _setMarker(current);
    });
  }

  /// SNACKBAR
  void _showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],

      /// APPBAR
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const Icon(
          Icons.arrow_back,
          color: Colors.black,
        ),
        title: const Text(
          "Add Property",
          style: TextStyle(color: Colors.black),
        ),
        actions: [
          TextButton(
            onPressed: () {},
            child: const Text("Save Draft"),
          ),
        ],
      ),

      /// BODY
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// MAIN CARD
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// LOCATION FIELD
                  _label("Property Location *"),

                  _textField(
                    "Enter address, locality, city or area",
                  ),

                  const SizedBox(height: 16),

                  /// COUNTRY + STATE
                  Row(
                    children: [
                      Expanded(
                        child: _dropdown(
                          "Country *",
                          country,
                        ),
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: _dropdown(
                          "State *",
                          state,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  /// CITY + AREA
                  Row(
                    children: [
                      Expanded(
                        child: _dropdown(
                          "City *",
                          city,
                        ),
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: _dropdown(
                          "Area *",
                          area,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  /// PINCODE + LANDMARK
                  Row(
                    children: [
                      Expanded(
                        child: _textField("Pincode *"),
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: _textField("Landmark"),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  /// MAP TITLE
                  _label("Property on Map *"),

                  const SizedBox(height: 10),

                  /// GOOGLE MAP
                  SizedBox(
                    height: 250,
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

                            /// TAP TO SELECT
                            onTap: (position) {
                              setState(() {
                                selectedLocation = position;
                                _setMarker(position);
                              });
                            },

                            myLocationEnabled: true,
                            myLocationButtonEnabled: false,
                            zoomControlsEnabled: false,
                          ),

                          /// SEARCH BOX
                          Positioned(
                            top: 10,
                            left: 10,
                            right: 70,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              height: 45,

                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius:
                                    BorderRadius.circular(30),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 5,
                                  ),
                                ],
                              ),

                              child: Row(
                                children: const [
                                  Icon(Icons.search),
                                  SizedBox(width: 8),
                                  Text("Search on Map"),
                                ],
                              ),
                            ),
                          ),

                          /// CURRENT LOCATION BUTTON
                          Positioned(
                            right: 10,
                            top: 10,
                            child: CircleAvatar(
                              backgroundColor: Colors.white,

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

                  const SizedBox(height: 12),

                  /// LAT LNG TEXT
                  Text(
                    "Lat: ${selectedLocation.latitude.toStringAsFixed(5)}"
                    "\nLng: ${selectedLocation.longitude.toStringAsFixed(5)}",
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),

                  const SizedBox(height: 12),

                  /// INFO BOX
                  Container(
                    padding: const EdgeInsets.all(12),

                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(10),
                    ),

                    child: Row(
                      children: [
                        const Icon(
                          Icons.info,
                          color: Colors.blue,
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: Text(
                            "Tap or drag marker to select exact property location",
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[800],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// NEXT BUTTON
            SizedBox(
              width: double.infinity,
              height: 55,

              child: ElevatedButton(
                onPressed: () {},

                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),

                child: const Text(
                  "Next : Details",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// LABEL
  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),

      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// TEXTFIELD
  Widget _textField(String hint) {
    return TextField(
      decoration: InputDecoration(
        hintText: hint,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  /// DROPDOWN
  Widget _dropdown(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        _label(label),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),

          decoration: BoxDecoration(
            border: Border.all(
              color: Colors.grey.shade400,
            ),

            borderRadius: BorderRadius.circular(10),
          ),

          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            underline: const SizedBox(),

            items: [value]
                .map(
                  (e) => DropdownMenuItem(
                    value: e,
                    child: Text(e),
                  ),
                )
                .toList(),

            onChanged: (val) {},
          ),
        ),
      ],
    );
  }
}