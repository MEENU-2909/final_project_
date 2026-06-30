// IMAGE DISPLAY CODE EXAMPLES
// Use these examples to update other screens in your app

import 'package:flutter/material.dart';
import 'package:final_project_/services/firestore_image_display_service.dart';

// ============================================================================
// EXAMPLE 1: Display Profile Image in Profile Screen
// ============================================================================

class ProfileScreenExample extends StatefulWidget {
  @override
  State<ProfileScreenExample> createState() => _ProfileScreenExampleState();
}

class _ProfileScreenExampleState extends State<ProfileScreenExample> {
  String? profileImageBase64;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Display profile image
            Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(75),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(75),
                child: profileImageBase64 != null
                    ? FirestoreImageDisplayService.displayImageFromBase64(
                        profileImageBase64,
                        width: 150,
                        height: 150,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        color: Colors.grey[300],
                        child: const Icon(Icons.person, size: 60),
                      ),
              ),
            ),
            const SizedBox(height: 20),
            const Text('John Doe', style: TextStyle(fontSize: 20)),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// EXAMPLE 2: Display Property Images in Grid
// ============================================================================

class PropertyImagesGridExample extends StatelessWidget {
  final List<String> propertyImages; // List of Base64 strings

  const PropertyImagesGridExample({required this.propertyImages});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: propertyImages.length,
      itemBuilder: (context, index) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: FirestoreImageDisplayService.displayImageFromBase64(
            propertyImages[index],
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
            errorWidget: Container(
              color: Colors.grey[300],
              child: const Icon(Icons.broken_image),
            ),
          ),
        );
      },
    );
  }
}

// ============================================================================
// EXAMPLE 3: Display Featured Property Image with Overlay
// ============================================================================

class FeaturedPropertyImageExample extends StatelessWidget {
  final String featuredImageBase64;
  final String propertyTitle;
  final String price;

  const FeaturedPropertyImageExample({
    required this.featuredImageBase64,
    required this.propertyTitle,
    required this.price,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Background image
        Container(
          height: 300,
          width: double.infinity,
          child: FirestoreImageDisplayService.displayImageFromBase64(
            featuredImageBase64,
            width: double.infinity,
            height: 300,
            fit: BoxFit.cover,
          ),
        ),
        // Gradient overlay
        Container(
          height: 300,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Colors.black.withOpacity(0.7),
              ],
            ),
          ),
        ),
        // Text overlay
        Positioned(
          bottom: 20,
          left: 20,
          right: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                propertyTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                price,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// EXAMPLE 4: Display Image with Loading State
// ============================================================================

class PropertyImageWithLoadingExample extends StatefulWidget {
  final String imageBase64;

  const PropertyImageWithLoadingExample({required this.imageBase64});

  @override
  State<PropertyImageWithLoadingExample> createState() =>
      _PropertyImageWithLoadingExampleState();
}

class _PropertyImageWithLoadingExampleState
    extends State<PropertyImageWithLoadingExample> {
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    // Simulate loading
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() => isLoading = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Image
        FirestoreImageDisplayService.displayImageFromBase64(
          widget.imageBase64,
          width: double.infinity,
          height: 250,
          fit: BoxFit.cover,
        ),
        // Loading overlay
        if (isLoading)
          Container(
            width: double.infinity,
            height: 250,
            color: Colors.black.withOpacity(0.3),
            child: const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          ),
      ],
    );
  }
}

// ============================================================================
// EXAMPLE 5: Display Image in Card
// ============================================================================

class PropertyCardExample extends StatelessWidget {
  final String imageBase64;
  final String title;
  final String location;
  final String price;

  const PropertyCardExample({
    required this.imageBase64,
    required this.title,
    required this.location,
    required this.price,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              topRight: Radius.circular(12),
            ),
            child: FirestoreImageDisplayService.displayImageFromBase64(
              imageBase64,
              width: double.infinity,
              height: 200,
              fit: BoxFit.cover,
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        location,
                        style: const TextStyle(color: Colors.grey),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  price,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// EXAMPLE 6: Display Image in Carousel/Slider
// ============================================================================

class PropertyImageCarouselExample extends StatefulWidget {
  final List<String> images; // List of Base64 strings

  const PropertyImageCarouselExample({required this.images});

  @override
  State<PropertyImageCarouselExample> createState() =>
      _PropertyImageCarouselExampleState();
}

class _PropertyImageCarouselExampleState
    extends State<PropertyImageCarouselExample> {
  late PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Image carousel
        PageView.builder(
          controller: _pageController,
          onPageChanged: (index) {
            setState(() => _currentIndex = index);
          },
          itemCount: widget.images.length,
          itemBuilder: (context, index) {
            return FirestoreImageDisplayService.displayImageFromBase64(
              widget.images[index],
              width: double.infinity,
              height: 300,
              fit: BoxFit.cover,
            );
          },
        ),
        // Page indicator
        Positioned(
          bottom: 16,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${_currentIndex + 1}/${widget.images.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// EXAMPLE 7: Display Image with Zoom
// ============================================================================

class ZoomablePropertyImageExample extends StatefulWidget {
  final String imageBase64;

  const ZoomablePropertyImageExample({required this.imageBase64});

  @override
  State<ZoomablePropertyImageExample> createState() =>
      _ZoomablePropertyImageExampleState();
}

class _ZoomablePropertyImageExampleState
    extends State<ZoomablePropertyImageExample> {
  late TransformationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TransformationController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InteractiveViewer(
      transformationController: _controller,
      boundaryMargin: const EdgeInsets.all(20),
      minScale: 0.5,
      maxScale: 4,
      child: FirestoreImageDisplayService.displayImageFromBase64(
        widget.imageBase64,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.contain,
      ),
    );
  }
}

// ============================================================================
// EXAMPLE 8: Display Multiple Images in List
// ============================================================================

class PropertyImagesListExample extends StatelessWidget {
  final List<String> images; // List of Base64 strings

  const PropertyImagesListExample({required this.images});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: images.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: FirestoreImageDisplayService.displayImageFromBase64(
              images[index],
              width: double.infinity,
              height: 200,
              fit: BoxFit.cover,
            ),
          ),
        );
      },
    );
  }
}

// ============================================================================
// USAGE NOTES
// ============================================================================

/*
1. Import the service:
   import 'package:final_project_/services/firestore_image_display_service.dart';

2. Use in your widgets:
   FirestoreImageDisplayService.displayImageFromBase64(
     base64String,
     width: 200,
     height: 200,
     fit: BoxFit.cover,
   )

3. Handle errors with errorWidget:
   FirestoreImageDisplayService.displayImageFromBase64(
     base64String,
     errorWidget: Container(
       color: Colors.grey[300],
       child: const Icon(Icons.broken_image),
     ),
   )

4. Show placeholder while loading:
   FirestoreImageDisplayService.displayImageFromBase64(
     base64String,
     placeholder: Container(
       color: Colors.grey[300],
       child: const CircularProgressIndicator(),
     ),
   )
*/
