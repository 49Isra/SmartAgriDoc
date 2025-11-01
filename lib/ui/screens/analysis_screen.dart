import 'dart:io';
import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../routes/app_routes.dart';
import '../widgets/result_tile.dart';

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
  List<Map<String, dynamic>> _results = [];

  @override
  void initState() {
    super.initState();
    // Auto-start analysis if image is provided
    if (widget.imagePath != null) {
      _startAnalysis();
    }
  }

  Future<void> _startAnalysis() async {
    setState(() {
      _isAnalyzing = true;
      _analysisComplete = false;
    });

    // Simulate analysis delay (placeholder for actual AI model)
    await Future.delayed(const Duration(seconds: 2));

    // Dummy analysis results
    final cropDiseases =
        AppConstants.commonDiseases[widget.cropType] ??
        AppConstants.commonDiseases['Tomato']!;

    setState(() {
      _results = [
        {
          'diseaseName': cropDiseases[0],
          'confidence': 0.85,
          'severity': 'High',
          'recommendation':
              'Apply fungicide immediately. Remove infected leaves. Increase spacing between plants.',
        },
        {
          'diseaseName': cropDiseases.length > 1
              ? cropDiseases[1]
              : cropDiseases[0],
          'confidence': 0.62,
          'severity': 'Medium',
          'recommendation':
              'Monitor plant closely. Apply preventive treatment.',
        },
      ];
      _isAnalyzing = false;
      _analysisComplete = true;
    });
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
              Container(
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
                  CircularProgressIndicator(color: theme.colorScheme.primary),
                  const SizedBox(height: 16),
                  Text('Analyzing image...', style: theme.textTheme.bodyLarge),
                ],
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
                    ..._results.map(
                      (result) => ResultTile(
                        diseaseName: result['diseaseName'] as String,
                        confidence: result['confidence'] as double,
                        severity: result['severity'] as String,
                        recommendation: result['recommendation'] as String?,
                      ),
                    ),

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
                            'These results are based on visual analysis. For accurate diagnosis, consult with an agricultural expert.',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              )
            else
              ElevatedButton.icon(
                onPressed: _startAnalysis,
                icon: const Icon(Icons.play_arrow),
                label: const Text('Start Analysis'),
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
              label: const Text('Try Another Image'),
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
            )
          : null,
    );
  }
}
