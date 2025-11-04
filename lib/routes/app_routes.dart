import 'package:flutter/material.dart';
import '../ui/screens/home_screen.dart';
import '../ui/screens/image_input_screen.dart';
import '../ui/screens/analysis_screen.dart';
import '../ui/screens/crop_info_screen.dart';
import '../ui/screens/settings_screen.dart';

class AppRoutes {
  static const String home = '/';
  static const String imageInput = '/image-input';
  static const String analysis = '/analysis';
  static const String cropInfo = '/crop-info';
  static const String settings = '/settings';

  static Route<dynamic> generateRoute(RouteSettings routeSettings) {
    final routeName = routeSettings.name;

    if (routeName == home) {
      return MaterialPageRoute(builder: (_) => const HomeScreen());
    } else if (routeName == imageInput) {
      return MaterialPageRoute(builder: (_) => const ImageInputScreen());
    } else if (routeName == analysis) {
      final args = routeSettings.arguments as Map<String, dynamic>?;
      return MaterialPageRoute(
        builder: (_) => AnalysisScreen(
          imagePath: args?['imagePath'] as String?,
          cropType: args?['cropType'] as String?,
        ),
      );
    } else if (routeName == cropInfo) {
      final args = routeSettings.arguments as Map<String, dynamic>?;
      return MaterialPageRoute(
        builder: (_) => CropInfoScreen(
          cropType: args?['cropType'] as String?,
          diseaseName: args?['diseaseName'] as String?,
        ),
      );
    } else if (routeName == settings) {
      return MaterialPageRoute(builder: (_) => const SettingsScreen());
    } else {
      return MaterialPageRoute(
        builder: (_) => Scaffold(
          body: Center(
            child: Text('No route defined for ${routeSettings.name}'),
          ),
        ),
      );
    }
  }
}
