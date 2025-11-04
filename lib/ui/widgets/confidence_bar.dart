import 'package:flutter/material.dart';

/// Widget to display confidence level as a progress bar
class ConfidenceBar extends StatelessWidget {
  final double confidence;
  final double? height;
  final Color? color;
  final bool showPercentage;

  const ConfidenceBar({
    super.key,
    required this.confidence,
    this.height,
    this.color,
    this.showPercentage = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percentage = (confidence * 100).clamp(0.0, 100.0);
    final barColor = color ?? _getColorFromConfidence(confidence, theme);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Confidence',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            if (showPercentage)
              Text(
                '${percentage.toStringAsFixed(1)}%',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: barColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: confidence.clamp(0.0, 1.0),
            minHeight: height ?? 8,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
          ),
        ),
      ],
    );
  }

  Color _getColorFromConfidence(double confidence, ThemeData theme) {
    if (confidence >= 0.8) {
      return Colors.green; // High confidence
    } else if (confidence >= 0.5) {
      return Colors.orange; // Medium confidence
    } else {
      return Colors.red; // Low confidence
    }
  }
}
