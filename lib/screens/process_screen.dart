import 'dart:io';
import 'package:flutter/material.dart';
import '../models/app_preset.dart';
import '../services/image_service.dart';
import 'result_screen.dart';

class ProcessScreen extends StatefulWidget {
  final File imageFile;
  final bool isCompressMode;
  final bool isSingleFile;

  const ProcessScreen({
    super.key,
    required this.imageFile,
    required this.isCompressMode,
    required this.isSingleFile,
  });

  @override
  State<ProcessScreen> createState() => _ProcessScreenState();
}

class _ProcessScreenState extends State<ProcessScreen> {
  late bool localIsSingleFile;
  AppPreset selectedPreset = AppPreset.getPresets()[0];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    localIsSingleFile = widget.isSingleFile;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF18181B),
      appBar: AppBar(
        title: Text(widget.isCompressMode ? "Compression" : "Restoration"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Preview",
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                widget.imageFile,
                height: 250,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF27272A),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.isCompressMode
                            ? "Messaging Presets"
                            : "Restoration Settings",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            localIsSingleFile = !localIsSingleFile;
                          });
                        },
                        style: TextButton.styleFrom(
                          backgroundColor: const Color(0xFF383838),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        child: Text(
                          "Mode: ${localIsSingleFile ? 'Single' : 'Folder'}",
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (widget.isCompressMode) _buildPresetChips(),
                  if (isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: CircularProgressIndicator(color: Colors.blue),
                    ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: isLoading ? null : _handleAction,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      backgroundColor: const Color(0xFF2563EB),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      widget.isCompressMode ? "Apply Preset" : "Decompress & Restore",
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildPresetChips() {
    return Wrap(
      spacing: 8,
      children: AppPreset.getPresets().map((preset) {
        final isSelected = selectedPreset.name == preset.name;
        return ChoiceChip(
          label: Text(preset.name),
          selected: isSelected,
          onSelected: (selected) {
            setState(() {
              selectedPreset = preset;
            });
          },
          backgroundColor: const Color(0xFF383838),
          selectedColor: const Color(0xFF2563EB),
          labelStyle: TextStyle(
            color: isSelected ? Colors.white : Colors.grey,
          ),
        );
      }).toList(),
    );
  }

  void _handleAction() async {
    setState(() => isLoading = true);
  try {
    File resultFile;
    if (widget.isCompressMode) {
      resultFile = await ImageService.compressImage(widget.imageFile, selectedPreset);
    } else {
      resultFile = await ImageService.decompressViaApi(widget.imageFile);
    }

      final originalSize = await widget.imageFile.length();
      final processedSize = await resultFile.length();

    // This replaces your Navigation.findNavController().navigate() logic
    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => ResultScreen(
            originalFile: widget.imageFile,
            processedFile: resultFile,
              originalSize: originalSize,
              processedSize: processedSize,
            isCompressMode: widget.isCompressMode,
          ),
        ),
      );
    }
  } catch (e) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  } finally {
    if (mounted) setState(() => isLoading = false);
  }
}
}