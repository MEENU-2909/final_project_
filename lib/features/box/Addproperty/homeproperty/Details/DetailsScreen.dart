import 'package:final_project_/features/box/Addproperty/homeproperty/photose/presentaction/ui/PhotosScreen.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
const Color darkNavy = Color(0xFF07152B);
class DetailsScreen extends StatelessWidget {
  final String propertyType;
  final String listingType;
  final String price;
  final String propertyTitle;
  final String bathroom;
  final String bedroom;
  final String floor;
  final String builtarea;
  final String landarea;
  final String? parkingValue;
  final String? furnishingValue;
  final String? facingValue;
  final LatLng? location;
  final String? locationName;
  final String? description;
  final String? possession;
  final String? propertyage;

  const DetailsScreen({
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
    this.parkingValue,
    this.furnishingValue,
    this.facingValue,
    this.location,
    this.locationName,
    this.description,
    this.possession,
    this.propertyage,
  });

  @override
  Widget build(BuildContext context) {
    return AddPropertyDetailsScreen(
      propertyType: propertyType,
      listingType: listingType,
      price: price,
      propertyTitle: propertyTitle,
      bathroom: bathroom,
      bedroom: bedroom,
      floor: floor,
      builtarea: builtarea,
      landarea: landarea,
      parkingValue: parkingValue,
      furnishingValue: furnishingValue,
      facingValue: facingValue,
      location: location,
      locationName: locationName,
      description: description,
      possession: possession,
      propertyage: propertyage,
    );
  }
}

class AddPropertyDetailsScreen extends StatelessWidget {
  final descriptionController = TextEditingController();

  final String propertyType;
  final String listingType;
  final String price;
  final String propertyTitle;
  final String bathroom;
  final String bedroom;
  final String floor;
  final String builtarea;
  final String landarea;
  final String? parkingValue;
  final String? furnishingValue;
  final String? facingValue;
  final LatLng? location;
  final String? locationName;
  final String? description;
  final String? possession;
  final String? propertyage;

  AddPropertyDetailsScreen({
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
    this.parkingValue,
    this.furnishingValue,
    this.facingValue,
    this.location,
    this.locationName,
    this.description,
    this.possession,
    this.propertyage,
  }) {
    descriptionController.text = description ?? "";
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
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            /// STEP INDICATOR
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                stepCircle("Basic", true),
                stepLine(),
                stepCircle("Location", true),
                stepLine(),
                stepCircle("Details", true),
                stepLine(),
                stepCircle("Photos", false),
              ],
            ),

            /// LISTING INFO
            const SizedBox(height: 20),

            sectionCard(
              title: "Listing Information",
              child: Column(
                children: [
                  rowFields([
                    textField("Property Type", propertyType),
                    textField("Listing Type", listingType),
                  ]),
                ],
              ),
            ),

            /// PROPERTY DETAILS
            sectionCard(
              title: "Property Details",
              child: Column(
                children: [
                  rowFields([
                    dropdownField("Bedrooms", bedroom),
                    dropdownField("Bathrooms", bathroom),
                    dropdownField("Floor No", floor),
                  ]),
                  rowFields([
                    dropdownField(
                      "Furnishing",
                      furnishingValue ?? "Not Selected",
                    ),
                    dropdownField(
                      "Car Parking",
                      parkingValue ?? "Not Selected",
                    ),
                    dropdownField("Facing", facingValue ?? "Not Selected"),
                  ]),
                ],
              ),
            ),

            /// SIZE & AREA
            sectionCard(
              title: "Size & Area",
              child: Column(
                children: [
                  rowFields([
                    textField("Built-up Area", builtarea, suffix: "Sq Ft"),
                    textField("Land Area", landarea, suffix: "Sq Ft"),
                  ]),
                ],
              ),
            ),

            /// PRICE DETAILS
            sectionCard(
              title: "Price Details",
              child: Column(
                children: [
                  rowFields([
                    textField("Price", price, prefix: "₹"),
                    textField("Title", propertyTitle),
                  ]),
                ],
              ),
            ),

            /// LOCATION DETAILS
            if (location != null)
              sectionCard(
                title: "Location on Map",
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 200,
                      width: double.infinity,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: GoogleMap(
                          initialCameraPosition: CameraPosition(
                            target: location!,
                            zoom: 15,
                          ),
                          markers: {
                            Marker(
                              markerId: const MarkerId("selected_location"),
                              position: location!,
                            ),
                          },
                          zoomControlsEnabled: false,
                          myLocationButtonEnabled: false,
                          scrollGesturesEnabled: false,
                          zoomGesturesEnabled: false,
                          rotateGesturesEnabled: false,
                          tiltGesturesEnabled: false,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 16,
                          color: Colors.blue,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          "Lat: ${location!.latitude.toStringAsFixed(4)}, Lng: ${location!.longitude.toStringAsFixed(4)}",
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

            /// ADDITIONAL DETAILS
            sectionCard(
              title: "Additional Details",
              child: Column(
                children: [
                  multiLineField(
                    "Property Description",
                    controller: descriptionController,
                  ),

                ],
              ),
            ),

            const SizedBox(height: 20),

            /// BUTTON
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF07152B),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => AddPropertyPhotosScreen(
                            propertyType: propertyType,
                            listingType: listingType,
                            price: price,
                            propertyTitle: propertyTitle,
                            bathroom: bathroom,
                            bedroom: bedroom,
                            floor: floor,
                            builtarea: builtarea,
                            landarea: landarea,
                            parkingValue: parkingValue,
                            furnishingValue: furnishingValue,
                            facingValue: facingValue,
                            location: location,
                            locationName: locationName,
                            description: descriptionController.text,
                            possession: possession,
                            propertyage: propertyage,
                          ),
                    ),
                  );
                },
                child: const Text(
                  "Next: Photos →",
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ---------- WIDGETS ----------

  Widget sectionCard({required String title, required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget rowFields(List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children:
            children
                .map(
                  (e) => Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: e,
                    ),
                  ),
                )
                .toList(),
      ),
    );
  }

  Widget dropdownField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 5),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: boxDecoration(),
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }

  Widget textField(
    String label,
    String value, {
    String? hint,
    String? prefix,
    String? suffix,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 5),
        Container(
          decoration: boxDecoration(),
          child: TextField(
            controller: TextEditingController(text: value),
            readOnly: true,
            decoration: InputDecoration(
              hintText: hint,
              border: InputBorder.none,
              prefixText: prefix != null ? "$prefix " : null,
              suffixText: suffix,
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
        ),
      ],
    );
  }

  Widget multiLineField(String label, {TextEditingController? controller}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),

        const SizedBox(height: 5),

        Container(
          decoration: boxDecoration(),
          child: TextField(
            controller: controller,
            maxLines: 4,
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(12),
            ),
          ),
        ),
      ],
    );
  }

  BoxDecoration boxDecoration() {
    return BoxDecoration(
      border: Border.all(color: Colors.grey.shade300),
      borderRadius: BorderRadius.circular(8),
      color: Colors.white,
    );
  }

  Widget stepCircle(String title, bool active) {
    const Color primaryColor = Color(0xFF07152B);
    const Color inactiveColor = Color(0xFFD1D5DB);

    return Column(
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: active ? primaryColor : inactiveColor,
          child:
              active
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : const Text(
                    "",
                    style: TextStyle(color: Colors.white, fontSize: 10),
                  ),
        ),
        const SizedBox(height: 5),
        Text(title, style: const TextStyle(fontSize: 10)),
      ],
    );
  }

  Widget stepLine() {
    const Color primaryColor = Color(0xFF07152B);
    return Expanded(child: Container(height: 2, color: primaryColor));
  }
}
