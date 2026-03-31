import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../constants/game_constants.dart';

/// Score display widget that shows current score and high score
/// Features animated number changes and visual emphasis for new records
/// Provides clear feedback on player progress and achievements
class ScoreDisplay extends StatefulWidget {
  final int score;
  final int highScore;
  final bool isNewRecord;

  const ScoreDisplay({
    super.key,
    required this.score,
    required this.highScore,
    this.isNewRecord = false,
  });

  @override
  State<ScoreDisplay> createState() => _ScoreDisplayState();
}

class _ScoreDisplayState extends State<ScoreDisplay>
    with TickerProviderStateMixin {
  late AnimationController _scoreAnimationController;
  late AnimationController _pulseAnimationController;
  late Animation<int> _scoreAnimation;
  late Animation<double> _pulseAnimation;

  int _previousScore = 0;

  @override
  void initState() {
    super.initState();

    // Initialize animation controllers for smooth score transitions
    _scoreAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    // Pulse animation for new record celebration
    _pulseAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    // Create animations for smooth number counting
    _scoreAnimation = IntTween(
      begin: 0,
      end: widget.score,
    ).animate(CurvedAnimation(
      parent: _scoreAnimationController,
      curve: Curves.easeOutCubic,
    ));

    // Pulse animation for highlighting achievements
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseAnimationController,
      curve: Curves.elasticInOut,
    ));

    _previousScore = widget.score;
  }

  @override
  void didUpdateWidget(ScoreDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Animate score changes when score updates
    if (widget.score != oldWidget.score) {
      _scoreAnimation = IntTween(
        begin: _previousScore,
        end: widget.score,
      ).animate(CurvedAnimation(
        parent: _scoreAnimationController,
        curve: Curves.easeOutCubic,
      ));

      _scoreAnimationController.forward(from: 0);
      _previousScore = widget.score;
    }

    // Trigger pulse animation for new records
    if (widget.isNewRecord && !oldWidget.isNewRecord) {
      _pulseAnimationController.repeat(reverse: true);
    } else if (!widget.isNewRecord && oldWidget.isNewRecord) {
      _pulseAnimationController.stop();
      _pulseAnimationController.reset();
    }
  }

  @override
  void dispose() {
    _scoreAnimationController.dispose();
    _pulseAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Current score display with animation
        _buildScoreCard(
          title: 'Score',
          value: widget.score,
          color: GameConstants.primaryColor,
          isAnimated: true,
          isPulsing: widget.isNewRecord,
        ),

        SizedBox(height: 8.h),

        // High score display (static)
        _buildScoreCard(
          title: 'High Score',
          value: widget.highScore,
          color: Colors.amber[700] ?? Colors.orange,
          isAnimated: false,
          isPulsing: false,
        ),
      ],
    );
  }

  /// Build individual score card with title and value
  /// Supports animation and pulsing effects for visual feedback
  Widget _buildScoreCard({
    required String title,
    required int value,
    required Color color,
    required bool isAnimated,
    required bool isPulsing,
  }) {
    return AnimatedBuilder(
      animation:
          isPulsing ? _pulseAnimation : const AlwaysStoppedAnimation(1.0),
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Score label
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: color.withOpacity(0.8),
                    fontWeight: FontWeight.w500,
                  ),
                ),

                SizedBox(height: 2.h),

                // Score value with optional animation
                if (isAnimated)
                  AnimatedBuilder(
                    animation: _scoreAnimation,
                    builder: (context, child) {
                      return Text(
                        _scoreAnimation.value.toString(),
                        style: TextStyle(
                          fontSize: 20.sp,
                          color: color,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
                  )
                else
                  Text(
                    value.toString(),
                    style: TextStyle(
                      fontSize: 20.sp,
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Progress indicator that shows level progression
/// Displays current level and progress to next level based on score
/// Provides visual motivation for continued play
class LevelProgressIndicator extends StatelessWidget {
  final int score;
  final int level;
  final double progressToNext;

  const LevelProgressIndicator({
    super.key,
    required this.score,
    required this.level,
    required this.progressToNext,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            GameConstants.primaryColor.withOpacity(0.1),
            GameConstants.secondaryColor.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: GameConstants.primaryColor.withOpacity(0.3),
          width: 1.w,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Level indicator
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Level $level',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: GameConstants.primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Score: $score',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: GameConstants.primaryColor.withOpacity(0.8),
                ),
              ),
            ],
          ),

          SizedBox(height: 8.h),

          // Progress bar to next level
          Container(
            height: 6.h,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(3.r),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: progressToNext.clamp(0.0, 1.0),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      GameConstants.primaryColor,
                      GameConstants.secondaryColor,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(3.r),
                ),
              ),
            ),
          ),

          SizedBox(height: 4.h),

          // Progress percentage text
          Text(
            '${(progressToNext * 100).toInt()}% to next level',
            style: TextStyle(
              fontSize: 10.sp,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}
