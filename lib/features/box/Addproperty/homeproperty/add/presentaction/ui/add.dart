import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:final_project_/features/box/Addproperty/homeproperty/location/presentaction/ui/location_page.dart';

class AddhomePropertyScreen extends StatefulWidget {
  final String propertyType;
  const AddhomePropertyScreen({super.key, required this.propertyType});

  @override
  State<AddhomePropertyScreen> createState() => _AddhomePropertyScreenState();
}

class _AddhomePropertyScreenState extends State<AddhomePropertyScreen> {
  int selectedListingType = 0;

  final TextEditingController priceController = TextEditingController();
  final TextEditingController propertyTitleController = TextEditingController();
  final TextEditingController builtareacontroller = TextEditingController();
  final TextEditingController landareacontroller = TextEditingController();
  final TextEditingController possessionController = TextEditingController();

  // Numeric stepper states replacing old text controllers
  int _bedrooms = 3;
  int _bathrooms = 2;
  int _floorNo = 4;
  int _propertyAge = 2;
  int _parkingCount = 1;

  String? furnishingValue = "Fully Furnished";
  String? facingValue = "North Facing";
  String propertyType = "House";

  final Color _bgIvory = const Color(0xFFF8F7F5);
  final Color _navyBlue = const Color(0xFF07152B);
  final Color _goldAccent = const Color(0xFFB08D57);

  final List<String> _furnishingOptions = [
    "Fully Furnished",
    "Semi-Furnished",
    "Unfurnished",
  ];

  @override
  void dispose() {
    priceController.dispose();
    propertyTitleController.dispose();
    builtareacontroller.dispose();
    landareacontroller.dispose();
    possessionController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    propertyType = widget.propertyType;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgIvory,
      appBar: AppBar(
        backgroundColor: _bgIvory,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back, color: _navyBlue, size: 24),
        ),
        title: Text(
          "Avenue Elite",
          style: GoogleFonts.playfairDisplay(
            color: _navyBlue,
            fontWeight: FontWeight.w600,
            fontStyle: FontStyle.italic,
            fontSize: 22,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16.0),
            child: CircleAvatar(
              radius: 18,
              backgroundImage: NetworkImage(
                'https://images.unsplash.com/photo-1534528741775-53994a69daeb?ixlib=rb-4.0.3&auto=format&fit=crop&w=200&q=80',
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: Colors.grey.withOpacity(0.2), height: 1.0),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Basic Information",
              style: GoogleFonts.playfairDisplay(
                fontWeight: FontWeight.w700,
                fontSize: 32,
                color: _navyBlue,
              ),
            ),
            const SizedBox(height: 24),
            _buildMultiStepIndicator(),
            const SizedBox(height: 32),
            Text(
              "LISTING INTENT",
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: _goldAccent,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 8),
            _buildListingTypeToggle(),
            const SizedBox(height: 32),
            _buildLuxuryTextField(
              controller: propertyTitleController,
              label: "Property Title",
              placeholder: "e.g. Minimalist Glass Villa in Beverly Hills",
            ),
            const SizedBox(height: 24),
            _buildLuxuryTextField(
              controller: priceController,
              label: "Price",
              placeholder: "0.00",
              keyboardType: TextInputType.number,
              prefix: Text(
                "₹",
                style: GoogleFonts.playfairDisplay(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              "Structural Details",
              style: GoogleFonts.playfairDisplay(
                fontWeight: FontWeight.w700,
                fontSize: 20,
                color: _navyBlue,
              ),
            ),
            const SizedBox(height: 16),
            Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildFeatureCard(
                        title: "Bedrooms",
                        icon: Icons.bed_outlined,
                        value: _bedrooms,
                        onDecrement: () => setState(() => _bedrooms = (_bedrooms > 1) ? _bedrooms - 1 : 1),
                        onIncrement: () => setState(() => _bedrooms++),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildFeatureCard(
                        title: "Bathrooms",
                        icon: Icons.bathtub_outlined,
                        value: _bathrooms,
                        onDecrement: () => setState(() => _bathrooms = (_bathrooms > 1) ? _bathrooms - 1 : 1),
                        onIncrement: () => setState(() => _bathrooms++),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildFeatureCard(
                        title: "Floor No",
                        icon: Icons.layers_outlined,
                        value: _floorNo,
                        onDecrement: () => setState(() => _floorNo = (_floorNo > 0) ? _floorNo - 1 : 0),
                        onIncrement: () => setState(() => _floorNo++),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildFeatureCard(
                        title: "Age (Years)",
                        icon: Icons.history_toggle_off_outlined,
                        value: _propertyAge,
                        onDecrement: () => setState(() => _propertyAge = (_propertyAge > 0) ? _propertyAge - 1 : 0),
                        onIncrement: () => setState(() => _propertyAge++),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 32),
            Text(
              "Furnishing",
              style: GoogleFonts.playfairDisplay(
                fontWeight: FontWeight.w700,
                fontSize: 20,
                color: _navyBlue,
              ),
            ),
            const SizedBox(height: 16),
            _buildFurnishingPills(),
            const SizedBox(height: 32),
            _buildFacingAndParkingCard(),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: _buildLuxuryTextField(
                    controller: builtareacontroller,
                    label: "Built-up Area",
                    placeholder: "2400",
                    keyboardType: TextInputType.number,
                    suffixText: "sq.ft",
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildLuxuryTextField(
                    controller: landareacontroller,
                    label: "Land Area",
                    placeholder: "3200",
                    keyboardType: TextInputType.number,
                    suffixText: "sq.ft",
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildLuxuryTextField(
              controller: possessionController,
              label: "Possession Status",
              placeholder: "Ready to move / Under construction",
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        color: _bgIvory,
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: SizedBox(
          width: double.infinity,
          height: 72,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _navyBlue,
              foregroundColor: Colors.white,
              elevation: 8,
              shadowColor: _navyBlue.withOpacity(0.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            onPressed: () {
              final listingTypes = ["For Sale", "For Rent"];
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) => LocationPage(
                        propertyType: propertyType,
                        listingType: listingTypes[selectedListingType],
                        price: priceController.text,
                        propertyTitle: propertyTitleController.text,
                        bathroom: _bathrooms.toString(),
                        bedroom: _bedrooms.toString(),
                        floor: _floorNo.toString(),
                        builtarea: builtareacontroller.text,
                        landarea: landareacontroller.text,
                        parking: _parkingCount.toString(),
                        furnishing: furnishingValue,
                        facing: facingValue,
                        possession: possessionController.text,
                        propertyage: _propertyAge.toString(),
                      ),
                ),
              );
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Next: Location",
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMultiStepIndicator() {
    final steps = ["Basic", "Location", "Details", "Photos"];
    final currentStep = 0; // 0-indexed

    List<Widget> circleRow = [];
    List<Widget> textRow = [];

    for (int i = 0; i < steps.length; i++) {
      final isCompleted = i < currentStep;
      final isActive = i == currentStep;

      Widget circleContent;
      Color circleColor;
      Color labelColor =
          (isActive || isCompleted) ? _navyBlue : Colors.grey.shade400;

      if (isCompleted) {
        circleColor = _goldAccent;
        circleContent = const Icon(Icons.check, size: 16, color: Colors.white);
      } else if (isActive) {
        circleColor = _navyBlue;
        circleContent = Text(
          (i + 1).toString(),
          style: GoogleFonts.inter(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        );
      } else {
        circleColor = Colors.grey.shade200;
        circleContent = Text(
          (i + 1).toString(),
          style: GoogleFonts.inter(
            color: Colors.grey.shade500,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        );
      }

      circleRow.add(
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: isActive ? 32 : 28,
          height: isActive ? 32 : 28,
          decoration: BoxDecoration(
            color: circleColor,
            shape: BoxShape.circle,
            boxShadow:
                isActive
                    ? [
                      BoxShadow(
                        color: _navyBlue.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ]
                    : null,
          ),
          alignment: Alignment.center,
          child: circleContent,
        ),
      );

      textRow.add(
        SizedBox(
          width: 50,
          child: Text(
            steps[i].toUpperCase(),
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
              color: labelColor,
              letterSpacing: 0.5,
            ),
          ),
        ),
      );

      if (i < steps.length - 1) {
        circleRow.add(
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 8),
              height: 2,
              color: i < currentStep ? _goldAccent : Colors.grey.shade200,
            ),
          ),
        );
        textRow.add(const Expanded(child: SizedBox()));
      }
    }

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: circleRow,
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: textRow,
        ),
      ],
    );
  }

  Widget _buildListingTypeToggle() {
    return Container(
      height: 52,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        children: [
          Expanded(child: _buildListingTypeBtn("For Sale", 0)),
          Expanded(child: _buildListingTypeBtn("For Rent", 1)),
        ],
      ),
    );
  }

  Widget _buildListingTypeBtn(String text, int index) {
    final bool isSelected = selectedListingType == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedListingType = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? _navyBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Text(
          text,
          style: GoogleFonts.inter(
            color: isSelected ? Colors.white : _navyBlue,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildLuxuryTextField({
    required TextEditingController controller,
    required String label,
    String? placeholder,
    TextInputType? keyboardType,
    Widget? prefix,
    String? suffixText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: _navyBlue,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              if (prefix != null) ...[prefix, const SizedBox(width: 8)],
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: keyboardType,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                  decoration: InputDecoration(
                    hintText: placeholder ?? label,
                    hintStyle: GoogleFonts.inter(
                      color: Colors.grey.shade400,
                      fontWeight: FontWeight.w400,
                      fontSize: 16,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              if (suffixText != null) ...[
                const SizedBox(width: 8),
                Text(
                  suffixText,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _goldAccent,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureCard({
    required String title,
    required IconData icon, // Kept to avoid changing caller signature
    required int value,
    required VoidCallback onDecrement,
    required VoidCallback onIncrement,
  }) {
    String valueStr = value.toString();
    if (title.toUpperCase().contains("FLOOR") || title.toUpperCase().contains("AGE")) {
      valueStr = value.toString().padLeft(2, '0');
    } else {
      valueStr = value.toString().padLeft(2, '0');
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title.toUpperCase(),
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: _navyBlue,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: onDecrement,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(Icons.remove, size: 14, color: Colors.black),
                ),
              ),
              Text(
                valueStr,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: _navyBlue,
                ),
              ),
              GestureDetector(
                onTap: onIncrement,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(color: _goldAccent),
                  ),
                  alignment: Alignment.center,
                  child: Icon(Icons.add, size: 14, color: _goldAccent),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildFurnishingPills() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children:
          _furnishingOptions.map((option) {
            final bool isSelected = furnishingValue == option;
            return GestureDetector(
              onTap: () {
                setState(() {
                  furnishingValue = option;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? _navyBlue : Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isSelected ? _navyBlue : Colors.grey.shade300,
                    width: 1,
                  ),
                ),
                child: Text(
                  option,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? Colors.white : Colors.black87,
                  ),
                ),
              ),
            );
          }).toList(),
    );
  }

  Widget _buildFacingAndParkingCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "FACING DIRECTION",
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: _navyBlue,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F7F7),
              borderRadius: BorderRadius.circular(16),
            ),
            child: DropdownButtonFormField<String>(
              value: facingValue,
              icon: const Icon(
                Icons.unfold_more,
                color: Colors.black87,
                size: 24,
              ),
              items:
                  [
                        "East Facing",
                        "West Facing",
                        "North Facing",
                        "South Facing",
                        "North-East Facing",
                        "North-West Facing",
                        "South-East Facing",
                        "South-West Facing",
                      ]
                      .map(
                        (e) => DropdownMenuItem(
                          value: e,
                          child: Text(
                            e,
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      )
                      .toList(),
              onChanged: (value) => setState(() => facingValue = value),
              decoration: const InputDecoration(border: InputBorder.none),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Divider(color: Color(0xFFF0F0F0), height: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "CAR PARKING",
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: _navyBlue,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Designated spaces available",
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  GestureDetector(
                    onTap:
                        () => setState(
                          () =>
                              _parkingCount =
                                  (_parkingCount > 0) ? _parkingCount - 1 : 0,
                        ),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: const Icon(Icons.remove, size: 16),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    _parkingCount.toString().padLeft(2, '0'),
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: _navyBlue,
                    ),
                  ),
                  const SizedBox(width: 16),
                  GestureDetector(
                    onTap: () => setState(() => _parkingCount++),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: _goldAccent),
                      ),
                      child: Icon(Icons.add, size: 16, color: _goldAccent),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
