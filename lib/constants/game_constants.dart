import 'package:flutter/material.dart';

/// Game constants and configuration values.
/// Physics simulation runs in a fixed coordinate space (gameWidth × gameHeight).
/// GameBoard uses LayoutBuilder to scale this space to fill actual screen area.
class GameConstants {
  // Fixed physics simulation dimensions — independent of device screen size.
  // GameBoard LayoutBuilder maps these to actual pixels via scale factors.
  static const double gameWidth = 400.0;
  static const double gameHeight = 700.0;
  static const double wallThickness = 10.0;
  static const double dropLineHeight = gameHeight * 0.2; // 140.0
  static const double gameOverLineHeight = gameHeight * 0.05; // 35.0

  // Physics
  static const double gravity = 1300.0; // pixels per second squared
  static const double friction = 0.3;
  static const double restitution = 0.2;
  static const double mergeDistance = 5.0;

  // UI
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration mergeAnimationDuration = Duration(milliseconds: 500);
  static const double borderRadius = 12.0;

  // Colors
  static const Color primaryColor = Color(0xFF2E7D32);
  static const Color secondaryColor = Color(0xFF81C784);
  static const Color backgroundColor = Color(0xFFF1F8E9);
  static const Color wallColor = Color(0xFF5D4037);
  static const Color dropLineColor = Color(0xFFFF5722);
  static const Color gameOverLineColor = Color(0xFFF44336);

  // Melon Colors - 10-tier system
  static const Map<int, Color> melonColors = {
    0: Color(0xFFE91E63), // Cherry      - Tier 1  Pink-Red
    1: Color(0xFFF44336), // Strawberry  - Tier 2  Red
    2: Color(0xFF9C27B0), // Grape       - Tier 3  Purple
    3: Color(0xFFFF9800), // Orange      - Tier 4  Orange
    4: Color(0xFF4CAF50), // Apple       - Tier 5  Green
    5: Color(0xFFCDDC39), // Pear        - Tier 6  Lime
    6: Color(0xFFFF8A65), // Peach       - Tier 7  Salmon/Peach
    7: Color(0xFFFFC107), // Pineapple   - Tier 8  Amber
    8: Color(0xFF795548), // Coconut     - Tier 9  Brown
    9: Color(0xFF1B5E20), // Watermelon  - Tier 10 Dark Green
  };

  // Storage Keys
  static const String playerDataKey = 'player_data';
  static const String gameStateKey = 'game_state';
  static const String settingsKey = 'settings';

  // AdMob
  static const String bannerAdUnitId =
      'ca-app-pub-3940256099942544/6300978111'; // Test ID
  static const String interstitialAdUnitId =
      'ca-app-pub-3940256099942544/1033173712'; // Test ID

  // Game Settings - Updated for GDD compliance
  static const int maxMelonsOnScreen = 50;
  static const int gameOverThreshold = 5; // seconds above game over line
  static const double dropDelaySeconds = 1.0;
  static const List<int> nextMelonTypes = [
    0,
    1,
    2
  ]; // Only Cherry, Grape, Orange spawnable (GDD: "initial few tiers")
}
