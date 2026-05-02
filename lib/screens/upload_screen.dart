import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'process_screen.dart';

class UploadScreen extends StatelessWidget {
  const UploadScreen({super.key});

  Future<void> _pickImage(BuildContext context) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final file = File(pickedFile.path);
      if (context.mounted) {
        _showModeDialog(context, file);
      }
    }
  }

  void _showModeDialog(BuildContext context, File file) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1F1F23),
        title: const Text("Choose Action", style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDialogOption(
              context,
              "Compress",
              "Reduce file size",
              Icons.compress,
              Colors.blue,
              () => _showFormatDialog(context, file, true),
            ),
            const SizedBox(height: 12),
            _buildDialogOption(
              context,
              "Decompress",
              "Restore quality",
              Icons.restore,
              Colors.green,
              () => _showFormatDialog(context, file, false),
            ),
          ],
        ),
      ),
    );
  }

  void _showFormatDialog(BuildContext context, File file, bool isCompressMode) {
    Navigator.pop(context); // Close mode dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1F1F23),
        title: const Text("Download Format", style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDialogOption(
              context,
              "Single File",
              "Image only",
              Icons.image,
              Colors.blue,
              () => _navigateToProcess(context, file, isCompressMode, true),
            ),
            const SizedBox(height: 12),
            _buildDialogOption(
              context,
              "Folder (ZIP)",
              "Image + Meta",
              Icons.folder_zip,
              Colors.purple,
              () => _navigateToProcess(context, file, isCompressMode, false),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToProcess(BuildContext context, File file, bool isCompress, bool isSingle) {
    Navigator.pop(context); // Close format dialog
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProcessScreen(
          imageFile: file,
          isCompressMode: isCompress,
          isSingleFile: isSingle,
        ),
      ),
    );
  }

  Widget _buildDialogOption(BuildContext context, String title, String subtitle,
      IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF27272A),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF18181B),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 60),
            const Text("ByteSized", style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
            const Text("Compress and decompress images", style: TextStyle(color: Colors.grey)),
            const Spacer(),
            Center(
              child: InkWell(
                onTap: () => _pickImage(context),
                child: Container(
                  width: double.infinity,
                  height: 300,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.withOpacity(0.5), style: BorderStyle.solid),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.upload_file, size: 48, color: Colors.grey),
                      SizedBox(height: 16),
                      Text("Tap to upload an image", style: TextStyle(color: Colors.white, fontSize: 18)),
                    ],
                  ),
                ),
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
