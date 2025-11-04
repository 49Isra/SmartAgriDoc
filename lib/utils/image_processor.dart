import 'dart:io';
import 'package:image/image.dart' as img;

/// Utility class for image preprocessing before model inference
class ImageProcessor {
  /// Target input size for the model (128x128 for this model)
  static const int targetSize = 128;

  /// Preprocess image for TFLite model input
  /// Returns a 4D array: [1, 128, 128, 3] for RGB image
  static List<List<List<List<double>>>> preprocessImage(String imagePath) {
    try {
      // Read image file
      final imageFile = File(imagePath);
      final imageBytes = imageFile.readAsBytesSync();

      // Decode image
      img.Image? image = img.decodeImage(imageBytes);
      if (image == null) {
        throw Exception('Failed to decode image');
      }

      // Resize image to model input size (128x128)
      image = img.copyResize(
        image,
        width: targetSize,
        height: targetSize,
        interpolation: img.Interpolation.cubic,
      );

      // Convert to RGB (remove alpha channel if present)
      // Note: Image package doesn't have direct RGB conversion
      // We'll work with the existing format

      // Create input tensor: [1, 224, 224, 3]
      final input = List.generate(
        1, // Batch size
        (_) => List.generate(
          targetSize, // Height
          (h) => List.generate(
            targetSize, // Width
            (w) {
              final pixel = image!.getPixel(w, h);
              // Normalize pixel values to [0, 1] range
              // Some models use [-1, 1] range - adjust if needed
              // Handle both RGBA and RGB formats
              final r = pixel.r.toDouble() / 255.0;
              final g = pixel.g.toDouble() / 255.0;
              final b = pixel.b.toDouble() / 255.0;
              return [r, g, b];
            },
          ),
        ),
      );

      return input;
    } catch (e) {
      throw Exception('Image preprocessing failed: $e');
    }
  }

  /// Alternative preprocessing with normalization to [-1, 1] range
  /// Use this if your model was trained with this normalization
  static List<List<List<List<double>>>> preprocessImageNormalized(
    String imagePath,
  ) {
    try {
      final imageFile = File(imagePath);
      final imageBytes = imageFile.readAsBytesSync();
      final image = img.decodeImage(imageBytes);

      if (image == null) {
        throw Exception('Failed to decode image');
      }

      final resized = img.copyResize(
        image,
        width: targetSize,
        height: targetSize,
        interpolation: img.Interpolation.cubic,
      );

      // Process RGB channels directly

      final input = List.generate(
        1,
        (_) => List.generate(
          targetSize,
          (h) => List.generate(targetSize, (w) {
            final pixel = resized.getPixel(w, h);
            // Normalize to [-1, 1] range
            return [
              (pixel.r.toDouble() / 127.5) - 1.0,
              (pixel.g.toDouble() / 127.5) - 1.0,
              (pixel.b.toDouble() / 127.5) - 1.0,
            ];
          }),
        ),
      );

      return input;
    } catch (e) {
      throw Exception('Image preprocessing failed: $e');
    }
  }

  /// Compress image before processing (optional, for memory optimization)
  static Future<String?> compressImage(String imagePath) async {
    try {
      final imageFile = File(imagePath);
      final imageBytes = imageFile.readAsBytesSync();
      final image = img.decodeImage(imageBytes);

      if (image == null) return null;

      // Resize to reduce file size (max 800px on longest side)
      final maxSize = 800;
      img.Image? resized = image;
      if (image.width > maxSize || image.height > maxSize) {
        if (image.width > image.height) {
          resized = img.copyResize(image, width: maxSize);
        } else {
          resized = img.copyResize(image, height: maxSize);
        }
      }

      // Encode as JPEG with quality 85
      final compressedBytes = img.encodeJpg(resized, quality: 85);

      // Save to temporary file
      final tempDir = await Directory.systemTemp.createTemp();
      final tempFile = File(
        '${tempDir.path}/compressed_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      await tempFile.writeAsBytes(compressedBytes);

      return tempFile.path;
    } catch (e) {
      print('Image compression failed: $e');
      return null;
    }
  }
}
