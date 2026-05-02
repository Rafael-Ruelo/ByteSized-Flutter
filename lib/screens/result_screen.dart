import 'dart:io';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../services/image_service.dart';
import 'package:gal/gal.dart';

class ResultScreen extends StatelessWidget {
  final File originalFile;
  final File processedFile;
  final int originalSize;
  final int processedSize;
  final bool isCompressMode;

  const ResultScreen({
    super.key,
    required this.originalFile,
    required this.processedFile,
    required this.originalSize,
    required this.processedSize,
    required this.isCompressMode,
  });

  // Replicates your Compression Ratio logic
  String get ratio {
    if (originalSize == 0) return "0%";
    final percent = ((1 - (processedSize / originalSize)) * 100).toInt();
    return "$percent% smaller";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF18181B),
      appBar: AppBar(
        title: Text(isCompressMode ? "Compression Result" : "Restoration Result"),
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Top Section (Original/Input)
            _buildCard(
              isCompressMode ? "Original" : "Compressed Input",
              originalFile,
              originalSize,
            ),
            const SizedBox(height: 24),
            
            // Bottom Section (Processed/Output)
            _buildCard(
              isCompressMode ? "Compressed" : "Restored Output",
              processedFile,
              processedSize,
              showRatio: isCompressMode,
            ),
            
            const SizedBox(height: 40),
            
            // Action Buttons
            ElevatedButton(
              onPressed: () => Share.shareXFiles([XFile(processedFile.path)]),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: const Color(0xFF2563EB),
              ),
              child: Text(isCompressMode ? "Share Compressed Image" : "Save Restored Image"),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () async {
                await Gal.putImage(processedFile.path); // Saves the image!
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Image saved to gallery!")),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: Colors.teal,
              ),
              child: Text(isCompressMode ? "Save to Gallery" : "Save Restored Image"),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                side: const BorderSide(color: Colors.grey),
              ),
              child: const Text("New Image", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(String title, File file, int size, {bool showRatio = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(file, height: 200, width: double.infinity, fit: BoxFit.cover),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Size: ${ImageService.formatBytes(size)}", style: const TextStyle(color: Colors.grey)),
            if (showRatio) Text(ratio, style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }
}