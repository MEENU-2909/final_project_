import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AddPropertyPhotosScreen extends StatefulWidget {
  const AddPropertyPhotosScreen({super.key});

  @override
  _AddPropertyPhotosScreenState createState() =>
      _AddPropertyPhotosScreenState();
}

class _AddPropertyPhotosScreenState
    extends State<AddPropertyPhotosScreen> {

  final ImagePicker _picker = ImagePicker();
  List<XFile> images = [];

  /// PICK MULTIPLE IMAGES
  Future<void> pickImages() async {
    final List<XFile> selectedImages =
        await _picker.pickMultiImage();

    if (selectedImages != null) {
      setState(() {
        if (images.length + selectedImages.length <= 15) {
          images.addAll(selectedImages);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Max 15 images allowed")),
          );
        }
      });
    }
  }

  /// CAMERA IMAGE
  Future<void> pickFromCamera() async {
    final XFile? photo =
        await _picker.pickImage(source: ImageSource.camera);

    if (photo != null) {
      setState(() {
        if (images.length < 15) {
          images.add(photo);
        }
      });
    }
  }

  /// DELETE IMAGE
  void deleteImage(int index) {
    setState(() {
      images.removeAt(index);
    });
  }

  /// SELECT OPTION (BOTTOM SHEET)
  void showPickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: Icon(Icons.photo),
                title: Text("Gallery"),
                onTap: () {
                  Navigator.pop(context);
                  pickImages();
                },
              ),
              ListTile(
                leading: Icon(Icons.camera_alt),
                title: Text("Camera"),
                onTap: () {
                  Navigator.pop(context);
                  pickFromCamera();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text("Add Property",
            style: TextStyle(color: Colors.black)),
      ),

      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [

            /// UPLOAD BOX
            GestureDetector(
              onTap: showPickerOptions,
              child: Container(
                height: 140,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_a_photo,
                        size: 40, color: Colors.blue),
                    SizedBox(height: 10),
                    Text("Upload Photos"),
                    Text("${images.length}/15 selected"),
                  ],
                ),
              ),
            ),

            SizedBox(height: 15),

            /// GRID
            Expanded(
              child: GridView.builder(
                itemCount: images.length,
                gridDelegate:
                    SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemBuilder: (context, index) {
                  return Stack(
                    children: [

                      /// REAL IMAGE
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          File(images[index].path),
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),

                      /// DELETE BUTTON
                      Positioned(
                        top: 8,
                        right: 8,
                        child: GestureDetector(
                          onTap: () => deleteImage(index),
                          child: CircleAvatar(
                            radius: 12,
                            backgroundColor: Colors.black54,
                            child: Icon(Icons.close,
                                size: 14, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            /// BUTTON
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {},
                child: Text("Review & Submit"),
              ),
            )
          ],
        ),
      ),
    );
  }
}