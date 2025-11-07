import 'dart:io';
import 'package:flutter/material.dart';
import '../../routes/app_routes.dart';
import '../../services/plant_disease_service.dart';
import '../../models/prediction_result.dart';
import '../../data/disease_info.dart';
import '../../data/local_db.dart';
import '../widgets/confidence_bar.dart';
import '../widgets/custom_button.dart';

class AnalysisScreen extends StatefulWidget {
  final String? imagePath;

  const AnalysisScreen({super.key, this.imagePath});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  bool _isAnalyzing = false;
  bool _analysisComplete = false;
  PredictionResult? _result; // Changed to single result
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // Auto-start analysis if image is provided
    if (widget.imagePath != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _startAnalysis();
      });
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _startAnalysis() async {
    if (widget.imagePath == null) return;

    setState(() {
      _isAnalyzing = true;
      _analysisComplete = false;
      _result = null;
      _errorMessage = null;
    });

    try {
      // Ensure model is loaded
      if (!PlantDiseaseService.isLoaded) {
        await PlantDiseaseService.loadModel();
      }

      // Validate image file
      final imageFile = File(widget.imagePath!);
      if (!await imageFile.exists()) {
        throw Exception('Image file not found');
      }

      // Run model inference
      final predictions = await PlantDiseaseService.predict(widget.imagePath!);

      if (predictions.isEmpty) {
        throw Exception('No predictions returned from model');
      }

      // Take only the top prediction
      final topPrediction = predictions.first;

      // Parse the full label to extract crop and disease
      final parsedInfo = _parseLabel(topPrediction.diseaseName);

      // Get disease info for lookup
      final diseaseInfo = DiseaseInfo.getDiseaseInfo(parsedInfo['disease']!);

      // Generate recommendation
      final recommendation = _getRecommendation(
        parsedInfo['disease']!,
        parsedInfo['crop']!,
        topPrediction.confidence,
        topPrediction.severity,
        diseaseInfo,
      );

      final enhancedResult = PredictionResult(
        diseaseName: topPrediction.diseaseName, // Keep full label
        confidence: topPrediction.confidence,
        severity: topPrediction.severity,
        recommendation: recommendation,
        timestamp: topPrediction.timestamp,
      );

      // Save to local database
      try {
        await LocalDB.saveAnalysis({
          'image_path': widget.imagePath!,
          'crop_type': parsedInfo['crop']!,
          'disease_name': parsedInfo['disease']!,
          'full_label': enhancedResult.diseaseName,
          'confidence': enhancedResult.confidence,
          'severity': enhancedResult.severity,
          'analysis_date': DateTime.now().toIso8601String(),
          'recommendations': enhancedResult.recommendation ?? '',
        });
      } catch (e) {
        print('Failed to save analysis: $e');
      }

      setState(() {
        _result = enhancedResult;
        _isAnalyzing = false;
        _analysisComplete = true;
      });
    } catch (e, stackTrace) {
      print('Analysis error: $e');
      print('Stack trace: $stackTrace');

      setState(() {
        _isAnalyzing = false;
        _analysisComplete = false;
        _errorMessage = 'Analysis failed: ${e.toString()}';
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_errorMessage!),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: _startAnalysis,
            ),
          ),
        );
      }
    }
  }

  /// Parse the full label into crop and disease components
  Map<String, String> _parseLabel(String fullLabel) {
    String crop = '';
    String disease = '';

    // Handle parentheses case: "Corn (maize) healthy"
    if (fullLabel.contains('(') && fullLabel.contains(')')) {
      final parts = fullLabel.split(')');
      if (parts.length >= 2) {
        // Extract crop: everything before and including parentheses
        crop = parts[0].trim() + ')';
        crop = crop.replaceAll('(', '').replaceAll(')', '').trim();

        // Extract disease: everything after parentheses
        disease = parts[1].trim();
      }
    } else {
      // Simple case: "Tomato Early blight"
      final words = fullLabel.split(' ');
      if (words.isNotEmpty) {
        crop = words[0];
        if (words.length > 1) {
          disease = words.sublist(1).join(' ');
        } else {
          disease = 'Unknown';
        }
      }
    }

    // Capitalize properly
    if (crop.isNotEmpty) {
      crop = crop[0].toUpperCase() + crop.substring(1).toLowerCase();
    }
    if (disease.isNotEmpty) {
      disease = disease[0].toUpperCase() + disease.substring(1);
    }

    return {'crop': crop, 'disease': disease, 'full': fullLabel};
  }

  String _getRecommendation(
    String diseaseName,
    String cropType,
    double confidence,
    String severity,
    dynamic diseaseInfo,
  ) {
    // Check if it's a healthy plant
    if (diseaseName.toLowerCase().contains('healthy')) {
      return 'Great news! Your $cropType plant appears healthy. Continue with regular care and monitoring.';
    }

    // Use disease info if available
    if (diseaseInfo != null && diseaseInfo.treatment.isNotEmpty) {
      final treatments = diseaseInfo.treatment.take(3).toList();
      String recommendation = treatments.join('. ');

      // Add confidence-based advice
      if (confidence < 70) {
        recommendation +=
            '\n\nNote: Confidence is below 70%. Consider taking another photo in better lighting for confirmation.';
      }

      return recommendation;
    }

    // Fallback recommendations based on severity
    String baseRecommendation = 'Treatment for $diseaseName in $cropType:';

    switch (severity.toLowerCase()) {
      case 'high':
        return '$baseRecommendation\n'
            '• Immediate action required\n'
            '• Remove and destroy infected leaves\n'
            '• Apply appropriate fungicide or pesticide\n'
            '• Isolate affected plants\n'
            '• Consult an agricultural expert';

      case 'medium':
        return '$baseRecommendation\n'
            '• Monitor plants daily\n'
            '• Improve air circulation\n'
            '• Apply preventive treatment\n'
            '• Remove affected leaves if spreading\n'
            '• Adjust watering schedule';

      case 'low':
      default:
        return '$baseRecommendation\n'
            '• Continue monitoring\n'
            '• Maintain good plant hygiene\n'
            '• Ensure proper spacing\n'
            '• Apply treatment if symptoms worsen\n'
            '• Keep the area clean';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analysis Result'),
        actions: [
          if (_analysisComplete)
            IconButton(
              icon: const Icon(Icons.share),
              tooltip: 'Share Results',
              onPressed: () {
                // Implement share functionality
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Share feature coming soon!')),
                );
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image Preview
            if (widget.imagePath != null)
              Hero(
                tag: 'analysis_image_${widget.imagePath}',
                child: Container(
                  height: 250,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.file(
                      File(widget.imagePath!),
                      fit: BoxFit.cover,
                      width: double.infinity,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[300],
                          child: const Center(
                            child: Icon(Icons.broken_image, size: 48),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 24),

            // Analysis Status
            if (_isAnalyzing)
              _buildAnalyzingWidget(theme)
            else if (_errorMessage != null)
              _buildErrorWidget(theme)
            else if (_analysisComplete && _result != null)
              _buildResultWidget(theme)
            else
              CustomButton(
                text: 'Start Analysis',
                icon: Icons.play_arrow,
                onPressed: _startAnalysis,
                width: double.infinity,
              ),
          ],
        ),
      ),
      floatingActionButton: _analysisComplete
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.pushReplacementNamed(context, AppRoutes.imageInput);
              },
              icon: const Icon(Icons.camera_alt),
              label: const Text('Analyze Another'),
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
            )
          : null,
    );
  }

  Widget _buildAnalyzingWidget(ThemeData theme) {
    return Column(
      children: [
        CircularProgressIndicator(
          color: theme.colorScheme.primary,
          strokeWidth: 3,
        ),
        const SizedBox(height: 16),
        Text('Analyzing leaf image...', style: theme.textTheme.bodyLarge),
        const SizedBox(height: 8),
        Text(
          'Identifying crop and disease',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorWidget(ThemeData theme) {
    return Card(
      color: Colors.red.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 8),
            Text(
              'Analysis Error',
              style: theme.textTheme.titleMedium?.copyWith(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            CustomButton(
              text: 'Try Again',
              icon: Icons.refresh,
              onPressed: _startAnalysis,
              width: double.infinity,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultWidget(ThemeData theme) {
    if (_result == null) {
      return _buildNoDetectionCard(theme);
    }

    final parsedInfo = _parseLabel(_result!.diseaseName);
    final diseaseInfo = DiseaseInfo.getDiseaseInfo(parsedInfo['disease']!);
    final isHealthy = parsedInfo['disease']!.toLowerCase().contains('healthy');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Text(
          'Detection Result',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),

        // Main Result Card
        Card(
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Severity Badge
                if (!isHealthy)
                  Align(
                    alignment: Alignment.topRight,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _getSeverityColor(
                          _result!.severity,
                        ).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${_result!.severity.toUpperCase()} SEVERITY',
                        style: TextStyle(
                          color: _getSeverityColor(_result!.severity),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                // Crop type
                Row(
                  children: [
                    Icon(
                      Icons.agriculture,
                      size: 20,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Crop: ${parsedInfo['crop']}',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Disease name
                Row(
                  children: [
                    Icon(
                      isHealthy
                          ? Icons.check_circle
                          : Icons.warning_amber_rounded,
                      size: 24,
                      color: isHealthy ? Colors.green : Colors.orange,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isHealthy ? 'Healthy Plant' : parsedInfo['disease']!,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: isHealthy ? Colors.green : null,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Confidence bar
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Confidence Level',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ConfidenceBar(
                      confidence: _result!.confidence,
                      showPercentage: true,
                    ),
                  ],
                ),

                // Recommendation
                if (_result!.recommendation != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: theme.colorScheme.primary.withOpacity(0.2),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.lightbulb,
                              size: 20,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Recommendations',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _result!.recommendation!,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],

                // View detailed info button
                if (!isHealthy) ...[
                  const SizedBox(height: 16),
                  CustomButton(
                    text: diseaseInfo != null
                        ? 'View Detailed Treatment Info'
                        : 'View General Treatment Info',
                    icon: Icons.medical_information_outlined,
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.cropInfo,
                        arguments: {
                          'cropType': parsedInfo['crop'],
                          'diseaseName': parsedInfo['disease'],
                        },
                      );
                    },
                    width: double.infinity,
                    backgroundColor: theme.colorScheme.primary,
                  ),
                ],
              ],
            ),
          ),
        ),

        const SizedBox(height: 24),

        // Important Note Card
        _buildImportantNoteCard(theme),
      ],
    );
  }

  Widget _buildNoDetectionCard(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.help_outline,
              size: 64,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Unable to detect disease',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'The image quality may need improvement. Please try again with better lighting.',
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImportantNoteCard(ThemeData theme) {
    return Card(
      color: Colors.blue.withOpacity(0.05),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue.shade700, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Important Note',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'This AI-powered analysis automatically identifies both the crop type and disease from the leaf image. '
              'For critical decisions, always consult with an agricultural expert or agronomist.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.blue.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getSeverityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.yellow.shade700;
      default:
        return Colors.grey;
    }
  }
}
