import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../constants/game_constants.dart';
import '../viewmodels/game_viewmodel.dart';
import '../services/admob_service.dart';
import 'game_screen.dart';

/// Main menu screen that serves as the entry point to the game
/// Features attractive UI, player statistics, and navigation options
/// Includes AdMob integration and settings access
class MainMenuScreen extends ConsumerStatefulWidget {
  const MainMenuScreen({super.key});

  @override
  ConsumerState<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends ConsumerState<MainMenuScreen>
    with TickerProviderStateMixin {
  late AnimationController _titleAnimationController;
  late AnimationController _buttonAnimationController;
  late Animation<double> _titleAnimation;
  late Animation<double> _buttonAnimation;

  @override
  void initState() {
    super.initState();

    // Initialize animations for engaging entrance effects
    _titleAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _buttonAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    // Create slide and fade animations for smooth UI entrance
    _titleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _titleAnimationController,
      curve: Curves.elasticOut,
    ));

    _buttonAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _buttonAnimationController,
      curve: const Interval(0.3, 1.0, curve: Curves.easeOutCubic),
    ));

    // Start entrance animations
    _titleAnimationController.forward();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        _buttonAnimationController.forward();
      }
    });

    // Initialize AdMob service for monetization
    _initializeAds();
  }

  @override
  void dispose() {
    _titleAnimationController.dispose();
    _buttonAnimationController.dispose();
    super.dispose();
  }

  /// Initialize AdMob advertising service
  /// Sets up banner and interstitial ads for revenue generation
  Future<void> _initializeAds() async {
    await AdMobService.instance.initialize();
  }

  @override
  Widget build(BuildContext context) {
    final playerData = ref.watch(playerDataProvider);

    return Scaffold(
      backgroundColor: GameConstants.backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height -
                  MediaQuery.of(context).padding.top -
                  MediaQuery.of(context).padding.bottom,
            ),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    GameConstants.backgroundColor,
                    GameConstants.backgroundColor.withOpacity(0.8),
                    GameConstants.secondaryColor.withOpacity(0.3),
                  ],
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Animated title section with game branding
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 20.h),
                    child: AnimatedBuilder(
                      animation: _titleAnimation,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(0, (1 - _titleAnimation.value) * 50.h),
                          child: Opacity(
                            opacity: _titleAnimation.value.clamp(0.0, 1.0),
                            child: _buildTitleSection(),
                          ),
                        );
                      },
                    ),
                  ),

                  // Player statistics display
                  Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 24.w, vertical: 10.h),
                    child: _buildStatsSection(playerData),
                  ),

                  // Main action buttons with staggered animations
                  Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
                    child: AnimatedBuilder(
                      animation: _buttonAnimation,
                      builder: (context, child) {
                        return Transform.translate(
                          offset:
                              Offset(0, (1 - _buttonAnimation.value) * 30.h),
                          child: Opacity(
                            opacity: _buttonAnimation.value.clamp(0.0, 1.0),
                            child: _buildMenuButtons(),
                          ),
                        );
                      },
                    ),
                  ),

                  // AdMob banner ad at bottom (only on mobile platforms)
                  if (!kIsWeb) _buildBannerAd(),

                  SizedBox(height: 16.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Build the animated title section with game logo and tagline
  /// Creates visual identity and attracts player attention
  Widget _buildTitleSection() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Game logo/icon
        Container(
          width: 120.w,
          height: 120.h,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [
                GameConstants.primaryColor,
                GameConstants.secondaryColor,
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: GameConstants.primaryColor.withOpacity(0.3),
                blurRadius: 20.r,
                spreadRadius: 5.r,
              ),
            ],
          ),
          child: Icon(
            Icons.sports_basketball,
            size: 60.sp,
            color: Colors.white,
          ),
        ),

        SizedBox(height: 24.h),

        // Game title
        Text(
          'Merge Melons',
          style: TextStyle(
            fontSize: 48.sp,
            fontWeight: FontWeight.bold,
            color: GameConstants.primaryColor,
            shadows: [
              Shadow(
                color: Colors.black.withOpacity(0.1),
                offset: Offset(0, 2.h),
                blurRadius: 4.r,
              ),
            ],
          ),
        ),

        SizedBox(height: 8.h),

        // Game tagline
        Text(
          'Drop, Merge, Score!',
          style: TextStyle(
            fontSize: 18.sp,
            color: GameConstants.primaryColor.withOpacity(0.8),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  /// Build player statistics section showing progress and achievements
  /// Motivates continued play by displaying accomplishments
  Widget _buildStatsSection(dynamic playerData) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Row(
        children: [
          // High score display
          Expanded(
            child: _buildStatItem(
              icon: Icons.star,
              label: 'High Score',
              value: playerData.highScore.toString(),
              color: Colors.amber[700] ?? Colors.orange,
            ),
          ),

          Container(
            width: 1.w,
            height: 40.h,
            color: Colors.grey[300],
          ),

          // Games played counter
          Expanded(
            child: _buildStatItem(
              icon: Icons.sports_esports,
              label: 'Games Played',
              value: playerData.totalGamesPlayed.toString(),
              color: GameConstants.primaryColor,
            ),
          ),

          Container(
            width: 1.w,
            height: 40.h,
            color: Colors.grey[300],
          ),

          // Total merges achieved
          Expanded(
            child: _buildStatItem(
              icon: Icons.merge_type,
              label: 'Total Merges',
              value: playerData.totalMelonsMerged.toString(),
              color: GameConstants.secondaryColor,
            ),
          ),
        ],
      ),
    );
  }

  /// Build individual statistic item with icon and value
  /// Provides clear visual hierarchy for player achievements
  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(
          icon,
          color: color,
          size: 24.sp,
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 10.sp,
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  /// Build main menu buttons for navigation
  /// Provides access to all game features and options
  Widget _buildMenuButtons() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 32.w),
      child: Column(
        children: [
          // Play button - main action
          _buildMenuButton(
            label: 'Play',
            icon: Icons.play_arrow,
            color: GameConstants.primaryColor,
            onPressed: _startGame,
          ),

          SizedBox(height: 16.h),

          // Secondary action buttons in a row
          Row(
            children: [
              // Settings button
              Expanded(
                child: _buildMenuButton(
                  label: 'Settings',
                  icon: Icons.settings,
                  color: Colors.grey[600] ?? Colors.grey,
                  onPressed: _openSettings,
                ),
              ),

              SizedBox(width: 16.w),

              // Leaderboard button
              Expanded(
                child: _buildMenuButton(
                  label: 'Scores',
                  icon: Icons.leaderboard,
                  color: Colors.orange,
                  onPressed: _openLeaderboard,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build individual menu button with consistent styling
  /// Provides tactile feedback and clear visual hierarchy
  Widget _buildMenuButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 16.h),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 8.r,
                offset: Offset(0, 4.h),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: Colors.white,
                size: 24.sp,
              ),
              SizedBox(width: 8.w),
              Text(
                label,
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build AdMob banner ad widget
  /// Provides revenue stream while maintaining good UX
  Widget _buildBannerAd() {
    final bannerAd = AdMobService.instance.bannerAd;

    if (bannerAd != null) {
      return Container(
        alignment: Alignment.center,
        width: bannerAd.size.width.toDouble(),
        height: bannerAd.size.height.toDouble(),
        child: AdWidget(ad: bannerAd),
      );
    }

    return const SizedBox.shrink();
  }

  /// Navigate to game screen and initialize new game
  /// Starts fresh game session with clean state
  void _startGame() {
    final gameViewModel = ref.read(gameViewModelProvider.notifier);
    gameViewModel.startNewGame();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const GameScreen(),
      ),
    );
  }

  /// Open settings screen for user preferences
  /// Allows customization of sound, graphics, and controls
  void _openSettings() {
    // TODO: Implement settings screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Settings coming soon!')),
    );
  }

  /// Open leaderboard screen for score comparison
  /// Shows local high scores and achievements
  void _openLeaderboard() {
    // TODO: Implement leaderboard screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Leaderboard coming soon!')),
    );
  }
}
