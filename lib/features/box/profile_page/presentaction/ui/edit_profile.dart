import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:final_project_/services/cloudinary_service.dart';

class EditProfile extends StatefulWidget {
  const EditProfile({super.key});

  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile> {
  XFile? selectedImage;
  String profileImageUrl = "";
  bool isUploading = false;
  final ImagePicker _picker = ImagePicker();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _database = FirebaseDatabase.instance.ref();
  
  // Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  String _selectedGender = "Male";

  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _pincodeController = TextEditingController();

  final TextEditingController _accountTypeController = TextEditingController(
    text: "Real Estate Agent",
  );

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _dobController.dispose();
    _countryController.dispose();
    _stateController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    _pincodeController.dispose();
    _accountTypeController.dispose();
    super.dispose();
  }

  final Color bgColor = const Color(0xFFF5F5F5); // Background
  final Color darkNavy = const Color(0xFF07152B); // Dark navy
  final Color softGray = const Color(0xFFEAEAEA); // Soft gray
  final Color dangerRed = const Color(0xFFD32F2F); // Danger red
  final Color lightText = const Color(0xFF8A8A8A); // Light text

  Future<void> pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        selectedImage = image;
      });
    }
  }

  Future<String> uploadProfileImage() async {
    if (selectedImage == null) return "";

    try {
      User? user = _auth.currentUser;
      if (user == null) return "";

      print('=== EDIT PROFILE: Starting image upload to Cloudinary ===');
      print('User ID: ${user.uid}');

      File imageFile = File(selectedImage!.path);
      String? imageUrl = await CloudinaryService.uploadImage(imageFile);
      
      if (imageUrl != null) {
        print('Cloudinary upload successful: $imageUrl');
        
        // Save to Realtime Database
        print('Saving to Realtime Database...');
        await _database.child("users").child(user.uid).update({
          "image": imageUrl,
        });
        print('✓ Saved to Realtime Database');
        
        return imageUrl;
      }
      return "";
    } catch (e) {
      debugPrint("Profile Image Upload Error: $e");
      print('❌ Error uploading profile image: $e');
      return "";
    }
  }

  Future<void> saveProfile() async {
    setState(() {
      isUploading = true;
    });

    try {
      User? user = _auth.currentUser;
      if (user == null) {
        setState(() {
          isUploading = false;
        });
        return;
      }
      String uid = user.uid;

      print('=== EDIT PROFILE: Starting profile save ===');
      print('User UID: $uid');

      String imageUrl = profileImageUrl;
      if (selectedImage != null) {
        print('New image selected, uploading...');
        imageUrl = await uploadProfileImage();
        print('Image upload complete. URL/Base64 length: ${imageUrl.length}');
      } else {
        print('No new image selected, using existing: ${profileImageUrl.length} chars');
      }

      Map<String, dynamic> profileData = {
        "uid": uid,
        "name": _nameController.text.trim(),
        "email": _emailController.text.trim(),
        "phone": _phoneController.text.trim(),
        "dob": _dobController.text.trim(),
        "gender": _selectedGender,
        "country": _countryController.text.trim(),
        "state": _stateController.text.trim(),
        "city": _cityController.text.trim(),
        "address": _addressController.text.trim(),
        "pincode": _pincodeController.text.trim(),
        "account_type": _accountTypeController.text.trim(),
        "image": imageUrl,
      };

      print('Saving profile data to Realtime Database...');
      await _database.child("users").child(uid).update(profileData);
      print('✓ Profile data saved');

      setState(() {
        profileImageUrl = imageUrl;
        isUploading = false;
      });

      if (mounted) {
        print('Navigating back to profile page...');
        Navigator.pop(context, profileData);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Profile Updated Successfully"),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() {
        isUploading = false;
      });
      debugPrint("Realtime DB Error: $e");
      print('❌ Error saving profile: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> loadProfile() async {
    try {
      User? user = _auth.currentUser;
      if (user == null) return;

      print('=== EDIT PROFILE: Loading profile data ===');
      print('User UID: ${user.uid}');

      DatabaseEvent event =
          await _database.child("users").child(user.uid).once();

      if (event.snapshot.value != null) {
        Map data = event.snapshot.value as Map;

        print('Profile data loaded from Realtime Database');
        print('Image field length: ${(data['image'] as String?)?.length ?? 0}');

        setState(() {
          profileImageUrl = data['image'] ?? '';
          _nameController.text = data['name'] ?? '';
          _emailController.text = data['email'] ?? '';
          _phoneController.text = data['phone'] ?? '';
          _dobController.text = data['dob'] ?? '';
          _selectedGender = data['gender'] == 'Female' ? 'Female' : 'Male';
          _countryController.text = data['country'] ?? '';
          _stateController.text = data['state'] ?? '';
          _cityController.text = data['city'] ?? '';
          _addressController.text = data['address'] ?? '';
          _pincodeController.text = data['pincode'] ?? '';
          _accountTypeController.text = data['account_type'] ?? '';
        });

        print('✓ Profile data loaded successfully');
      } else {
        print('No profile data found in Realtime Database');
      }
    } catch (e) {
      debugPrint("Load Error: $e");
      print('❌ Error loading profile: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, size: 20, color: darkNavy),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "The Editorial Estate",
          style: GoogleFonts.cormorantGaramond(
            color: darkNavy,
            fontSize: 22,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Center(
              child: isUploading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : GestureDetector(
                      onTap: saveProfile,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: darkNavy,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          "Save",
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 60), // Large empty editorial space
            
            // Profile Image Edit
            Center(
              child: GestureDetector(
                onTap: pickImage,
                child: Stack(
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: selectedImage != null
                            ? Image.file(
                                File(selectedImage!.path),
                                fit: BoxFit.cover,
                              )
                            : profileImageUrl.isNotEmpty
                                ? Image.network(
                                    profileImageUrl,
                                    width: 100,
                                    height: 100,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => Container(
                                      color: Colors.grey[300],
                                      child: const Icon(Icons.person),
                                    ),
                                  )
                                : Container(
                                    color: Colors.grey[300],
                                    child: const Icon(Icons.person, size: 40),
                                  ),
                      ),
                    ),
                    Positioned(
                      bottom: -4,
                      right: -4,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: darkNavy,
                          shape: BoxShape.circle,
                          border: Border.all(color: bgColor, width: 2),
                        ),
                        child: const Icon(Icons.edit, color: Colors.white, size: 14),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 50),
            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Personal Details",
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 28,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w600,
                      color: darkNavy,
                    ),
                  ),
                  const SizedBox(height: 32),
                  _buildUnderlineField("Full Name", _nameController),
                  _buildUnderlineField("Email Address", _emailController),
                  _buildUnderlineField("Phone Number", _phoneController),
                  _buildUnderlineField("Date of Birth", _dobController, suffixIcon: Icons.calendar_today_outlined),
                  _buildGenderDropdown(),
                ],
              ),
            ),
            
            const SizedBox(height: 50),
            
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              decoration: BoxDecoration(
                color: softGray,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Residential Identity",
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: 24,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w600,
                      color: darkNavy,
                    ),
                  ),
                  const SizedBox(height: 32),
                  _buildUnderlineField("Country", _countryController),
                  Row(
                    children: [
                      Expanded(child: _buildUnderlineField("State", _stateController)),
                      const SizedBox(width: 24),
                      Expanded(child: _buildUnderlineField("City", _cityController)),
                    ],
                  ),
                  _buildUnderlineField("Full Address", _addressController),
                  _buildUnderlineField("Pincode", _pincodeController),
                ],
              ),
            ),
            
            const SizedBox(height: 50),
            
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: dangerRed.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: dangerRed.withOpacity(0.5), width: 1),
              ),
              child: Column(
                children: [
                  Text(
                    "DANGER ZONE",
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                      color: dangerRed,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.delete_outline, color: dangerRed, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        "Deactivate Account",
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: dangerRed,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  Widget _buildUnderlineField(String label, TextEditingController controller, {IconData? suffixIcon}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.cormorantGaramond(
              fontSize: 16,
              color: lightText,
              fontWeight: FontWeight.w500,
            ),
          ),
          TextFormField(
            controller: controller,
            style: GoogleFonts.inter(
              fontSize: 15,
              color: darkNavy,
              fontWeight: FontWeight.w400,
            ),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: lightText.withOpacity(0.3), width: 1),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: darkNavy, width: 1),
              ),
              suffixIcon: suffixIcon != null
                  ? Icon(suffixIcon, color: lightText, size: 18)
                  : null,
              suffixIconConstraints: const BoxConstraints(minWidth: 24, minHeight: 24),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGenderDropdown() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Gender",
            style: GoogleFonts.cormorantGaramond(
              fontSize: 16,
              color: lightText,
              fontWeight: FontWeight.w500,
            ),
          ),
          DropdownButtonFormField<String>(
            value: _selectedGender,
            icon: Icon(Icons.keyboard_arrow_down, color: lightText, size: 18),
            style: GoogleFonts.inter(
              fontSize: 15,
              color: darkNavy,
              fontWeight: FontWeight.w400,
            ),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: lightText.withOpacity(0.3), width: 1),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: darkNavy, width: 1),
              ),
            ),
            items: const [
              DropdownMenuItem(value: "Male", child: Text("Male")),
              DropdownMenuItem(value: "Female", child: Text("Female")),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  _selectedGender = value;
                });
              }
            },
          ),
        ],
      ),
    );
  }
}
