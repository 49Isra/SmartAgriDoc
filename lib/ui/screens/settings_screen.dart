import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/constants/app_constants.dart';
import '../widgets/info_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _dataPrivacyEnabled = true;
  bool _offlineModeEnabled = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          // Profile Section
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Profile',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                radius: 30,
                child: Icon(
                  Icons.person,
                  size: 32,
                  color: theme.colorScheme.primary,
                ),
              ),
              title: const Text('Farmer Profile'),
              subtitle: const Text('Tap to view/edit profile'),
              trailing: Icon(
                Icons.chevron_right,
                color: theme.colorScheme.onSurface.withOpacity(0.4),
              ),
              onTap: () {
                _showProfileDialog(context);
              },
            ),
          ),

          const SizedBox(height: 8),

          // Appearance Section
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Appearance',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SwitchListTile(
              title: const Text('Dark Mode'),
              subtitle: Text(themeProvider.isDarkMode ? 'Enabled' : 'Disabled'),
              value: themeProvider.isDarkMode,
              onChanged: (value) {
                themeProvider.setTheme(value);
              },
              secondary: Icon(
                themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                color: theme.colorScheme.primary,
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Privacy & Security Section
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Privacy & Security',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SwitchListTile(
              title: const Text('Data Privacy'),
              subtitle: const Text('Keep all data stored locally on device'),
              value: _dataPrivacyEnabled,
              onChanged: (value) {
                setState(() {
                  _dataPrivacyEnabled = value;
                });
              },
              secondary: Icon(
                Icons.privacy_tip,
                color: theme.colorScheme.primary,
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Offline Mode Section
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Offline Mode',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SwitchListTile(
              title: const Text('Offline Mode'),
              subtitle: const Text('Enable offline-first functionality'),
              value: _offlineModeEnabled,
              onChanged: (value) {
                setState(() {
                  _offlineModeEnabled = value;
                });
              },
              secondary: Icon(
                Icons.cloud_off,
                color: theme.colorScheme.primary,
              ),
            ),
          ),

          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: theme.colorScheme.primary.withOpacity(0.1),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: theme.colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Offline Mode Info',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'SmartAgriDoc works completely offline. All analysis '
                          'is performed locally on your device. No internet '
                          'connection required.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Storage Section
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Storage',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          InfoCard(
            title: 'Clear Analysis History',
            subtitle: 'Remove all stored analysis data',
            icon: Icons.delete_outline,
            iconColor: Colors.red,
            onTap: () {
              _showClearHistoryDialog(context);
            },
          ),

          const SizedBox(height: 8),

          // About Section
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'About',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          InfoCard(
            title: AppConstants.appName,
            subtitle: 'Version 1.0.0',
            icon: Icons.info,
          ),

          InfoCard(
            title: 'Privacy Policy',
            subtitle: 'Learn how we handle your data',
            icon: Icons.privacy_tip,
            onTap: () {
              _showPrivacyDialog(context);
            },
          ),

          InfoCard(
            title: 'Terms of Service',
            subtitle: 'Read our terms and conditions',
            icon: Icons.description,
            onTap: () {
              _showTermsDialog(context);
            },
          ),

          InfoCard(
            title: 'Contact Support',
            subtitle: 'Get help and support',
            icon: Icons.support_agent,
            onTap: () {
              _showContactDialog(context);
            },
          ),

          const SizedBox(height: 24),

          // Footer
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'SmartAgriDoc - Empowering farmers with AI',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  void _showProfileDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Profile'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(radius: 40, child: Icon(Icons.person, size: 40)),
            SizedBox(height: 16),
            Text('Farmer Profile'),
            SizedBox(height: 8),
            Text(
              'Profile management will be available in a future update.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showClearHistoryDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear History'),
        content: const Text(
          'Are you sure you want to delete all analysis history? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              // Placeholder for clearing history
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('History cleared successfully')),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: const SingleChildScrollView(
          child: Text(
            'SmartAgriDoc respects your privacy. All image analysis is performed '
            'locally on your device. We do not collect or transmit any personal data '
            'or images to external servers.\n\n'
            'Analysis history is stored locally on your device and can be cleared '
            'at any time through the settings.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showTermsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Terms of Service'),
        content: const SingleChildScrollView(
          child: Text(
            'By using SmartAgriDoc, you agree to the following terms:\n\n'
            '1. The app provides AI-powered suggestions for educational purposes.\n'
            '2. Always consult with agricultural experts for critical decisions.\n'
            '3. We are not responsible for crop losses or damages.\n'
            '4. Use the app at your own discretion and risk.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showContactDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Contact Support'),
        content: const Text(
          'For support, questions, or feedback:\n\n'
          'Email: support@smartagridoc.com\n'
          'Phone: +1 (555) 123-4567\n\n'
          'We typically respond within 24 hours.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
