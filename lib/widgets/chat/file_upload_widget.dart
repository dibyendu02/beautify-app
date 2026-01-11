import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class FileUploadWidget extends StatelessWidget {
  final Function(File, String) onFileSelected; // File and type
  final bool showCameraOption;
  final bool showGalleryOption;
  final bool showFileOption;
  final bool showLocationOption;

  const FileUploadWidget({
    super.key,
    required this.onFileSelected,
    this.showCameraOption = true,
    this.showGalleryOption = true,
    this.showFileOption = true,
    this.showLocationOption = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Share content',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          
          // Quick actions row
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                if (showCameraOption)
                  _buildQuickAction(
                    context,
                    icon: Icons.camera_alt,
                    label: 'Camera',
                    color: Colors.blue,
                    onTap: () => _pickFromCamera(context),
                  ),
                if (showGalleryOption)
                  _buildQuickAction(
                    context,
                    icon: Icons.photo_library,
                    label: 'Gallery',
                    color: Colors.green,
                    onTap: () => _pickFromGallery(context),
                  ),
                if (showFileOption)
                  _buildQuickAction(
                    context,
                    icon: Icons.insert_drive_file,
                    label: 'File',
                    color: Colors.orange,
                    onTap: () => _pickFile(context),
                  ),
                if (showLocationOption)
                  _buildQuickAction(
                    context,
                    icon: Icons.location_on,
                    label: 'Location',
                    color: Colors.red,
                    onTap: () => _shareLocation(context),
                  ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          const Divider(height: 1),
          
          // Detailed options
          if (showCameraOption)
            _buildDetailedOption(
              context,
              icon: Icons.camera_alt,
              title: 'Camera',
              subtitle: 'Take a photo or video',
              onTap: () => _showCameraOptions(context),
            ),
          
          if (showGalleryOption)
            _buildDetailedOption(
              context,
              icon: Icons.photo_library,
              title: 'Photo & Video',
              subtitle: 'Choose from gallery',
              onTap: () => _showGalleryOptions(context),
            ),
          
          if (showFileOption)
            _buildDetailedOption(
              context,
              icon: Icons.insert_drive_file,
              title: 'Document',
              subtitle: 'Share files and documents',
              onTap: () => _pickFile(context),
            ),
          
          _buildDetailedOption(
            context,
            icon: Icons.mic,
            title: 'Audio',
            subtitle: 'Record or choose audio',
            onTap: () => _showAudioOptions(context),
          ),
          
          if (showLocationOption)
            _buildDetailedOption(
              context,
              icon: Icons.location_on,
              title: 'Location',
              subtitle: 'Share current location',
              onTap: () => _shareLocation(context),
            ),
          
          _buildDetailedOption(
            context,
            icon: Icons.person,
            title: 'Contact',
            subtitle: 'Share contact information',
            onTap: () => _shareContact(context),
          ),
          
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildQuickAction(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: color,
              size: 28,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailedOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.grey[100],
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: Colors.grey[600],
          size: 20,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 12,
          color: Colors.grey[600],
        ),
      ),
      onTap: onTap,
    );
  }

  Future<void> _pickFromCamera(BuildContext context) async {
    final permission = await Permission.camera.request();
    if (permission.isGranted) {
      final picker = ImagePicker();
      final image = await picker.pickImage(source: ImageSource.camera);
      if (image != null) {
        Navigator.pop(context);
        onFileSelected(File(image.path), 'image');
      }
    } else {
      _showPermissionDeniedDialog(context, 'Camera');
    }
  }

  Future<void> _pickFromGallery(BuildContext context) async {
    final permission = await Permission.photos.request();
    if (permission.isGranted) {
      final picker = ImagePicker();
      final image = await picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        Navigator.pop(context);
        onFileSelected(File(image.path), 'image');
      }
    } else {
      _showPermissionDeniedDialog(context, 'Photos');
    }
  }

  Future<void> _pickFile(BuildContext context) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowMultiple: false,
      );
      
      if (result != null && result.files.isNotEmpty) {
        final file = File(result.files.first.path!);
        Navigator.pop(context);
        onFileSelected(file, 'file');
      }
    } catch (e) {
      _showErrorDialog(context, 'Failed to pick file: $e');
    }
  }

  void _showCameraOptions(BuildContext context) {
    Navigator.pop(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 16),
            const Text(
              'Camera Options',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take Photo'),
              onTap: () async {
                Navigator.pop(context);
                await _pickFromCamera(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.videocam),
              title: const Text('Record Video'),
              onTap: () async {
                Navigator.pop(context);
                await _recordVideo(context);
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showGalleryOptions(BuildContext context) {
    Navigator.pop(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 16),
            const Text(
              'Gallery Options',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.photo),
              title: const Text('Select Photo'),
              onTap: () async {
                Navigator.pop(context);
                await _pickFromGallery(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.video_library),
              title: const Text('Select Video'),
              onTap: () async {
                Navigator.pop(context);
                await _pickVideo(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Select Multiple'),
              onTap: () async {
                Navigator.pop(context);
                await _pickMultipleImages(context);
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showAudioOptions(BuildContext context) {
    Navigator.pop(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 16),
            const Text(
              'Audio Options',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.mic),
              title: const Text('Record Voice Note'),
              onTap: () {
                Navigator.pop(context);
                _recordVoiceNote(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.audio_file),
              title: const Text('Select Audio File'),
              onTap: () {
                Navigator.pop(context);
                _pickAudioFile(context);
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _recordVideo(BuildContext context) async {
    final permission = await Permission.camera.request();
    if (permission.isGranted) {
      final picker = ImagePicker();
      final video = await picker.pickVideo(source: ImageSource.camera);
      if (video != null) {
        onFileSelected(File(video.path), 'video');
      }
    } else {
      _showPermissionDeniedDialog(context, 'Camera');
    }
  }

  Future<void> _pickVideo(BuildContext context) async {
    final permission = await Permission.photos.request();
    if (permission.isGranted) {
      final picker = ImagePicker();
      final video = await picker.pickVideo(source: ImageSource.gallery);
      if (video != null) {
        onFileSelected(File(video.path), 'video');
      }
    } else {
      _showPermissionDeniedDialog(context, 'Photos');
    }
  }

  Future<void> _pickMultipleImages(BuildContext context) async {
    final permission = await Permission.photos.request();
    if (permission.isGranted) {
      final picker = ImagePicker();
      final images = await picker.pickMultiImage();
      for (final image in images) {
        onFileSelected(File(image.path), 'image');
      }
    } else {
      _showPermissionDeniedDialog(context, 'Photos');
    }
  }

  Future<void> _pickAudioFile(BuildContext context) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: false,
      );
      
      if (result != null && result.files.isNotEmpty) {
        final file = File(result.files.first.path!);
        onFileSelected(file, 'audio');
      }
    } catch (e) {
      _showErrorDialog(context, 'Failed to pick audio file: $e');
    }
  }

  void _recordVoiceNote(BuildContext context) {
    // This would open a voice recording interface
    // For now, just show a placeholder
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Voice recording feature coming soon')),
    );
  }

  void _shareLocation(BuildContext context) {
    Navigator.pop(context);
    // This would get current location and share it
    // For now, just show a placeholder
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Location sharing feature coming soon')),
    );
  }

  void _shareContact(BuildContext context) {
    Navigator.pop(context);
    // This would open contact picker
    // For now, just show a placeholder
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Contact sharing feature coming soon')),
    );
  }

  void _showPermissionDeniedDialog(BuildContext context, String permission) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$permission Permission Required'),
        content: Text('Please grant $permission permission to continue.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: const Text('Settings'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}