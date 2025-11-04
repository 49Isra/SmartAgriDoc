import '../models/disease_model.dart';

/// Database of plant disease information
class DiseaseInfo {
  /// Get disease information by name
  static DiseaseModel? getDiseaseInfo(String diseaseName) {
    return _diseaseDatabase[diseaseName.toLowerCase()];
  }

  /// Get all available diseases
  static List<String> getAvailableDiseases() {
    return _diseaseDatabase.keys.toList();
  }

  /// Disease information database
  static final Map<String, DiseaseModel> _diseaseDatabase = {
    'early blight': DiseaseModel(
      name: 'Early Blight',
      description:
          'Early blight is a common fungal disease affecting tomatoes and potatoes. It appears as dark brown spots with concentric rings on leaves.',
      symptoms: [
        'Dark brown spots with concentric rings on leaves',
        'Yellowing of older leaves',
        'Leaf drop and defoliation',
        'Brown lesions on stems',
        'Fruit rot near the stem end',
      ],
      treatment: [
        'Apply fungicides containing chlorothalonil or mancozeb',
        'Remove and destroy infected leaves immediately',
        'Increase spacing between plants for better air circulation',
        'Apply copper-based fungicides as preventive measure',
        'Use organic fungicides like neem oil',
      ],
      prevention: [
        'Rotate crops annually',
        'Use disease-resistant varieties',
        'Maintain proper plant spacing (18-24 inches)',
        'Water at the base, avoid overhead watering',
        'Remove infected plant debris from garden',
        'Apply mulch to prevent soil splash',
      ],
      severity: 'High',
    ),
    'late blight': DiseaseModel(
      name: 'Late Blight',
      description:
          'Late blight is a devastating fungal disease that can quickly destroy entire crops. It thrives in cool, wet conditions.',
      symptoms: [
        'Water-soaked lesions on leaves',
        'White fungal growth on underside of leaves',
        'Brown spots that spread rapidly',
        'Dark lesions on stems',
        'Complete plant collapse in severe cases',
      ],
      treatment: [
        'Apply fungicides containing chlorothalonil immediately',
        'Remove and destroy all infected plants',
        'Improve air circulation around plants',
        'Reduce humidity by spacing plants further apart',
        'Apply systemic fungicides for severe infections',
      ],
      prevention: [
        'Plant disease-resistant varieties',
        'Avoid overhead watering',
        'Use drip irrigation instead',
        'Remove volunteer plants',
        'Practice crop rotation',
        'Monitor weather conditions and apply preventive fungicides',
      ],
      severity: 'High',
    ),
    'leaf spot': DiseaseModel(
      name: 'Leaf Spot',
      description:
          'Leaf spot diseases are caused by various fungi and bacteria. They appear as small, circular spots on leaves.',
      symptoms: [
        'Small circular or irregular spots on leaves',
        'Spots may be brown, black, or yellow',
        'Leaves may turn yellow and drop',
        'Spots can merge and form larger lesions',
      ],
      treatment: [
        'Remove infected leaves promptly',
        'Apply fungicides containing copper or sulfur',
        'Improve air circulation',
        'Avoid wetting leaves when watering',
        'Use organic treatments like baking soda solution',
      ],
      prevention: [
        'Water plants at the base',
        'Maintain good air circulation',
        'Remove fallen leaves and debris',
        'Use disease-free seeds',
        'Avoid overhead irrigation',
        'Apply preventive fungicides early in season',
      ],
      severity: 'Medium',
    ),
    'leaf mold': DiseaseModel(
      name: 'Leaf Mold',
      description:
          'Leaf mold is a fungal disease that affects the leaves, causing yellowing and mold growth.',
      symptoms: [
        'Yellow patches on upper leaf surface',
        'Grayish-white mold on lower leaf surface',
        'Leaves may curl and die',
        'Reduced plant vigor',
      ],
      treatment: [
        'Remove infected leaves',
        'Apply fungicides containing chlorothalonil',
        'Improve ventilation',
        'Reduce humidity around plants',
        'Use biological fungicides',
      ],
      prevention: [
        'Ensure proper spacing between plants',
        'Maintain low humidity in greenhouse',
        'Use fans to improve air circulation',
        'Water early in the day',
        'Remove plant debris regularly',
      ],
      severity: 'Medium',
    ),
    'bacterial spot': DiseaseModel(
      name: 'Bacterial Spot',
      description:
          'Bacterial spot is caused by Xanthomonas bacteria. It creates small, water-soaked spots that become brown and scabby.',
      symptoms: [
        'Small, water-soaked spots on leaves',
        'Spots turn brown and become scabby',
        'Spots may have yellow halos',
        'Fruit lesions that are raised and rough',
      ],
      treatment: [
        'Apply copper-based bactericides',
        'Remove severely infected leaves',
        'Avoid working with wet plants',
        'Use antibiotics for severe cases (streptomycin)',
        'Improve plant spacing',
      ],
      prevention: [
        'Use disease-free seeds',
        'Avoid overhead watering',
        'Practice crop rotation',
        'Remove infected plant debris',
        'Sanitize tools between uses',
        'Choose resistant varieties when available',
      ],
      severity: 'High',
    ),
    'powdery mildew': DiseaseModel(
      name: 'Powdery Mildew',
      description:
          'Powdery mildew is a fungal disease that appears as white, powdery spots on leaves and stems.',
      symptoms: [
        'White, powdery spots on leaves',
        'Yellowing and curling of leaves',
        'Stunted plant growth',
        'Premature leaf drop',
      ],
      treatment: [
        'Apply fungicides containing sulfur or potassium bicarbonate',
        'Use neem oil as organic treatment',
        'Remove severely infected leaves',
        'Improve air circulation',
        'Apply milk solution (1:9 ratio with water)',
      ],
      prevention: [
        'Ensure adequate spacing between plants',
        'Water at the base, not on leaves',
        'Maintain good air circulation',
        'Avoid overhead watering',
        'Plant in sunny locations',
        'Choose resistant varieties',
      ],
      severity: 'Medium',
    ),
    'healthy': DiseaseModel(
      name: 'Healthy',
      description:
          'The plant appears to be healthy with no visible signs of disease.',
      symptoms: [
        'No visible disease symptoms',
        'Normal leaf color and growth',
        'No spots or lesions',
        'Vigorous plant growth',
      ],
      treatment: [
        'Continue current care practices',
        'Monitor for early signs of disease',
        'Maintain proper watering schedule',
        'Apply preventive measures',
      ],
      prevention: [
        'Maintain proper watering schedule',
        'Provide adequate sunlight',
        'Fertilize appropriately',
        'Monitor for pests regularly',
        'Practice good garden hygiene',
        'Keep plants well-spaced',
      ],
      severity: 'Low',
    ),
  };
}
