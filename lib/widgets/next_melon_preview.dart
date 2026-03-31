import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../models/melon.dart';
import '../constants/game_constants.dart';

/// Next melon preview widget that shows upcoming melon type
/// Helps players plan their strategy by showing what's coming next
/// Features smooth transitions and visual indicators for better UX
class NextMelonPreview extends StatefulWidget {
  final MelonType melonType;
  final bool showLabel;

  const NextMelonPreview({
    super.key,
    required this.melonType,
    this.showLabel = true,
  });

  @override
  State<NextMelonPreview> createState() => _NextMelonPreviewState();
}

class _NextMelonPreviewState extends State<NextMelonPreview>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _bounceAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();

    // Initialize animation controller for preview effects
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    // Bounce animation for when new melon type appears
    _bounceAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.6, curve: Curves.elasticOut),
    ));

    // Glow animation for subtle breathing effect
    _glowAnimation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _animationController.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(NextMelonPreview oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Trigger bounce when melon type changes
    if (widget.melonType != oldWidget.melonType) {
      _animationController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Label for the preview section
          if (widget.showLabel) ...[
            Text(
              'Next',
              style: TextStyle(
                fontSize: 12.sp,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 8.h),
          ],

          // Animated melon preview with glow effect
          AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return Transform.scale(
                scale: _bounceAnimation.value,
                child: Container(
                  width: 60.w,
                  height: 60.h,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: _getMelonColor()
                            .withOpacity(_glowAnimation.value * 0.3),
                        blurRadius: 12.r,
                        spreadRadius: 2.r,
                      ),
                    ],
                  ),
                  child: _buildPreviewMelon(),
                ),
              );
            },
          ),

          SizedBox(height: 8.h),

          // Melon type name and point value
          Column(
            children: [
              Text(
                widget.melonType.name,
                style: TextStyle(
                  fontSize: 10.sp,
                  color: _getMelonColor(),
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${widget.melonType.points} pts',
                style: TextStyle(
                  fontSize: 8.sp,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build the preview melon using the fruit asset image
  Widget _buildPreviewMelon() {
    return Image.asset(
      widget.melonType.assetPath,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _getMelonColor(),
          border: Border.all(color: Colors.white, width: 2.w),
        ),
        child: Center(
          child: Text(
            widget.melonType.name[0],
            style: TextStyle(
              color: Colors.white,
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  /// Get the color for the current melon type — used for glow effect
  Color _getMelonColor() {
    return GameConstants.melonColors[widget.melonType.index] ??
        GameConstants.primaryColor;
  }
}

/// Queue of upcoming melons for advanced strategy planning
/// Shows next 3-5 melons to help players plan their moves
/// Provides competitive advantage for skilled players
class MelonQueue extends StatelessWidget {
  final List<MelonType> upcomingMelons;
  final int maxVisible;

  const MelonQueue({
    super.key,
    required this.upcomingMelons,
    this.maxVisible = 3,
  });

  @override
  Widget build(BuildContext context) {
    // Limit the display to maxVisible items
    final visibleMelons = upcomingMelons.take(maxVisible).toList();

    return Container(
      padding: EdgeInsets.all(8.w),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: GameConstants.primaryColor.withOpacity(0.2),
          width: 1.w,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Queue header
          Text(
            'Coming Up',
            style: TextStyle(
              fontSize: 10.sp,
              color: GameConstants.primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: 4.h),

          // Horizontal list of upcoming melons
          Row(
            mainAxisSize: MainAxisSize.min,
            children: visibleMelons.asMap().entries.map((entry) {
              final index = entry.key;
              final melonType = entry.value;

              return Padding(
                padding: EdgeInsets.only(
                    right: index < visibleMelons.length - 1 ? 4.w : 0),
                child: Opacity(
                  opacity: 1.0 - (index * 0.2), // Fade out later items
                  child: Container(
                    width: 24.w,
                    height: 24.h,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: GameConstants.melonColors[melonType.index] ??
                          GameConstants.primaryColor,
                      border: Border.all(
                        color: Colors.white,
                        width: 1.w,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        melonType.name[0],
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 8.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
