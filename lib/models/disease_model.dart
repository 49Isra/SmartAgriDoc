/// Disease model representing plant disease information
class DiseaseModel {
  final String name;
  final String description;
  final List<String> symptoms;
  final List<String> treatment;
  final List<String> prevention;
  final String severity;

  const DiseaseModel({
    required this.name,
    required this.description,
    required this.symptoms,
    required this.treatment,
    required this.prevention,
    this.severity = 'Medium',
  });

  /// Get severity color based on severity level
  String get severityColor {
    switch (severity.toLowerCase()) {
      case 'high':
        return 'High';
      case 'low':
        return 'Low';
      default:
        return 'Medium';
    }
  }
}
