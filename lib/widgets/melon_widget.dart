import 'package:flutter/material.dart';
import '../models/melon.dart';
import '../constants/game_constants.dart';

/// Individual melon widget that renders a single fruit with animations
/// Uses colored circles with fruit type indicators and merge effects
/// Supports scaling animations for merge feedback and visual polish
class MelonWidget extends StatefulWidget {
  final Melon melon;
  final bool isAnimating;

  const MelonWidget({
    super.key,
    required this.melon,
    this.isAnimating = false,
  });

  @override
  State<MelonWidget> createState() => _MelonWidgetState();
}

class _MelonWidgetState extends State<MelonWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    // Initialize animation controller for merge and spawn effects
    _animationController = AnimationController(
      duration: GameConstants.mergeAnimationDuration,
      vsync: this,
    );

    // Create scale animation for smooth size transitions
    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    ));

    // Start animation when melon is created
    _animationController.forward();
  }

  @override
  void didUpdateWidget(MelonWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Trigger animation when melon starts merging
    if (widget.isAnimating && !oldWidget.isAnimating) {
      _animationController.reverse().then((_) {
        if (mounted) {
          _animationController.forward();
        }
      });
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Parent Positioned in game_board.dart supplies width/height;
    // this widget simply fills those bounds with the fruit image.
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Image.asset(
            widget.melon.type.assetPath,
            fit: BoxFit.contain,
            // Graceful fallback: colored circle if asset fails to load
            errorBuilder: (_, __, ___) => Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: GameConstants.melonColors[widget.melon.type.index] ??
                    GameConstants.primaryColor,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Center(
                child: FittedBox(
                  child: Text(
                    widget.melon.type.name[0].toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Melon merge effect widget that shows particles or animation
/// Displays when two melons combine into a larger type
/// Provides satisfying visual feedback for successful merges
class MelonMergeEffect extends StatefulWidget {
  final Offset position;
  final MelonType fromType;
  final MelonType toType;
  final VoidCallback onComplete;

  const MelonMergeEffect({
    super.key,
    required this.position,
    required this.fromType,
    required this.toType,
    required this.onComplete,
  });

  @override
  State<MelonMergeEffect> createState() => _MelonMergeEffectState();
}

class _MelonMergeEffectState extends State<MelonMergeEffect>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();

    // Create animation controller for merge effect
    _controller = AnimationController(
      duration: GameConstants.mergeAnimationDuration,
      vsync: this,
    );

    // Scale animation grows then shrinks the effect
    _scaleAnimation = Tween<double>(
      begin: 0.5,
      end: 2.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    // Opacity animation fades out the effect
    _opacityAnimation = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.6, 1.0),
    ));

    // Start animation and call completion callback
    _controller.forward().then((_) {
      widget.onComplete();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: widget.position.dx,
      top: widget.position.dy,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Opacity(
              opacity: _opacityAnimation.value,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: GameConstants.melonColors[widget.toType.index]
                          ?.withOpacity(0.8) ??
                      GameConstants.primaryColor.withOpacity(0.8),
                ),
                child: Center(
                  child: Text(
                    '+${widget.toType.points}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
