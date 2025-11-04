import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../data/disease_info.dart';

class CropInfoScreen extends StatefulWidget {
  final String? cropType;
  final String? diseaseName;

  const CropInfoScreen({super.key, this.cropType, this.diseaseName});

  @override
  State<CropInfoScreen> createState() => _CropInfoScreenState();
}

class _CropInfoScreenState extends State<CropInfoScreen> {
  String? _selectedCrop;
  Map<String, bool> _expandedCrops = {};

  @override
  void initState() {
    super.initState();
    _selectedCrop = widget.cropType;

    // If disease name is provided, show disease info directly
    if (widget.diseaseName != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final diseaseInfo = DiseaseInfo.getDiseaseInfo(widget.diseaseName!);
        if (diseaseInfo != null) {
          _showDiseaseInfo(context, widget.diseaseName!, '');
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // If specific crop selected, show its details
    if (_selectedCrop != null) {
      return _buildCropDetailView(context, _selectedCrop!, theme);
    }

    // Show ListView of all crops
    return Scaffold(
      appBar: AppBar(title: const Text('Crop Information')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: AppConstants.cropTypes.length,
        itemBuilder: (context, index) {
          final crop = AppConstants.cropTypes[index];
          final diseases = AppConstants.commonDiseases[crop] ?? [];
          final isExpanded = _expandedCrops[crop] ?? false;

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ExpansionTile(
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                child: Icon(
                  Icons.agriculture,
                  color: theme.colorScheme.primary,
                ),
              ),
              title: Text(
                crop,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text('${diseases.length} common diseases'),
              trailing: Icon(
                isExpanded ? Icons.expand_less : Icons.expand_more,
                color: theme.colorScheme.primary,
              ),
              initiallyExpanded: isExpanded,
              onExpansionChanged: (expanded) {
                setState(() {
                  _expandedCrops[crop] = expanded;
                });
              },
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Common Diseases',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...diseases.map(
                        (disease) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: InkWell(
                            onTap: () =>
                                _showDiseaseInfo(context, disease, crop),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.warning_amber_rounded,
                                  size: 16,
                                  color: Colors.orange,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    disease,
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right,
                                  size: 16,
                                  color: theme.colorScheme.onSurface
                                      .withOpacity(0.4),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildCareTips(context, theme),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCropDetailView(
    BuildContext context,
    String crop,
    ThemeData theme,
  ) {
    final diseases = AppConstants.commonDiseases[crop] ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Text('$crop Information'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            setState(() {
              _selectedCrop = null;
            });
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Crop Header Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(
                      Icons.agriculture,
                      size: 64,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      crop,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Common Diseases Section
            Text(
              'Common Diseases',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            if (diseases.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'No disease information available for $crop.',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              )
            else
              ...diseases.map(
                (disease) => Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: theme.colorScheme.primary.withOpacity(
                        0.1,
                      ),
                      child: Icon(
                        Icons.warning_amber_rounded,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    title: Text(
                      disease,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      'Tap to learn more about prevention and treatment',
                      style: theme.textTheme.bodySmall,
                    ),
                    trailing: Icon(
                      Icons.chevron_right,
                      color: theme.colorScheme.onSurface.withOpacity(0.4),
                    ),
                    onTap: () {
                      _showDiseaseInfo(context, disease, crop);
                    },
                  ),
                ),
              ),

            const SizedBox(height: 24),

            // General Care Tips
            Text(
              'General Care Tips',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            _buildCareTips(context, theme),
          ],
        ),
      ),
    );
  }

  Widget _buildCareTips(BuildContext context, ThemeData theme) {
    final tips = [
      {
        'icon': Icons.water_drop,
        'text': 'Water regularly but avoid overwatering',
      },
      {'icon': Icons.wb_sunny, 'text': 'Ensure adequate sunlight exposure'},
      {
        'icon': Icons.bug_report,
        'text': 'Monitor for pests and diseases regularly',
      },
      {'icon': Icons.eco, 'text': 'Use organic fertilizers when possible'},
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: tips.asMap().entries.map((entry) {
            final index = entry.key;
            final tip = entry.value;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Icon(
                        tip['icon'] as IconData,
                        color: theme.colorScheme.primary,
                        size: 24,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          tip['text'] as String,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
                if (index < tips.length - 1) const Divider(),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showDiseaseInfo(BuildContext context, String disease, String crop) {
    final diseaseInfo = DiseaseInfo.getDiseaseInfo(disease);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  disease,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (crop.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Common in $crop',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                ],
                if (diseaseInfo != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    diseaseInfo.description,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
                const SizedBox(height: 24),
                if (diseaseInfo != null) ...[
                  _buildInfoSection(
                    context,
                    'Symptoms',
                    diseaseInfo.symptoms.map((s) => '• $s').join('\n'),
                  ),
                  const SizedBox(height: 16),
                  _buildInfoSection(
                    context,
                    'Prevention',
                    diseaseInfo.prevention.map((p) => '• $p').join('\n'),
                  ),
                  const SizedBox(height: 16),
                  _buildInfoSection(
                    context,
                    'Treatment',
                    diseaseInfo.treatment.map((t) => '• $t').join('\n'),
                  ),
                ] else ...[
                  _buildInfoSection(
                    context,
                    'Symptoms',
                    '• Brown spots on leaves\n• Yellowing of foliage\n• Wilting in advanced stages\n• Reduced yield',
                  ),
                  const SizedBox(height: 16),
                  _buildInfoSection(
                    context,
                    'Prevention',
                    '• Rotate crops regularly\n• Use disease-resistant varieties\n• Maintain proper spacing\n• Remove infected plants promptly',
                  ),
                  const SizedBox(height: 16),
                  _buildInfoSection(
                    context,
                    'Treatment',
                    '• Apply recommended fungicides\n• Improve air circulation\n• Adjust watering schedule\n• Consult agricultural expert for severe cases',
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoSection(BuildContext context, String title, String content) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 8),
        Text(content, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}
