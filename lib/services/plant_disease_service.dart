import 'package:flutter/foundation.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import '../models/prediction_result.dart';
import '../utils/image_processor.dart';

/// Service for plant disease detection using TensorFlow Lite
class PlantDiseaseService {
  static Interpreter? _interpreter;
  static bool _isLoaded = false;
  static bool _isLoading = false;

  /// Model path in assets
  static const String _modelPath = 'assets/models/plant_disease_model.tflite';

  /// Disease class labels - 38 classes matching PlantVillage dataset
  /// IMPORTANT: These must match the exact order from your labels.txt file
  static const List<String> _classLabels = [
    'Apple Apple scab',
    'Apple Black rot',
    'Apple Cedar apple rust',
    'Apple healthy',
    'Blueberry healthy',
    'Cherry (including sour) Powdery mildew',
    'Cherry (including sour) healthy',
    'Corn (maize) Cercospora leaf spot Gray leaf spot',
    'Corn (maize) Common rust',
    'Corn (maize) Northern Leaf Blight',
    'Corn (maize) healthy',
    'Grape Black rot',
    'Grape Esca (Black Measles)',
    'Grape Leaf blight (Isariopsis Leaf Spot)',
    'Grape healthy',
    'Orange Haunglongbing (Citrus greening)',
    'Peach Bacterial spot',
    'Peach healthy',
    'Pepper bell Bacterial spot',
    'Pepper bell healthy',
    'Potato Early blight',
    'Potato Late blight',
    'Potato healthy',
    'Raspberry healthy',
    'Soybean healthy',
    'Squash Powdery mildew',
    'Strawberry Leaf scorch',
    'Strawberry healthy',
    'Tomato Bacterial spot',
    'Tomato Early blight',
    'Tomato Late blight',
    'Tomato Leaf Mold',
    'Tomato Septoria leaf spot',
    'Tomato Spider mites Two-spotted spider mite',
    'Tomato Target Spot',
    'Tomato Tomato Yellow Leaf Curl Virus',
    'Tomato Tomato mosaic virus',
    'Tomato healthy',
  ];

  /// Load the TFLite model from assets
  static Future<void> loadModel() async {
    if (_isLoaded || _isLoading) return;

    _isLoading = true;

    try {
      // Use default interpreter options
      final options = InterpreterOptions();

      // Optional: Enable GPU delegate for better performance
      // Uncomment if your device supports it
      // try {
      //   options.addDelegate(GpuDelegateV2());
      // } catch (e) {
      //   print('GPU delegate not available: $e');
      // }

      // Load model from assets
      _interpreter = await Interpreter.fromAsset(_modelPath, options: options);

      // Allocate tensors
      _interpreter!.allocateTensors();

      _isLoaded = true;
      _isLoading = false;

      print('Model loaded successfully');
      print('Input shape: ${_interpreter!.getInputTensor(0).shape}');
      print('Output shape: ${_interpreter!.getOutputTensor(0).shape}');
    } catch (e) {
      _isLoading = false;
      print('Error loading model: $e');
      rethrow;
    }
  }

  /// Check if model is loaded
  static bool get isLoaded => _isLoaded;

  /// Check if model is currently loading
  static bool get isLoading => _isLoading;

  /// Run inference on an image
  /// Returns list of predictions sorted by confidence (highest first)
  static Future<List<PredictionResult>> predict(String imagePath) async {
    if (!_isLoaded || _interpreter == null) {
      throw Exception('Model not loaded. Call loadModel() first.');
    }

    try {
      // Preprocess image (returns [1, 128, 128, 3])
      final input = ImageProcessor.preprocessImage(imagePath);

      // Get input and output tensor information
      final inputTensor = _interpreter!.getInputTensor(0);
      final outputTensor = _interpreter!.getOutputTensor(0);

      print('Input tensor shape: ${inputTensor.shape}');
      print('Output tensor shape: ${outputTensor.shape}');

      // Prepare output buffer for [1, 38] shape
      var outputBuffer = List.filled(1, List.filled(38, 0.0));

      // Run inference
      _interpreter!.run(input, outputBuffer);

      // Parse predictions
      final predictions = _parsePredictions(outputBuffer);

      return predictions;
    } catch (e) {
      print('Error during inference: $e');
      rethrow;
    }
  }

  /// Run inference in isolate for better performance
  static Future<List<PredictionResult>> predictAsync(String imagePath) async {
    return await compute(_runInferenceIsolate, imagePath);
  }

  /// Isolate function for inference (must be top-level or static)
  static Future<List<PredictionResult>> _runInferenceIsolate(
    String imagePath,
  ) async {
    // Note: In isolate, we need to load model separately
    // For simplicity, we'll use the main isolate approach
    // For production, consider using platform channels or
    // keeping model in main isolate and passing processed input
    return predict(imagePath);
  }

  /// Parse model output to extract predictions
  /// Model outputs probability distribution over 38 classes
  static List<PredictionResult> _parsePredictions(dynamic output) {
    // Debug: Check output structure
    print('Raw output type: ${output.runtimeType}');

    // The output from TFLite is typically a List<List<double>> for batch predictions
    // Shape: [batch_size, num_classes] = [1, 38]
    List<double> probabilities;

    if (output is List) {
      if (output.isNotEmpty && output[0] is List) {
        // Standard format: [[probabilities]]
        probabilities = List<double>.from(
          output[0].map((e) => (e as num).toDouble()),
        );
      } else {
        // Direct format: [probabilities]
        probabilities = List<double>.from(
          output.map((e) => (e as num).toDouble()),
        );
      }
    } else {
      throw Exception('Unexpected output format: ${output.runtimeType}');
    }

    // Debug: Print output info
    print('Number of classes: ${probabilities.length}');
    if (probabilities.length != 38) {
      print('⚠️ WARNING: Expected 38 classes, got ${probabilities.length}');
    }

    // Print first 5 probabilities for debugging
    print(
      'First 5 probabilities: ${probabilities.take(5).map((p) => p.toStringAsFixed(4)).join(", ")}',
    );

    // Find the index with highest probability (argmax)
    double maxProb = 0.0;
    int maxIndex = 0;
    for (int i = 0; i < probabilities.length; i++) {
      if (probabilities[i] > maxProb) {
        maxProb = probabilities[i];
        maxIndex = i;
      }
    }

    // Debug: Print top prediction
    print(
      'Top prediction: Index $maxIndex, Confidence: ${(maxProb * 100).toStringAsFixed(2)}%',
    );
    if (maxIndex < _classLabels.length) {
      print('Disease: ${_classLabels[maxIndex]}');
    }

    // Create list of all predictions with their indices and confidences
    List<Map<String, dynamic>> allPredictions = [];
    for (int i = 0; i < probabilities.length && i < _classLabels.length; i++) {
      allPredictions.add({
        'index': i,
        'confidence': probabilities[i],
        'disease': _classLabels[i],
      });
    }

    // Sort by confidence (highest first)
    allPredictions.sort(
      (a, b) =>
          (b['confidence'] as double).compareTo(a['confidence'] as double),
    );

    // Get top 3 predictions
    final topPredictions = allPredictions.take(3).map((pred) {
      return PredictionResult(
        diseaseName: pred['disease'] as String,
        confidence: pred['confidence'] as double,
        severity: PredictionResult.getSeverityFromConfidence(
          pred['confidence'] as double,
        ),
      );
    }).toList();

    // Debug: Print top 3 predictions
    print('Top 3 predictions:');
    for (var i = 0; i < topPredictions.length; i++) {
      final pred = topPredictions[i];
      print(
        '  ${i + 1}. ${pred.diseaseName}: ${(pred.confidence * 100).toStringAsFixed(2)}%',
      );
    }

    return topPredictions;
  }

  /// Load class labels from labels.txt file
  /// Call this if you want to load labels dynamically from file
  static Future<List<String>> loadLabelsFromFile() async {
    try {
      // This would load from your labels.txt file
      // For now, using the hardcoded list above
      //
      // final labelsData = await rootBundle.loadString('assets/labels.txt');
      // return labelsData.split('\n').where((l) => l.isNotEmpty).toList();

      return _classLabels;
    } catch (e) {
      print('Error loading labels: $e');
      return _classLabels; // Fall back to hardcoded labels
    }
  }

  /// Dispose of the interpreter
  static void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _isLoaded = false;
    _isLoading = false;
  }

  /// Get model input shape
  static List<int>? getInputShape() {
    if (_interpreter == null) return null;
    return _interpreter!.getInputTensor(0).shape;
  }

  /// Get model output shape
  static List<int>? getOutputShape() {
    if (_interpreter == null) return null;
    return _interpreter!.getOutputTensor(0).shape;
  }
}
