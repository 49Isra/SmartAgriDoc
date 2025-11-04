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
  /// These must match the exact order of your model's output classes
  static const List<String> _classLabels = [
    'Tomato - Bacterial Spot', // 0
    'Tomato - Early Blight', // 1
    'Tomato - Late Blight', // 2
    'Tomato - Leaf Mold', // 3
    'Tomato - Septoria Leaf Spot', // 4
    'Tomato - Spider Mites', // 5
    'Tomato - Target Spot', // 6
    'Tomato - Mosaic Virus', // 7
    'Tomato - Yellow Leaf Curl Virus', // 8
    'Tomato - Healthy', // 9
    'Potato - Early Blight', // 10
    'Potato - Late Blight', // 11
    'Potato - Healthy', // 12
    'Pepper - Bacterial Spot', // 13
    'Pepper - Healthy', // 14
    'Corn - Cercospora Leaf Spot', // 15
    'Corn - Common Rust', // 16
    'Corn - Northern Leaf Blight', // 17
    'Corn - Healthy', // 18
    'Grape - Black Rot', // 19
    'Grape - Esca', // 20
    'Grape - Leaf Blight', // 21
    'Grape - Healthy', // 22
    'Apple - Apple Scab', // 23
    'Apple - Black Rot', // 24
    'Apple - Cedar Apple Rust', // 25
    'Apple - Healthy', // 26
    'Cherry - Powdery Mildew', // 27
    'Cherry - Healthy', // 28
    'Peach - Bacterial Spot', // 29
    'Peach - Healthy', // 30
    'Strawberry - Leaf Scorch', // 31
    'Strawberry - Healthy', // 32
    'Orange - Haunglongbing', // 33
    'Soybean - Healthy', // 34
    'Squash - Powdery Mildew', // 35
    'Raspberry - Healthy', // 36
    'Blueberry - Healthy', // 37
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
      // Preprocess image
      final input = ImageProcessor.preprocessImage(imagePath);

      // Get input and output tensor information
      final inputTensor = _interpreter!.getInputTensor(0);
      final outputTensor = _interpreter!.getOutputTensor(0);

      // Prepare input buffer
      final inputBuffer = input.reshape(inputTensor.shape);

      // Prepare output buffer
      final outputShape = outputTensor.shape;
      final outputSize = outputShape.reduce((a, b) => a * b);
      final outputBuffer = List.filled(outputSize, 0.0).reshape(outputShape);

      // Run inference
      _interpreter!.run(inputBuffer, outputBuffer);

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
  /// Model outputs probability distribution, use argmax to get predicted class
  static List<PredictionResult> _parsePredictions(List output) {
    // Extract probability distribution [batch_size, num_classes]
    // Output shape: [1, num_classes] - we take the first batch
    final probabilities = output[0] as List;

    // Debug: Print output shape and first few values
    print('Model output shape: [${output.length}, ${probabilities.length}]');
    print('Expected 38 classes, got ${probabilities.length}');
    if (probabilities.length != 38) {
      print(
        '⚠️ WARNING: Model output has ${probabilities.length} classes, expected 38!',
      );
    }

    // Convert probabilities to List<double> and find argmax (index with max probability)
    final probList = probabilities.map((p) => p as double).toList();

    // Find argmax - index with highest probability (equivalent to tf.argmax)
    double maxProb = probList[0];
    int argmaxIndex = 0;
    for (int i = 1; i < probList.length; i++) {
      if (probList[i] > maxProb) {
        maxProb = probList[i];
        argmaxIndex = i;
      }
    }

    // Debug: Print top prediction
    print(
      'Top prediction: Index $argmaxIndex, Confidence: ${(maxProb * 100).toStringAsFixed(2)}%, Label: ${argmaxIndex < _classLabels.length ? _classLabels[argmaxIndex] : "OUT OF RANGE"}',
    );

    // Create indexed list of [index, confidence] for all classes
    final indexedProbs = probList
        .asMap()
        .entries
        .map((e) => {'index': e.key, 'confidence': e.value})
        .toList();

    // Sort by confidence (descending) to get top predictions
    indexedProbs.sort(
      (a, b) =>
          (b['confidence'] as double).compareTo(a['confidence'] as double),
    );

    // Get top 3 predictions
    final topPredictions = indexedProbs.take(3).map((entry) {
      final index = entry['index'] as int;
      final confidence = entry['confidence'] as double;

      // Get disease name from class labels
      String diseaseName;
      if (index >= 0 && index < _classLabels.length) {
        diseaseName = _classLabels[index];
      } else {
        // Fallback if index is out of range
        diseaseName = 'Unknown Disease (Class $index)';
      }

      return PredictionResult(
        diseaseName: diseaseName,
        confidence: confidence,
        severity: PredictionResult.getSeverityFromConfidence(confidence),
      );
    }).toList();

    return topPredictions;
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
