# TensorFlow Lite Model Integration Guide

This guide provides step-by-step instructions for integrating a TensorFlow Lite (TFLite) model into the SmartAgriDoc Flutter application.

---

## Table of Contents

1. [Overview](#overview)
2. [Directory Structure](#directory-structure)
3. [Dependencies Setup](#dependencies-setup)
4. [Loading the TFLite Model](#loading-the-tflite-model)
5. [Image Preprocessing](#image-preprocessing)
6. [Model Inference](#model-inference)
7. [Expected Model Output](#expected-model-output)
8. [Integration with AnalysisScreen](#integration-with-analysisscreen)
9. [Troubleshooting & Optimization](#troubleshooting--optimization)

---

## Overview

SmartAgriDoc is designed to work offline-first with a TensorFlow Lite model for plant disease detection. The model integration is modular, allowing developers to easily swap models without affecting the UI layer.

**Current Architecture:**

- UI Layer: `lib/ui/screens/analysis_screen.dart`
- Model Layer: To be created in `lib/services/` or `lib/models/`
- Data Layer: `lib/data/local_db.dart` (for storing results)

---

## Directory Structure

Place your TFLite model file in the following location:

```
smart_agridoc/
├── assets/
│   └── models/
│       └── plant_disease_model.tflite    # Your TFLite model file
└── lib/
    └── services/
        └── ml_service.dart               # Model service (to be created)
```

**Important:** The `assets/` folder should be created if it doesn't exist.

---

## Dependencies Setup

### 1. Update `pubspec.yaml`

Add the following dependencies to your `pubspec.yaml`:

```yaml
dependencies:
  # ... existing dependencies ...

  # TensorFlow Lite for Flutter
  tflite_flutter: ^0.10.4

  # Image processing utilities
  image: ^4.1.3
```

### 2. Declare Assets

In the same `pubspec.yaml`, add the assets section:

```yaml
flutter:
  # ... existing flutter config ...

  assets:
    - assets/models/plant_disease_model.tflite
```

### 3. Install Dependencies

Run the following command:

```bash
flutter pub get
```

---

## Loading the TFLite Model

Create a new file `lib/services/ml_service.dart` for model management:

```dart
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

class MLService {
  static Interpreter? _interpreter;
  static bool _isLoaded = false;

  /// Load the TFLite model from assets
  static Future<void> loadModel() async {
    try {
      // Use a custom interpreter with options for better performance
      final options = InterpreterOptions();

      // Enable GPU delegate (optional, for better performance)
      // Uncomment if your model supports GPU acceleration
      // try {
      //   options.addDelegate(GpuDelegateV2());
      // } catch (e) {
      //   print('GPU delegate not available: $e');
      // }

      // Load model from assets
      _interpreter = await Interpreter.fromAsset(
        'assets/models/plant_disease_model.tflite',
        options: options,
      );

      _isLoaded = true;
      print('Model loaded successfully');
    } catch (e) {
      print('Error loading model: $e');
      rethrow;
    }
  }

  /// Check if model is loaded
  static bool get isLoaded => _isLoaded;

  /// Get model interpreter instance
  static Interpreter? get interpreter => _interpreter;

  /// Dispose of the interpreter
  static void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _isLoaded = false;
  }
}
```

**Initialization:** Call `MLService.loadModel()` in your `main.dart` or app initialization:

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load TFLite model
  await MLService.loadModel();

  runApp(const SmartAgriDocApp());
}
```

---

## Image Preprocessing

Add image preprocessing function to `ml_service.dart`:

```dart
import 'dart:io';
import 'package:image/image.dart' as img;

class MLService {
  // ... previous code ...

  /// Preprocess image for model inference
  /// Adjust these parameters based on your model's input requirements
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

      // Resize image to model input size (e.g., 224x224 or 256x256)
      // Adjust dimensions based on your model requirements
      image = img.copyResize(
        image,
        width: 224,
        height: 224,
      );

      // Convert to RGB (remove alpha channel if present)
      if (image.numChannels == 4) {
        image = img.convert(image, format: img.Format.rgb);
      }

      // Normalize pixel values to [0, 1] or [-1, 1]
      // Adjust normalization based on your model's training preprocessing
      final input = List.generate(
        1, // Batch size
        (_) => List.generate(
          224, // Height
          (_) => List.generate(
            224, // Width
            (_) => List.generate(
              3, // Channels (RGB)
              (c) {
                final pixelIndex = (image!.getPixel(0, 0).r as int) * 3 + c;
                // Normalize to [0, 1]
                // For [-1, 1] range, use: (pixel / 127.5) - 1.0
                final pixel = image.getPixel(
                  (pixelIndex % (224 * 224)) ~/ 224,
                  (pixelIndex % (224 * 224)) % 224,
                );
                double normalizedValue;
                switch (c) {
                  case 0: // Red
                    normalizedValue = pixel.r.toDouble() / 255.0;
                    break;
                  case 1: // Green
                    normalizedValue = pixel.g.toDouble() / 255.0;
                    break;
                  case 2: // Blue
                    normalizedValue = pixel.b.toDouble() / 255.0;
                    break;
                  default:
                    normalizedValue = 0.0;
                }
                return normalizedValue;
              },
            ),
          ),
        ),
      );

      return input;
    } catch (e) {
      print('Error preprocessing image: $e');
      rethrow;
    }
  }
}
```

**Alternative Simplified Preprocessing** (if using standard image format):

```dart
/// Simplified preprocessing for common models
static List<List<List<List<double>>>> preprocessImageSimple(String imagePath) {
  final imageFile = File(imagePath);
  final imageBytes = imageFile.readAsBytesSync();
  final image = img.decodeImage(imageBytes);

  if (image == null) {
    throw Exception('Failed to decode image');
  }

  // Resize to model input size
  final resized = img.copyResize(image, width: 224, height: 224);

  // Convert to float32 array and normalize
  final input = List.generate(
    1,
    (_) => List.generate(
      224,
      (h) => List.generate(
        224,
        (w) {
          final pixel = resized.getPixel(w, h);
          return [
            pixel.r.toDouble() / 255.0,
            pixel.g.toDouble() / 255.0,
            pixel.b.toDouble() / 255.0,
          ];
        },
      ),
    ),
  );

  return input;
}
```

---

## Model Inference

Add inference function to `ml_service.dart`:

```dart
class MLService {
  // ... previous code ...

  /// Run model inference on preprocessed image
  /// Returns predictions as a list of [disease_name, confidence]
  static Future<List<Map<String, dynamic>>> predict(String imagePath) async {
    if (!_isLoaded || _interpreter == null) {
      throw Exception('Model not loaded');
    }

    try {
      // Preprocess image
      final input = preprocessImage(imagePath);

      // Get model input/output tensor shapes
      final inputTensor = _interpreter!.getInputTensor(0);
      final outputTensor = _interpreter!.getOutputTensor(0);

      print('Input shape: ${inputTensor.shape}');
      print('Output shape: ${outputTensor.shape}');

      // Prepare input/output buffers
      final inputBuffer = input.reshape(inputTensor.shape);
      final outputBuffer = List.filled(
        outputTensor.shape.reduce((a, b) => a * b),
        0.0,
      ).reshape(outputTensor.shape);

      // Run inference
      _interpreter!.run(inputBuffer, outputBuffer);

      // Parse predictions
      return _parsePredictions(outputBuffer, inputTensor.shape);
    } catch (e) {
      print('Error during inference: $e');
      rethrow;
    }
  }

  /// Parse model output to extract predictions
  /// Adjust this based on your model's output format
  static List<Map<String, dynamic>> _parsePredictions(
    List output,
    List<int> outputShape,
  ) {
    // Example output parsing for classification models
    // Adjust based on your model architecture

    // If output is a probability distribution (e.g., softmax)
    final probabilities = output[0] as List;

    // Define class labels matching your model's output indices
    final classLabels = [
      'Early Blight',
      'Late Blight',
      'Leaf Spot',
      'Bacterial Spot',
      'Healthy',
      // Add more labels based on your model
    ];

    // Get top predictions
    final indexedProbs = probabilities
        .asMap()
        .entries
        .map((e) => {'index': e.key, 'confidence': e.value})
        .toList();

    // Sort by confidence (descending)
    indexedProbs.sort((a, b) =>
        (b['confidence'] as double).compareTo(a['confidence'] as double));

    // Return top 3 predictions
    return indexedProbs.take(3).map((entry) {
      final index = entry['index'] as int;
      final confidence = entry['confidence'] as double;
      return {
        'diseaseName': index < classLabels.length
            ? classLabels[index]
            : 'Unknown Disease',
        'confidence': confidence,
        'severity': _getSeverityFromConfidence(confidence),
      };
    }).toList();
  }

  /// Determine severity based on confidence level
  static String _getSeverityFromConfidence(double confidence) {
    if (confidence >= 0.8) return 'High';
    if (confidence >= 0.5) return 'Medium';
    return 'Low';
  }
}
```

---

## Expected Model Output

The integration expects predictions in the following format:

```dart
List<Map<String, dynamic>> predictions = [
  {
    'diseaseName': 'Early Blight',  // String
    'confidence': 0.85,              // double (0.0 to 1.0)
    'severity': 'High',              // String: 'High', 'Medium', or 'Low'
    'recommendation': '...'           // Optional: String
  },
  // ... more predictions
];
```

**Model Output Requirements:**

- **diseaseName**: Name of the detected disease
- **confidence**: Confidence score between 0.0 and 1.0
- **severity**: Severity level ('High', 'Medium', 'Low')
- **recommendation**: Optional treatment recommendation

---

## Integration with AnalysisScreen

Update `lib/ui/screens/analysis_screen.dart` to use the ML service:

```dart
import '../../services/ml_service.dart';

class _AnalysisScreenState extends State<AnalysisScreen> {
  // ... existing code ...

  Future<void> _startAnalysis() async {
    if (widget.imagePath == null) return;

    setState(() {
      _isAnalyzing = true;
      _analysisComplete = false;
      _results = [];
    });

    try {
      // Run model inference
      final predictions = await MLService.predict(widget.imagePath!);

      // Map predictions to results format
      final cropDiseases =
          AppConstants.commonDiseases[widget.cropType] ??
          AppConstants.commonDiseases['Tomato']!;

      setState(() {
        _results = predictions.map((prediction) {
          return {
            'diseaseName': prediction['diseaseName'] as String,
            'confidence': prediction['confidence'] as double,
            'severity': prediction['severity'] as String,
            'recommendation': _getRecommendation(
              prediction['diseaseName'] as String,
              prediction['severity'] as String,
            ),
          };
        }).toList();

        _isAnalyzing = false;
        _analysisComplete = true;
      });

      // Optionally save to local database
      // await LocalDB.saveAnalysis({
      //   'image_path': widget.imagePath!,
      //   'crop_type': widget.cropType ?? 'Unknown',
      //   'disease_name': predictions[0]['diseaseName'],
      //   'confidence': predictions[0]['confidence'],
      //   'analysis_date': DateTime.now().toIso8601String(),
      // });
    } catch (e) {
      setState(() {
        _isAnalyzing = false;
        _analysisComplete = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Analysis failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _getRecommendation(String diseaseName, String severity) {
    // Generate recommendation based on disease and severity
    final baseRecommendation = 'Apply appropriate treatment for $diseaseName.';

    if (severity == 'High') {
      return '$baseRecommendation Immediate action required. Remove infected leaves and apply fungicide.';
    } else if (severity == 'Medium') {
      return '$baseRecommendation Monitor closely and apply preventive treatment.';
    } else {
      return '$baseRecommendation Continue monitoring. Apply treatment if symptoms worsen.';
    }
  }

  // ... rest of the code ...
}
```

**Update main.dart** to load the model at startup:

```dart
import 'services/ml_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load TFLite model
  try {
    await MLService.loadModel();
    print('Model loaded successfully');
  } catch (e) {
    print('Failed to load model: $e');
    // Handle error - you might want to show an error screen
  }

  runApp(const SmartAgriDocApp());
}
```

---

## Troubleshooting & Optimization

### Common Issues

#### 1. Model Not Loading

**Problem:** `Interpreter.fromAsset` throws an error.

**Solutions:**

- Ensure `pubspec.yaml` includes the model in assets
- Run `flutter clean` and `flutter pub get`
- Verify model file exists at `assets/models/plant_disease_model.tflite`
- Check model file size (should be reasonable for mobile)

#### 2. Input Shape Mismatch

**Problem:** Model expects different input dimensions.

**Solutions:**

- Check model input shape: `inputTensor.shape`
- Adjust preprocessing dimensions to match model requirements
- Common sizes: 224x224, 256x256, 299x299, 384x384

#### 3. Slow Inference

**Problem:** Model inference takes too long (>2 seconds).

**Solutions:**

- Use GPU delegate (if supported):
  ```dart
  final options = InterpreterOptions();
  options.addDelegate(GpuDelegateV2());
  ```
- Quantize your model (use INT8 instead of FP32)
- Reduce model input size
- Use model optimization tools (TensorFlow Lite Model Maker)
- Run inference in isolate (background thread):

  ```dart
  import 'dart:isolate';

  static Future<List<Map<String, dynamic>>> predictInIsolate(
    String imagePath,
  ) async {
    return await compute(_runInference, imagePath);
  }

  static List<Map<String, dynamic>> _runInference(String imagePath) {
    // Inference code here
  }
  ```

#### 4. Memory Issues

**Problem:** App crashes due to memory constraints.

**Solutions:**

- Dispose interpreter when not in use
- Use smaller batch size (if batching)
- Process images in lower resolution
- Close model after inference if not frequently used

#### 5. Low Accuracy Predictions

**Problem:** Model predictions don't match expected results.

**Solutions:**

- Verify preprocessing matches training preprocessing exactly
- Check normalization range ([0,1] vs [-1,1])
- Ensure image orientation is correct
- Validate model is trained for similar crops/diseases
- Check input image quality and lighting

### Performance Optimization Tips

1. **Model Optimization:**

   - Use TensorFlow Lite Model Optimization Toolkit
   - Quantize model to INT8 for faster inference
   - Prune unnecessary model weights

2. **Preprocessing Optimization:**

   - Cache preprocessed images if needed
   - Use efficient image resizing algorithms
   - Consider preprocessing in native code for speed

3. **Memory Management:**

   - Load model once and reuse interpreter
   - Clear large image buffers after processing
   - Use `Interpreter.allocateTensors()` judiciously

4. **UI Optimization:**
   - Show loading indicator during inference
   - Run inference in background isolate
   - Cache results to avoid redundant inference

### Example: Optimized Inference with Isolate

```dart
import 'dart:isolate';
import 'package:flutter/foundation.dart';

class MLService {
  // ... existing code ...

  /// Run inference in isolate for better performance
  static Future<List<Map<String, dynamic>>> predictAsync(
    String imagePath,
  ) async {
    return await compute(_runInferenceIsolate, imagePath);
  }

  static List<Map<String, dynamic>> _runInferenceIsolate(String imagePath) {
    // Note: Interpreter cannot be passed between isolates
    // You may need to load model in isolate or use platform channels
    // This is a simplified example
    final input = preprocessImage(imagePath);
    // ... inference code ...
    return predictions;
  }
}
```

---

## Additional Resources

- [TensorFlow Lite Flutter Plugin](https://pub.dev/packages/tflite_flutter)
- [TensorFlow Lite Model Optimization](https://www.tensorflow.org/lite/performance/model_optimization)
- [Flutter Image Processing](https://pub.dev/packages/image)
- [TensorFlow Lite Model Maker](https://www.tensorflow.org/lite/models/modify/model_maker)

---

## Testing Checklist

Before deploying:

- [ ] Model loads successfully on app startup
- [ ] Image preprocessing matches model input requirements
- [ ] Inference runs without errors
- [ ] Predictions display correctly in AnalysisScreen
- [ ] Performance is acceptable (<3 seconds on average device)
- [ ] Memory usage is reasonable
- [ ] Works on both Android and iOS
- [ ] Handles errors gracefully (missing model, invalid image, etc.)
- [ ] Offline mode works (no network required)

---

## Next Steps

1. Convert your TensorFlow model to TFLite format
2. Place model file in `assets/models/`
3. Update `pubspec.yaml` with dependencies and assets
4. Implement `MLService` following this guide
5. Integrate with `AnalysisScreen`
6. Test on real devices
7. Optimize for performance and accuracy

---

**Note:** This integration guide assumes a classification model. If you're using object detection, segmentation, or other model types, adjust the preprocessing and output parsing accordingly.
