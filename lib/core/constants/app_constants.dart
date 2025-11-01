class AppConstants {
  // App Information
  static const String appName = 'SmartAgriDoc';
  static const String appTagline = 'AI-Powered Plant Disease Detection';

  // Image Constants
  static const double maxImageSizeMB = 10.0;
  static const List<String> supportedImageFormats = ['jpg', 'jpeg', 'png'];

  // Database Constants
  static const String databaseName = 'smart_agridoc.db';
  static const int databaseVersion = 1;

  // Dummy Data - Crop Types
  static const List<String> cropTypes = [
    'Tomato',
    'Potato',
    'Corn',
    'Wheat',
    'Rice',
    'Cotton',
    'Soybean',
  ];

  // Dummy Data - Common Diseases
  static const Map<String, List<String>> commonDiseases = {
    'Tomato': ['Early Blight', 'Late Blight', 'Leaf Spot', 'Bacterial Spot'],
    'Potato': ['Potato Blight', 'Common Scab', 'Blackleg', 'Fusarium Wilt'],
    'Corn': [
      'Northern Leaf Blight',
      'Common Rust',
      'Gray Leaf Spot',
      'Anthracnose',
    ],
  };

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double defaultBorderRadius = 12.0;
  static const double cardElevation = 2.0;
}
