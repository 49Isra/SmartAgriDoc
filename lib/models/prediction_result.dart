/// Prediction result from model inference
class PredictionResult {
  final String diseaseName;
  final double confidence;
  final String severity;
  final String? recommendation;
  final DateTime timestamp;

  PredictionResult({
    required this.diseaseName,
    required this.confidence,
    required this.severity,
    this.recommendation,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  /// Get confidence as percentage string
  String get confidencePercentage {
    return '${(confidence * 100).toStringAsFixed(1)}%';
  }

  /// Determine severity based on confidence
  static String getSeverityFromConfidence(double confidence) {
    if (confidence >= 0.8) return 'High';
    if (confidence >= 0.5) return 'Medium';
    return 'Low';
  }

  /// Convert to map for database storage
  Map<String, dynamic> toMap() {
    return {
      'diseaseName': diseaseName,
      'confidence': confidence,
      'severity': severity,
      'recommendation': recommendation,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  /// Create from map (for database retrieval)
  factory PredictionResult.fromMap(Map<String, dynamic> map) {
    return PredictionResult(
      diseaseName: map['diseaseName'] as String,
      confidence: map['confidence'] as double,
      severity: map['severity'] as String,
      recommendation: map['recommendation'] as String?,
      timestamp: DateTime.parse(map['timestamp'] as String),
    );
  }
}
