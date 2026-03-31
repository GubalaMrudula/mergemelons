import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'views/main_menu_screen.dart';
import 'constants/game_constants.dart';
import 'services/admob_service.dart';
import 'data/data_service.dart';

/// Main entry point for the Merge Melons puzzle game
/// Initializes all services, sets up global providers, and launches the app
/// Uses Riverpod for state management and ScreenUtil for responsive design
void main() async {
  // Ensure Flutter bindings are initialized for service setup
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred device orientation to portrait for optimal gameplay
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize core services before app launch
  await _initializeServices();

  // Launch app with Riverpod provider scope for state management
  runApp(
    const ProviderScope(
      child: MergeMelonsApp(),
    ),
  );
}

/// Initialize all required services for the game
/// Sets up data persistence, advertising, and other core functionality
Future<void> _initializeServices() async {
  try {
    // Initialize data service for game progress persistence
    await DataService.instance.initialize();

    // Initialize AdMob service for monetization (with error handling)
    await AdMobService.instance.initialize();
  } catch (e) {
    // Log initialization errors but don't prevent app launch
    debugPrint('Service initialization error: $e');
  }
}

/// Main application widget with global theme and navigation setup
/// Provides consistent styling and responsive design throughout the app
class MergeMelonsApp extends StatelessWidget {
  const MergeMelonsApp({super.key});

  /// Get adaptive design size based on device characteristics
  /// Returns optimal design dimensions for different device types
  Size _getAdaptiveDesignSize() {
    // Get the first view from the platform dispatcher for initial sizing
    final view = WidgetsBinding.instance.platformDispatcher.views.first;
    final size = view.physicalSize / view.devicePixelRatio;

    // Determine device type and return appropriate design size
    if (size.width > 1200) {
      // Desktop/Large tablets
      return const Size(1200, 800);
    } else if (size.width > 800) {
      // Tablets
      return const Size(800, 1024);
    } else if (size.width > 600) {
      // Large phones/Small tablets
      return const Size(600, 800);
    } else if (size.aspectRatio < 1.5) {
      // Square-ish phones (older devices)
      return const Size(375, 667);
    } else {
      // Modern phones with tall aspect ratios
      return const Size(414, 896);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      // Adaptive design size that scales with device capabilities
      designSize: _getAdaptiveDesignSize(),
      minTextAdapt: true,
      splitScreenMode: true,
      // Ensure responsive scaling on all devices
      useInheritedMediaQuery: true,
      builder: (context, child) {
        return MaterialApp(
          title: 'Merge Melons',
          debugShowCheckedModeBanner: false,

          // Global theme configuration with game colors and styles
          theme: ThemeData(
            primarySwatch: _createMaterialColor(GameConstants.primaryColor),
            primaryColor: GameConstants.primaryColor,
            colorScheme: ColorScheme.fromSeed(
              seedColor: GameConstants.primaryColor,
              brightness: Brightness.light,
            ),
            useMaterial3: true,

            // Custom font and text styling for game UI
            textTheme: TextTheme(
              displayLarge: TextStyle(
                fontSize: 32.sp,
                fontWeight: FontWeight.bold,
                color: GameConstants.primaryColor,
              ),
              titleLarge: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.w600,
                color: GameConstants.primaryColor,
              ),
              bodyLarge: TextStyle(
                fontSize: 16.sp,
                color: Colors.grey[800],
              ),
            ),

            // Elevated button theme for consistent styling
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: GameConstants.primaryColor,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: 24.w,
                  vertical: 12.h,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            ),

            // App bar theme for screens that use it
            appBarTheme: AppBarTheme(
              backgroundColor: GameConstants.primaryColor,
              foregroundColor: Colors.white,
              elevation: 0,
              centerTitle: true,
            ),
          ),

          // Start with main menu screen
          home: const MainMenuScreen(),
        );
      },
    );
  }

  /// Create MaterialColor from Color for theme compatibility
  /// Generates color swatch with different shades for Material Design
  MaterialColor _createMaterialColor(Color color) {
    List<double> strengths = <double>[.05];
    final Map<int, Color> swatch = <int, Color>{};
    final int r = color.red, g = color.green, b = color.blue;

    for (int i = 1; i < 10; i++) {
      strengths.add(0.1 * i);
    }

    for (final double strength in strengths) {
      final double ds = 0.5 - strength;
      swatch[(strength * 1000).round()] = Color.fromRGBO(
        r + ((ds < 0 ? r : (255 - r)) * ds).round(),
        g + ((ds < 0 ? g : (255 - g)) * ds).round(),
        b + ((ds < 0 ? b : (255 - b)) * ds).round(),
        1,
      );
    }

    return MaterialColor(color.value, swatch);
  }
}
