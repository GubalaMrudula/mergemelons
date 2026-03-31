import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../models/game_state.dart';
import '../constants/game_constants.dart';

/// Game controls widget that provides action buttons for gameplay
/// Includes pause, restart, and other utility functions
/// Features responsive design and visual feedback for user interactions
class GameControls extends StatelessWidget {
  final GameState gameState;
  final VoidCallback onNewGame;
  final VoidCallback onPause;
  final VoidCallback? onSettings;
  final VoidCallback? onLeaderboard;

  const GameControls({
    super.key,
    required this.gameState,
    required this.onNewGame,
    required this.onPause,
    this.onSettings,
    this.onLeaderboard,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8.r,
            offset: Offset(0, -2.h),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // New Game button - always available for fresh start
          _buildControlButton(
            icon: Icons.refresh,
            label: 'New Game',
            color: GameConstants.primaryColor,
            onPressed: () => _showNewGameConfirmation(context),
          ),

          // Pause/Resume button - only during active gameplay
          if (gameState.status == GameStatus.playing ||
              gameState.status == GameStatus.paused)
            _buildControlButton(
              icon: gameState.status == GameStatus.playing
                  ? Icons.pause
                  : Icons.play_arrow,
              label:
                  gameState.status == GameStatus.playing ? 'Pause' : 'Resume',
              color: Colors.orange,
              onPressed: onPause,
            ),

          // Settings button - access game preferences
          if (onSettings != null)
            _buildControlButton(
              icon: Icons.settings,
              label: 'Settings',
              color: Colors.grey[600] ?? Colors.grey,
              onPressed: onSettings!,
            ),

          // Leaderboard button - view high scores
          if (onLeaderboard != null)
            _buildControlButton(
              icon: Icons.leaderboard,
              label: 'Scores',
              color: Colors.amber[700] ?? Colors.orange,
              onPressed: onLeaderboard!,
            ),
        ],
      ),
    );
  }

  /// Build individual control button with consistent styling
  /// Provides tactile feedback and clear visual hierarchy
  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: color.withOpacity(0.3),
              width: 1.w,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: color,
                size: 24.sp,
              ),
              SizedBox(height: 4.h),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10.sp,
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Show confirmation dialog before starting new game
  /// Prevents accidental loss of current game progress
  void _showNewGameConfirmation(BuildContext context) {
    // If game is over, start new game immediately
    if (gameState.isGameOver) {
      onNewGame();
      return;
    }

    // Otherwise, show confirmation dialog
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          title: Text(
            'Start New Game?',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: GameConstants.primaryColor,
            ),
          ),
          content: Text(
            'This will end your current game and start fresh. Your current score is ${gameState.score}.',
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.grey[700],
            ),
          ),
          actions: [
            // Cancel button
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.grey[600],
                ),
              ),
            ),
            // Confirm button
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                onNewGame();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: GameConstants.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              child: Text(
                'New Game',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Quick action floating button for emergency actions
/// Provides quick access to pause or restart during intense gameplay
/// Positioned for easy thumb access during one-handed play
class QuickActionButton extends StatefulWidget {
  final VoidCallback onPressed;
  final IconData icon;
  final Color color;
  final String tooltip;

  const QuickActionButton({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.color,
    required this.tooltip,
  });

  @override
  State<QuickActionButton> createState() => _QuickActionButtonState();
}

class _QuickActionButtonState extends State<QuickActionButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    // Initialize pulse animation for attention-grabbing effect
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    // Start subtle pulsing animation
    _animationController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: FloatingActionButton(
            onPressed: widget.onPressed,
            backgroundColor: widget.color,
            tooltip: widget.tooltip,
            mini: true,
            child: Icon(
              widget.icon,
              color: Colors.white,
              size: 20.sp,
            ),
          ),
        );
      },
    );
  }
}

/// Game status indicator that shows current game state
/// Provides visual feedback for game status changes
/// Helps players understand what's happening in the game
class GameStatusIndicator extends StatelessWidget {
  final GameStatus status;
  final bool isGameOver;

  const GameStatusIndicator({
    super.key,
    required this.status,
    required this.isGameOver,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: _getStatusColor().withOpacity(0.1),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: _getStatusColor(),
          width: 1.w,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getStatusIcon(),
            color: _getStatusColor(),
            size: 16.sp,
          ),
          SizedBox(width: 4.w),
          Text(
            _getStatusText(),
            style: TextStyle(
              fontSize: 12.sp,
              color: _getStatusColor(),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  /// Get color based on current game status
  /// Provides visual cues for different game states
  Color _getStatusColor() {
    if (isGameOver) return Colors.red;

    switch (status) {
      case GameStatus.playing:
        return GameConstants.primaryColor;
      case GameStatus.paused:
        return Colors.orange;
      case GameStatus.gameOver:
        return Colors.red;
      case GameStatus.loading:
        return Colors.grey;
    }
  }

  /// Get icon based on current game status
  /// Provides quick visual recognition of game state
  IconData _getStatusIcon() {
    if (isGameOver) return Icons.cancel;

    switch (status) {
      case GameStatus.playing:
        return Icons.play_circle_filled;
      case GameStatus.paused:
        return Icons.pause_circle_filled;
      case GameStatus.gameOver:
        return Icons.cancel;
      case GameStatus.loading:
        return Icons.hourglass_empty;
    }
  }

  /// Get text description of current status
  /// Provides clear communication of game state
  String _getStatusText() {
    if (isGameOver) return 'Game Over';

    switch (status) {
      case GameStatus.playing:
        return 'Playing';
      case GameStatus.paused:
        return 'Paused';
      case GameStatus.gameOver:
        return 'Game Over';
      case GameStatus.loading:
        return 'Loading';
    }
  }
}
