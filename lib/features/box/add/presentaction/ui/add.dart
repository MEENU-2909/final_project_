import 'package:flutter/material.dart';
import 'package:final_project_/features/box/location/presentaction/ui/location_page.dart';

class AddPropertyScreen extends StatefulWidget {
  const AddPropertyScreen({super.key});

  @override
  State<AddPropertyScreen> createState() => _AddPropertyScreenState();
}

class _AddPropertyScreenState extends State<AddPropertyScreen> {
  int selectedPropertyType = 0;
  int selectedListingType = 0;

  final TextEditingController priceController = TextEditingController();
  final TextEditingController propertyTitleController =
      TextEditingController();
  final TextEditingController bathroomController = TextEditingController();
  final TextEditingController bedroomController = TextEditingController();
  final TextEditingController floorController = TextEditingController();
  final TextEditingController builtareacontroller = TextEditingController();
  final TextEditingController landareacontroller = TextEditingController();

  String? parkingValue;
  String? furnishingValue;
  String? facingValue;

  @override
  void dispose() {
    priceController.dispose();
    propertyTitleController.dispose();
    bathroomController.dispose();
    bedroomController.dispose();
    floorController.dispose();
    builtareacontroller.dispose();
    landareacontroller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,

        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back_ios,
            color: Colors.black,
          ),
        ),

        title: const Text(
          "Add Property",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),

        actions: [
          TextButton(
            onPressed: () {},
            child: const Text(
              "Save Draft",
              style: TextStyle(color: Colors.blue),
            ),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(15),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// STEP INDICATOR
            Row(
              children: [
                stepCircle("1", true),
                stepLine(),
                stepCircle("2", false),
                stepLine(),
                stepCircle("3", false),
                stepLine(),
                stepCircle("4", false),
              ],
            ),

            const SizedBox(height: 10),

            const Text(
              "Basic Info",
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),

            const SizedBox(height: 25),

            /// PROPERTY TYPE
            const Text(
              "Property Type",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 15),

            Row(
              children: [

                Expanded(
                  child: propertyCard(
                    title: "House",
                    subtitle: "Villa",
                    imagePath: "assets/image/icon-home.jpg",
                    index: 0,
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: propertyCard(
                    title: "Apartment",
                    subtitle: "Flats",
                    imagePath: "assets/image/download (1).webp",
                    index: 1,
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: propertyCard(
                    title: "Plot",
                    subtitle: "Land",
                    imagePath: "assets/image/Screenshot .png",
                    index: 2,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            /// LISTING TYPE
            const Text(
              "Listing Type",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 15),

            Row(
              children: [

                Expanded(
                  child: listingButton("For Sale", 0),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: listingButton("For Rent", 1),
                ),
              ],
            ),

            const SizedBox(height: 25),

            /// PROPERTY TITLE
            customTextField(
              controller: propertyTitleController,
              label: "Property Title",
              icon: Icons.home_work_outlined,
            ),

            const SizedBox(height: 20),

            /// PRICE
            customTextField(
              controller: priceController,
              label: "Price",
              icon: Icons.currency_rupee,
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 20),

            /// BEDROOM
            customTextField(
              controller: bedroomController,
              label: "Bedrooms",
              icon: Icons.bed_outlined,
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 20),

            /// BATHROOM
            customTextField(
              controller: bathroomController,
              label: "Bathrooms",
              icon: Icons.bathroom_outlined,
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 20),

            /// FLOOR
            customTextField(
              controller: floorController,
              label: "Floor No",
              icon: Icons.apartment,
              keyboardType: TextInputType.number,
            ),

            const SizedBox(height: 20),

            furnishingDropdown(),

            const SizedBox(height: 20),

            parkingDropdown(),

            const SizedBox(height: 20),

            facingDropdown(),

            const SizedBox(height: 20),

            Row(
              children: [

                Expanded(
                  child: customTextField(
                    controller:builtareacontroller,
                    label: "Built-up Area",
                    icon: Icons.square_foot,
                    keyboardType: TextInputType.number,
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: customTextField(
                    controller: landareacontroller,
                    label: "Land Area",
                    icon: Icons.landscape_outlined,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 35),

            /// NEXT BUTTON
            SizedBox(
              width: double.infinity,
              height: 55,

              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),

                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => LocationPage(),
                    ),
                  );
                },

                child: const Text(
                  "Next : Location",
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
//.............................................................
  /// STEP CIRCLE
  Widget stepCircle(String text, bool active) {
    return CircleAvatar(
      radius: 16,
      backgroundColor:
          active ? Colors.blue : Colors.grey.shade300,

      child: Text(
        text,
        style: TextStyle(
          color: active ? Colors.white : Colors.black,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  /// STEP LINE
  Widget stepLine() {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 5),
        height: 2,
        color: Colors.grey.shade300,
      ),
    );
  }

  /// PROPERTY CARD
  Widget propertyCard({
    required String title,
    required String subtitle,
    required String imagePath,
    required int index,
  }) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedPropertyType = index;
        });
      },

      child: Container(
        padding: const EdgeInsets.all(10),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius: BorderRadius.circular(15),

          border: Border.all(
            color: selectedPropertyType == index
                ? Colors.blue
                : Colors.grey.shade300,
            width: 2,
          ),
        ),

        child: Column(
          children: [

            Image.asset(
              imagePath,
              height: 45,
              width: 45,
              fit: BoxFit.cover,
            ),

            const SizedBox(height: 8),

            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 3),

            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// LISTING BUTTON
  Widget listingButton(String text, int index) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedListingType = index;
        });
      },

      child: Container(
        height: 50,

        alignment: Alignment.center,

        decoration: BoxDecoration(
          color: selectedListingType == index
              ? Colors.blue
              : Colors.white,

          borderRadius: BorderRadius.circular(12),

          border: Border.all(
            color: Colors.blue,
          ),
        ),

        child: Text(
          text,
          style: TextStyle(
            color: selectedListingType == index
                ? Colors.white
                : Colors.blue,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  /// CUSTOM TEXTFIELD
  Widget customTextField({
    TextEditingController? controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,

      decoration: InputDecoration(
        prefixIcon: Icon(icon),

        labelText: label,

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),

          borderSide: BorderSide(
            color: Colors.grey.shade300,
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),

          borderSide: const BorderSide(
            color: Colors.blue,
            width: 2,
          ),
        ),
      ),
    );
  }

  /// PARKING DROPDOWN
  Widget parkingDropdown() {
    return DropdownButtonFormField<String>(
      value: parkingValue,

      items: ["0", "1", "2", "3+"]
          .map(
            (e) => DropdownMenuItem(
              value: e,
              child: Text(e),
            ),
          )
          .toList(),

      onChanged: (value) {
        setState(() {
          parkingValue = value;
        });
      },

      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.local_parking),

        labelText: "Car Parking",

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          
          borderSide: BorderSide(
            color: Colors.grey.shade300,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),

          borderSide: const BorderSide(
            color: Colors.blue,
            width: 2,
          ),
        ),
        
      ),
    );
  }

  /// FURNISHING
  Widget furnishingDropdown() {
    return DropdownButtonFormField<String>(
      value: furnishingValue,

      items: [
        "Furnished",
        "Semi-Furnished",
        "Unfurnished"
      ]
          .map(
            (e) => DropdownMenuItem(
              value: e,
              child: Text(e),
            ),
          )
          .toList(),

      onChanged: (value) {
        setState(() {
          furnishingValue = value;
        });
      },

      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.chair_outlined),

        labelText: "Furnishing",

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),

        borderSide: BorderSide(
            color: Colors.grey.shade300,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),

          borderSide: const BorderSide(
            color: Colors.blue,
            width: 2,
          ),
        ),
      ),
    );
  }

  /// FACING
  Widget facingDropdown() {
    return DropdownButtonFormField<String>(
      value: facingValue,

      items: [
        "East",
        "West",
        "North",
        "South",
        "North-East",
        "North-West",
        "South-East",
        "South-West",
      ]
          .map(
            (e) => DropdownMenuItem(
              value: e,
              child: Text(e),
            ),
          )
          .toList(),

      onChanged: (value) {
        setState(() {
          facingValue = value;
        });
      },

      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.explore_outlined),

        labelText: "Facing",

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(
            color: Colors.grey.shade300,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),

          borderSide: const BorderSide(
            color: Colors.blue,
            width: 2,
          ),
        ),
      ),
    );
  }
}