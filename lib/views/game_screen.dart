import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../viewmodels/game_viewmodel.dart';
import '../widgets/game_board.dart';
import '../constants/game_constants.dart';
import '../models/game_state.dart';
import '../models/melon.dart';

/// Main game screen that orchestrates all game UI components.
/// Displays the HUD (score, goal, level), the physics game board,
/// and the next-melon preview below. Riverpod watches state changes.
class GameScreen extends ConsumerWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameViewModelProvider);
    final gameViewModel = ref.read(gameViewModelProvider.notifier);

    // ScreenUtilInit is already initialised in main.dart — use .sp/.w/.h directly.
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Background gradient similar to the reference
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF7EC5F8),
                      Color(0xFFE6C3FF),
                    ],
                  ),
                ),
              ),
            ),

            // Main layout
            Column(
              children: [
                SizedBox(height: 6.h),
                _buildTopHud(context, gameState),
                SizedBox(height: 8.h),

                // Gameplay container and boundaries
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14.w),
                    child: ClipRRect(
                      borderRadius:
                          BorderRadius.circular(GameConstants.borderRadius),
                      child: Container(
                        color: Colors.white,
                        child: GameBoard(
                          gameState: gameState,
                          onDropMelon: gameViewModel.dropMelon,
                          onDropPositionUpdate:
                              gameViewModel.updateDropPosition,
                        ),
                      ),
                    ),
                  ),
                ),

                // Bottom power-up UI (knife / weight / shuffle)
                _buildBottomPowerUps(context),
                SizedBox(height: 10.h),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopHud(BuildContext context, GameState gameState) {
    final bestValue = gameState.melons.isEmpty
        ? 0
        : gameState.melons
            .map((m) => m.type.value)
            .reduce((a, b) => a > b ? a : b);
    final goalValue = gameState.goalMelonType.value;
    final progress = goalValue <= 0
        ? 0.0
        : (bestValue / goalValue).clamp(0.0, 1.0).toDouble();

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 14.w),
      child: SizedBox(
        height: 64.h,
        child: Stack(
          children: [
            // GOAL (top-left)
            Align(
              alignment: Alignment.centerLeft,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'GOAL',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      shadows: const [
                        Shadow(color: Colors.black26, blurRadius: 6),
                      ],
                    ),
                  ),
                  SizedBox(height: 6.h),
                  SizedBox(
                    width: 34.w,
                    height: 34.w,
                    child: Image.asset(
                      gameState.goalMelonType.assetPath,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Container(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Score (center)
            Align(
              alignment: Alignment.topCenter,
              child: Text(
                '${gameState.score}',
                style: TextStyle(
                  fontSize: 36.sp,
                  fontWeight: FontWeight.w900,
                  color: Colors.yellow[200],
                  shadows: const [
                    Shadow(color: Colors.black38, blurRadius: 10),
                  ],
                ),
              ),
            ),

            // Progress bar (top-right)
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: EdgeInsets.only(right: 48.w, top: 6.h),
                child: Container(
                  width: 120.w,
                  height: 16.h,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10.r),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: Colors.transparent,
                      valueColor:
                          const AlwaysStoppedAnimation(Color(0xFFE040FB)),
                      minHeight: 16.h,
                    ),
                  ),
                ),
              ),
            ),

            // Level badge (top-right corner)
            Align(
              alignment: Alignment.topRight,
              child: Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFE040FB),
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    '${gameState.currentLevel}',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomPowerUps(BuildContext context) {
    Widget powerUp(IconData icon, String count) {
      return Container(
        width: 74.w,
        height: 54.h,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          children: [
            Center(
              child: Icon(icon, size: 26.sp, color: const Color(0xFF2B2B2B)),
            ),
            Positioned(
              right: 8.w,
              bottom: 6.h,
              child: Container(
                width: 22.w,
                height: 22.w,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF5B7CFF),
                ),
                child: Center(
                  child: Text(
                    count,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 10.h),
      child: Container(
        height: 78.h,
        decoration: BoxDecoration(
          color: const Color(0xFF51C7C7).withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(18.r),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            powerUp(Icons.content_cut, '1'),
            powerUp(Icons.fitness_center, '1'),
            powerUp(Icons.autorenew, '1'),
          ],
        ),
      ),
    );
  }
}

/// Game over dialog that appears when player loses
/// Shows final score, high score, and options to restart or quit
/// Includes encouraging messages and play statistics
class GameOverDialog extends ConsumerWidget {
  final int finalScore;
  final int highScore;
  final bool isNewRecord;

  const GameOverDialog({
    super.key,
    required this.finalScore,
    required this.highScore,
    required this.isNewRecord,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameViewModel = ref.read(gameViewModelProvider.notifier);

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.r),
      ),
      title: Column(
        children: [
          // Celebration icon for new high scores
          Icon(
            isNewRecord ? Icons.celebration : Icons.sports_esports,
            size: 48.sp,
            color: isNewRecord ? Colors.amber : GameConstants.primaryColor,
          ),
          SizedBox(height: 8.h),
          Text(
            isNewRecord ? 'New High Score!' : 'Game Over',
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.bold,
              color:
                  isNewRecord ? Colors.amber[700] : GameConstants.primaryColor,
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Display final score with emphasis
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: GameConstants.backgroundColor,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Column(
              children: [
                Text(
                  'Final Score',
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: Colors.grey[600],
                  ),
                ),
                Text(
                  finalScore.toString(),
                  style: TextStyle(
                    fontSize: 32.sp,
                    fontWeight: FontWeight.bold,
                    color: GameConstants.primaryColor,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          // Show high score for context
          Text(
            'High Score: $highScore',
            style: TextStyle(
              fontSize: 16.sp,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
      actions: [
        // Option to start a new game
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            gameViewModel.startNewGame();
          },
          child: Text(
            'Play Again',
            style: TextStyle(
              fontSize: 16.sp,
              color: GameConstants.primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        // Option to return to main menu
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            Navigator.of(context).pop();
          },
          child: Text(
            'Main Menu',
            style: TextStyle(
              fontSize: 16.sp,
              color: Colors.grey[600],
            ),
          ),
        ),
      ],
    );
  }
}
