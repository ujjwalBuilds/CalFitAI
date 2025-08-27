import 'package:flutter/material.dart';

class CameraControls extends StatelessWidget {
  final VoidCallback onCameraTap;
  final VoidCallback onGalleryTap;
  final VoidCallback onFlashTap;

  const CameraControls({
    super.key,
    required this.onCameraTap,
    required this.onGalleryTap,
    required this.onFlashTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildControlButton(
            icon: Icons.photo_library,
            onTap: onGalleryTap,
          ),
          _buildCameraButton(),
          _buildControlButton(
            icon: Icons.flash_auto,
            onTap: onFlashTap,
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: Colors.grey[800],
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }

  Widget _buildCameraButton() {
    return GestureDetector(
      onTap: onCameraTap,
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey[400]!, width: 4),
        ),
        child: const Icon(Icons.camera_alt, color: Colors.black, size: 32),
      ),
    );
  }
}
