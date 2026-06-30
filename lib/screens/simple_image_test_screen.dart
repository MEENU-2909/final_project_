import 'package:flutter/material.dart';
import 'package:final_project_/services/web_image_uploader.dart';

class SimpleImageTestScreen extends StatefulWidget {
  const SimpleImageTestScreen({super.key});

  @override
  State<SimpleImageTestScreen> createState() => _SimpleImageTestScreenState();
}

class _SimpleImageTestScreenState extends State<SimpleImageTestScreen> {
  Widget? _profileImageWidget;
  List<Widget> _propertyImageWidgets = [];
  
  // Test IDs - replace with real user ID
  final String userId = 'test_user_123';
  final String propertyId = 'test_property_123';

  @override
  void initState() {
    super.initState();
    _loadImages();
  }

  Future<void> _loadImages() async {
    // Load profile image
    Widget profileWidget = await WebImageUploader.getProfileImageWidget(userId, size: 120);
    
    // Load property images
    List<Widget> propertyWidgets = await WebImageUploader.getPropertyImagesWidgets(propertyId, size: 80);
    
    setState(() {
      _profileImageWidget = profileWidget;
      _propertyImageWidgets = propertyWidgets;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Simple Image Test'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Card
            Card(
              color: Colors.green.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green.shade700),
                        const SizedBox(width: 8),
                        Text(
                          'Web-Compatible Image Upload',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.green.shade700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '✅ Works on Flutter Web\n'
                      '✅ No _Namespace errors\n'
                      '✅ Automatic compression\n'
                      '✅ Size validation',
                      style: TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Profile Image Section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Profile Image',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: _profileImageWidget ?? const CircularProgressIndicator(),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              await WebImageUploader.uploadProfileImage(
                                userId: userId,
                                context: context,
                              );
                              _loadImages(); // Refresh
                            },
                            icon: const Icon(Icons.upload),
                            label: const Text('Upload Profile Image'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue.shade700,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton.icon(
                          onPressed: () async {
                            await WebImageUploader.deleteProfileImage(
                              userId: userId,
                              context: context,
                            );
                            _loadImages(); // Refresh
                          },
                          icon: const Icon(Icons.delete),
                          label: const Text('Delete'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Property Images Section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Property Images',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Display property images
                    if (_propertyImageWidgets.isNotEmpty)
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _propertyImageWidgets,
                      )
                    else
                      Container(
                        width: double.infinity,
                        height: 100,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade400),
                        ),
                        child: const Center(
                          child: Text(
                            'No property images uploaded yet',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      ),
                    
                    const SizedBox(height: 16),
                    
                    // Upload button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          await WebImageUploader.uploadPropertyImages(
                            propertyId: propertyId,
                            context: context,
                          );
                          _loadImages(); // Refresh
                        },
                        icon: const Icon(Icons.add_photo_alternate),
                        label: const Text('Upload Property Images'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade700,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Size Limits Info
            Card(
              color: Colors.orange.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info, color: Colors.orange.shade700),
                        const SizedBox(width: 8),
                        Text(
                          'Size Limits (Web Optimized)',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange.shade700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '• Profile Image: Max 200KB\n'
                      '• Property Images: Max 150KB each\n'
                      '• Total Property Images: Max 500KB\n'
                      '• Auto-compressed to 500x500 (profile) or 600x600 (property)',
                      style: TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Debug Info
            Card(
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.bug_report, color: Colors.blue.shade700),
                        const SizedBox(width: 8),
                        Text(
                          'Debug Info',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'User ID: $userId\n'
                      'Property ID: $propertyId\n'
                      'Service: WebImageUploader\n'
                      'Platform: Web Compatible',
                      style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}