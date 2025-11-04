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
  final String? cropType;

  const AnalysisScreen({super.key, this.imagePath, this.cropType});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  bool _isAnalyzing = false;
  bool _analysisComplete = false;
  List<PredictionResult> _results = [];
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

  Future<void> _startAnalysis() async {
    if (widget.imagePath == null) return;

    setState(() {
      _isAnalyzing = true;
      _analysisComplete = false;
      _results = [];
      _errorMessage = null;
    });

    try {
      // Ensure model is loaded
      if (!PlantDiseaseService.isLoaded) {
        await PlantDiseaseService.loadModel();
      }

      // Run model inference
      final predictions = await PlantDiseaseService.predict(widget.imagePath!);

      // Enhance predictions with disease info and recommendations
      final enhancedResults = predictions.map((prediction) {
        // Extract disease name from full label (e.g., "Tomato - Early Blight" -> "Early Blight")
        final diseaseNameParts = prediction.diseaseName.split(' - ');
        final diseaseName = diseaseNameParts.length > 1
            ? diseaseNameParts[1]
            : prediction.diseaseName;

        final diseaseInfo = DiseaseInfo.getDiseaseInfo(diseaseName);
        final recommendation = _getRecommendation(
          diseaseName,
          prediction.severity,
          diseaseInfo,
        );

        return PredictionResult(
          diseaseName: prediction.diseaseName, // Keep full name for display
          confidence: prediction.confidence,
          severity: prediction.severity,
          recommendation: recommendation,
          timestamp: prediction.timestamp,
        );
      }).toList();

      // Save to local database
      if (enhancedResults.isNotEmpty) {
        try {
          await LocalDB.saveAnalysis({
            'image_path': widget.imagePath!,
            'crop_type': widget.cropType ?? 'Unknown',
            'disease_name': enhancedResults[0].diseaseName,
            'confidence': enhancedResults[0].confidence,
            'analysis_date': DateTime.now().toIso8601String(),
            'recommendations': enhancedResults[0].recommendation ?? '',
          });
        } catch (e) {
          print('Failed to save analysis: $e');
        }
      }

      setState(() {
        _results = enhancedResults;
        _isAnalyzing = false;
        _analysisComplete = true;
      });
    } catch (e) {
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
          ),
        );
      }
    }
  }

  String _getRecommendation(
    String diseaseName,
    String severity,
    dynamic diseaseInfo,
  ) {
    if (diseaseInfo != null && diseaseInfo.treatment.isNotEmpty) {
      final treatments = diseaseInfo.treatment.take(3).join('. ');
      return treatments;
    }

    // Fallback recommendations
    final baseRecommendation = 'Apply appropriate treatment for $diseaseName.';

    if (severity == 'High') {
      return '$baseRecommendation Immediate action required. Remove infected leaves and apply fungicide.';
    } else if (severity == 'Medium') {
      return '$baseRecommendation Monitor closely and apply preventive treatment.';
    } else {
      return '$baseRecommendation Continue monitoring. Apply treatment if symptoms worsen.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Analysis Results')),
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
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 16),

            // Crop Type Badge
            if (widget.cropType != null)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.agriculture,
                      size: 16,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      widget.cropType!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 24),

            // Analysis Status
            if (_isAnalyzing)
              Column(
                children: [
                  CircularProgressIndicator(
                    color: theme.colorScheme.primary,
                    strokeWidth: 3,
                  ),
                  const SizedBox(height: 16),
                  Text('Analyzing image...', style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 8),
                  Text(
                    'This may take a few seconds',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                ],
              )
            else if (_errorMessage != null)
              Card(
                color: Colors.red.withOpacity(0.1),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Icon(Icons.error_outline, size: 48, color: Colors.red),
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
              )
            else if (_analysisComplete)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Detection Results',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Top ${_results.length} predictions',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Results List
                  if (_results.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            Icon(
                              Icons.check_circle_outline,
                              size: 64,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No diseases detected!',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Your plant appears to be healthy.',
                              style: theme.textTheme.bodyMedium,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ..._results.asMap().entries.map((entry) {
                      final index = entry.key;
                      final result = entry.value;
                      final diseaseInfo = DiseaseInfo.getDiseaseInfo(
                        result.diseaseName,
                      );

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Rank badge
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.primary
                                          .withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      '#${index + 1}',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: theme.colorScheme.primary,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _getSeverityColor(
                                        result.severity,
                                      ).withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      result.severity.toUpperCase(),
                                      style: TextStyle(
                                        color: _getSeverityColor(
                                          result.severity,
                                        ),
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              // Disease name
                              Text(
                                result.diseaseName,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              // Confidence bar
                              ConfidenceBar(
                                confidence: result.confidence,
                                showPercentage: true,
                              ),
                              if (result.recommendation != null) ...[
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.primary
                                        .withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        Icons.lightbulb_outline,
                                        size: 16,
                                        color: theme.colorScheme.primary,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          result.recommendation!,
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              const SizedBox(height: 12),
                              // View treatment info button
                              if (diseaseInfo != null)
                                CustomButton(
                                  text: 'View Treatment Info',
                                  icon: Icons.info_outline,
                                  onPressed: () {
                                    Navigator.pushNamed(
                                      context,
                                      AppRoutes.cropInfo,
                                      arguments: {
                                        'diseaseName': result.diseaseName,
                                      },
                                    );
                                  },
                                  width: double.infinity,
                                  isOutlined: true,
                                ),
                            ],
                          ),
                        ),
                      );
                    }),

                  const SizedBox(height: 24),

                  // Additional Info Card
                  Card(
                    color: theme.colorScheme.primary.withOpacity(0.1),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Important Note',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'These results are based on AI analysis. For accurate diagnosis, consult with an agricultural expert.',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              )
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

  Color _getSeverityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.yellow;
      default:
        return Colors.grey;
    }
  }
}
