import 'dart:io';
import 'package:image/image.dart' as img;
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import '../models/app_preset.dart';

class ImageService {
  // PRESERVED LOGIC: The do-while quality reduction loop from Android version
  static Future<File> compressImage(File file, AppPreset preset) async {
    final bytes = await file.readAsBytes();
    img.Image? image = img.decodeImage(bytes);
    if (image == null) throw Exception("Failed to decode image");

    int quality = preset.quality;
    List<int> compressedBytes;

    // This replicates the do-while logic used in the Java ImageCompressor class
    do {
      compressedBytes = img.encodeJpg(image, quality: quality);
      if (compressedBytes.length <= preset.maxSize || quality <= 10) break;
      quality -= 5;
    } while (true);

    final tempDir = await getTemporaryDirectory();
    final path = '${tempDir.path}/compressed_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final resultFile = File(path);
    await resultFile.writeAsBytes(compressedBytes);
    return resultFile;
  }

  // API Call for Genuine Reconstruction (Python Backend)
  static Future<File> decompressViaApi(File file) async {
    // Replace with your actual Python API URL
    const String apiUrl = "http://your-python-api.com/reconstruct";

    var request = http.MultipartRequest('POST', Uri.parse(apiUrl));
    request.files.add(await http.MultipartFile.fromPath('image', file.path));

    var response = await request.send();
    if (response.statusCode == 200) {
      final bytes = await response.stream.toBytes();
      final tempDir = await getTemporaryDirectory();
      final path = '${tempDir.path}/restored_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final resultFile = File(path);
      await resultFile.writeAsBytes(bytes);
      return resultFile;
    } else {
      throw Exception("Server Error: Unable to reconstruct image.");
    }
  }

  static String formatBytes(int bytes) {
    if (bytes <= 0) return "0 B";
    const suffixes = ["B", "KB", "MB", "GB"];
    var i = (bytes.toString().length - 1) ~/ 3;
    if (i >= suffixes.length) i = suffixes.length - 1;
    return '${(bytes / (1024 * i)).toStringAsFixed(2)} ${suffixes[i]}';
  }
}
