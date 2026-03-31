import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../models/game_state.dart';
import '../models/melon.dart';
import '../constants/game_constants.dart';
import 'melon_widget.dart';

/// Game board widget that renders the physics simulation area
/// Handles touch input for dropping melons and displays all game objects
/// Uses custom painter for walls, lines, and visual feedback
class GameBoard extends StatefulWidget {
  final GameState gameState;
  final Function(double) onDropMelon;
  final Function(double) onDropPositionUpdate;

  const GameBoard({
    super.key,
    required this.gameState,
    required this.onDropMelon,
    required this.onDropPositionUpdate,
  });

  @override
  State<GameBoard> createState() => _GameBoardState();
}

class _GameBoardState extends State<GameBoard> {
  double? _currentDropX;

  @override
  Widget build(BuildContext context) {
    // LayoutBuilder gives us the actual available pixels for the board.
    // Physics runs in a fixed GameConstants.gameWidth × gameHeight space;
    // scale factors map physics coordinates to actual screen pixels.
    return LayoutBuilder(
      builder: (context, constraints) {
        final boardWidth = constraints.maxWidth;
        final boardHeight = constraints.maxHeight;
        final scaleX = boardWidth / GameConstants.gameWidth;
        final scaleY = boardHeight / GameConstants.gameHeight;

        return GestureDetector(
          // Convert canvas pixels → physics coords before forwarding
          onTapUp: (details) {
            if (widget.gameState.status == GameStatus.playing) {
              _handleTap(details.localPosition, boardWidth);
            }
          },
          onPanUpdate: (details) {
            if (widget.gameState.status == GameStatus.playing) {
              _handleDrag(details.localPosition, boardWidth);
            }
          },
          onPanEnd: (details) {
            if (widget.gameState.status == GameStatus.playing &&
                _currentDropX != null) {
              widget.onDropMelon(_currentDropX!);
              _currentDropX = null;
            }
          },
          child: CustomPaint(
            painter: GameBoardPainter(
              gameState: widget.gameState,
              // dropX stored in physics space; painter scales it internally
              dropX: _currentDropX ?? widget.gameState.dropX,
            ),
            child: SizedBox.expand(
              child: Stack(
                children: [
                  // Render all melons scaled from physics coords to screen pixels
                  ...widget.gameState.melons.map((melon) {
                    final vr = melon.radius * scaleX;
                    return Positioned(
                      left: melon.x * scaleX - vr,
                      top: melon.y * scaleY - vr,
                      width: vr * 2,
                      height: vr * 2,
                      child: MelonWidget(melon: melon),
                    );
                  }).toList(),

                  // Show preview of next melon at drop position
                  if (widget.gameState.status == GameStatus.playing)
                    Builder(builder: (_) {
                      final dx = _currentDropX ?? widget.gameState.dropX;
                      final vr = widget.gameState.nextMelonType.radius * scaleX;
                      final previewCenterY = (GameConstants.dropLineHeight -
                              widget.gameState.nextMelonType.radius) *
                          scaleY;
                      return Positioned(
                        left: dx * scaleX - vr,
                        top: previewCenterY - vr,
                        width: vr * 2,
                        height: vr * 2,
                        child: Opacity(
                          opacity: 0.6,
                          child: MelonWidget(
                            melon: Melon(
                              id: 'preview',
                              type: widget.gameState.nextMelonType,
                              x: dx,
                              y: GameConstants.dropLineHeight -
                                  widget.gameState.nextMelonType.radius,
                              radius: widget.gameState.nextMelonType.radius,
                              createdAt: DateTime.now(),
                            ),
                          ),
                        ),
                      );
                    }),

                  // Game over overlay when player loses
                  if (widget.gameState.isGameOver)
                    Container(
                      color: Colors.black.withOpacity(0.7),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.sports_esports_outlined,
                              size: 64.sp,
                              color: Colors.white,
                            ),
                            SizedBox(height: 16.h),
                            Text(
                              'Game Over',
                              style: TextStyle(
                                fontSize: 32.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              'Score: ${widget.gameState.score}',
                              style: TextStyle(
                                fontSize: 20.sp,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Pause overlay when game is paused
                  if (widget.gameState.status == GameStatus.paused)
                    Container(
                      color: Colors.black.withOpacity(0.5),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.pause_circle_outline,
                              size: 64.sp,
                              color: Colors.white,
                            ),
                            SizedBox(height: 16.h),
                            Text(
                              'Paused',
                              style: TextStyle(
                                fontSize: 32.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Convert canvas-pixel X to physics-space X and forward to viewmodel
  void _handleTap(Offset position, double boardWidth) {
    final gameX = position.dx / boardWidth * GameConstants.gameWidth;
    widget.onDropMelon(gameX);
  }

  /// Convert canvas-pixel X to physics-space X and update local preview
  void _handleDrag(Offset position, double boardWidth) {
    final gameX = position.dx / boardWidth * GameConstants.gameWidth;
    setState(() => _currentDropX = gameX);
    widget.onDropPositionUpdate(gameX);
  }
}

/// Custom painter for game board background elements
/// Draws walls, drop line, game over line, and other visual guides
/// Uses efficient painting methods for smooth 60 FPS rendering
class GameBoardPainter extends CustomPainter {
  final GameState gameState;
  final double dropX;

  GameBoardPainter({
    required this.gameState,
    required this.dropX,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Paint objects for different visual elements
    final wallPaint = Paint()
      ..color = GameConstants.wallColor
      ..style = PaintingStyle.fill;

    final dropLinePaint = Paint()
      ..color = GameConstants.dropLineColor
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final gameOverLinePaint = Paint()
      ..color = GameConstants.gameOverLineColor
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;

    // Scale physics constants proportionally to actual canvas dimensions.
    // Physics runs in GameConstants.gameWidth × gameHeight space; the canvas
    // may be any size, so we derive pixel positions via ratios.
    final wt =
        GameConstants.wallThickness / GameConstants.gameWidth * size.width;
    final dlh =
        GameConstants.dropLineHeight / GameConstants.gameHeight * size.height;
    final golh = GameConstants.gameOverLineHeight /
        GameConstants.gameHeight *
        size.height;
    final vDropX = dropX / GameConstants.gameWidth * size.width;

    // Draw left wall
    canvas.drawRect(Rect.fromLTWH(0, 0, wt, size.height), wallPaint);
    // Draw right wall
    canvas.drawRect(
        Rect.fromLTWH(size.width - wt, 0, wt, size.height), wallPaint);
    // Draw ground
    canvas.drawRect(
        Rect.fromLTWH(0, size.height - wt, size.width, wt), wallPaint);

    // Draw drop line - shows where melons are released
    canvas.drawLine(
        Offset(wt, dlh), Offset(size.width - wt, dlh), dropLinePaint);

    // Draw game over line - when melons cross this, game ends
    canvas.drawLine(
        Offset(wt, golh), Offset(size.width - wt, golh), gameOverLinePaint);

    // Draw drop position indicator
    if (gameState.status == GameStatus.playing) {
      final indicatorPaint = Paint()
        ..color = GameConstants.dropLineColor.withOpacity(0.5)
        ..strokeWidth = 1.0
        ..style = PaintingStyle.stroke;
      canvas.drawLine(Offset(vDropX, 0), Offset(vDropX, dlh), indicatorPaint);
    }
  }

  @override
  bool shouldRepaint(GameBoardPainter oldDelegate) {
    // Repaint when game state or drop position changes
    return oldDelegate.gameState != gameState || oldDelegate.dropX != dropX;
  }
}
