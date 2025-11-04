import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'core/constants/app_constants.dart';
import 'routes/app_routes.dart';
import 'ui/screens/home_screen.dart';
import 'services/plant_disease_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load TFLite model in background
  try {
    await PlantDiseaseService.loadModel();
    print('Model loaded successfully');
  } catch (e) {
    print('Failed to load model: $e');
    // App will still run, but analysis will show error
  }

  runApp(const SmartAgriDocApp());
}

class SmartAgriDocApp extends StatelessWidget {
  const SmartAgriDocApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            initialRoute: AppRoutes.home,
            onGenerateRoute: AppRoutes.generateRoute,
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
