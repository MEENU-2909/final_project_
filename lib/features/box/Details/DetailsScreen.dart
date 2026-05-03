import 'package:final_project_/features/box/photose/presentaction/ui/PhotosScreen.dart';
import 'package:flutter/material.dart';



class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AddPropertyDetailsScreen(),
    );
  }
}

class AddPropertyDetailsScreen extends StatelessWidget {
  const AddPropertyDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const Icon(Icons.arrow_back, color: Colors.black),
        title: const Text(
          "Add Property",
          style: TextStyle(color: Colors.black),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              "Save Draft",
              style: TextStyle(color: Colors.blue),
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [

            /// STEP INDICATOR
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                stepCircle("Basic Info", true),
                stepLine(),
                stepCircle("Location", true),
                stepLine(),
                stepCircle("Details", true),
                stepLine(),
                stepCircle("Photos", false),
              ],
            ),

            const SizedBox(height: 20),

            /// PROPERTY DETAILS
            sectionCard(
              title: "Property Details",
              child: Column(
                children: [
                  rowFields([
                    dropdownField("Bedrooms", "3 BHK"),
                    dropdownField("Bathrooms", "2"),
                    dropdownField("Balconies", "2"),
                  ]),
                  rowFields([
                    dropdownField("Furnishing", "Semi Furnished"),
                    dropdownField("Car Parking", "1"),
                    dropdownField("Property Age", "5 - 10 Years"),
                  ]),
                  rowFields([
                    dropdownField("Property Status", "Ready to Move"),
                    dropdownField("Possession", "Immediately"),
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
                    textField("Built-up Area", "1250", suffix: "Sq Ft"),
                    textField("Carpet Area", "1050", suffix: "Sq Ft"),
                  ]),
                  rowFields([
                    textField("Land / Plot Area", "", hint: "e.g. 1500", suffix: "Sq Ft"),
                    textField("Plot Dimensions", "", hint: "e.g. 30 x 50", suffix: "Ft"),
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
                    textField("Price", "75,00,000", prefix: "₹"),
                    textField("Price (In Words)", "Seventy Five Lakh Only"),
                  ]),
                  rowFields([
                    dropdownField("Price Type", "Fixed"),
                    toggleField(),
                    textField("Maintenance", "", hint: "e.g. 2500", prefix: "₹"),
                  ]),
                ],
              ),
            ),

            /// ADDITIONAL DETAILS
            sectionCard(
              title: "Additional Details",
              child: Column(
                children: [
                  multiLineField("Property Description"),
                  const SizedBox(height: 10),
                  multiLineField("Nearby Places / Landmarks"),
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
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () {Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => AddPropertyPhotosScreen(),
                                      ),
                                    );},
                child: const Text(
                  "Next: Photos →",
                  style: TextStyle(fontSize: 16),
                ),
              ),
            )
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
          Text(title,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          child
        ],
      ),
    );
  }

  Widget rowFields(List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: children
            .map((e) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: e,
                  ),
                ))
            .toList(),
      ),
    );
  }

  Widget dropdownField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 5),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: boxDecoration(),
          child: DropdownButton(
            value: value,
            isExpanded: true,
            underline: const SizedBox(),
            items: [value]
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
            onChanged: (val) {},
          ),
        ),
      ],
    );
  }

  Widget textField(String label, String value,
      {String? hint, String? prefix, String? suffix}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 5),
        Container(
          decoration: boxDecoration(),
          child: TextField(
            controller: TextEditingController(text: value),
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

  Widget multiLineField(String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 5),
        Container(
          decoration: boxDecoration(),
          child: const TextField(
            maxLines: 4,
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(12),
            ),
          ),
        ),
      ],
    );
  }

  Widget toggleField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Negotiable"),
        const SizedBox(height: 5),
        Row(
          children: [
            Expanded(
              child: Container(
                height: 45,
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                    child: Text("Yes", style: TextStyle(color: Colors.white))),
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Container(
                height: 45,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(child: Text("No")),
              ),
            ),
          ],
        )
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
    return Column(
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: active ? Colors.blue : Colors.grey,
          child: active
              ? const Icon(Icons.check, size: 14, color: Colors.white)
              : const Text("4",
                  style: TextStyle(color: Colors.white, fontSize: 10)),
        ),
        const SizedBox(height: 5),
        Text(title, style: const TextStyle(fontSize: 10))
      ],
    );
  }

  Widget stepLine() {
    return Expanded(
      child: Container(height: 2, color: Colors.blue),
    );
  }
}