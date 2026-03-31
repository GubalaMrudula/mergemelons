import 'package:flutter_test/flutter_test.dart';
import 'package:merge_melons/services/physics_service.dart';
import 'package:merge_melons/models/melon.dart';
import 'package:merge_melons/constants/game_constants.dart';

void main() {
  group('Game Over Logic Tests', () {
    late PhysicsService physicsService;

    setUp(() {
      physicsService = PhysicsService.instance;
    });

    test('should not trigger game over for freshly dropped melon', () {
      // Create a melon at the drop position (same as when player drops it)
      final droppedMelon = Melon(
        id: 'test_drop',
        type: MelonType.cherry,
        x: 200,
        y: GameConstants.dropLineHeight, // This is where melons are dropped
        radius: MelonType.cherry.radius,
        createdAt: DateTime.now(),
        velocityY: 100, // Moving downward (not stable)
      );

      final result = physicsService.checkGameOver([droppedMelon]);
      expect(result, false,
          reason: 'Freshly dropped melon should not trigger game over');
    });

    test('should trigger game over for stable melon above game over line', () {
      // Create a melon that's stable above the game over line
      final stableMelon = Melon(
        id: 'test_stable',
        type: MelonType.cherry,
        x: 200,
        y: GameConstants.gameOverLineHeight - 10, // Above game over line
        radius: MelonType.cherry.radius,
        createdAt: DateTime.now(),
        velocityY: 10, // Almost stopped (slow)
      );

      final result = physicsService.checkGameOver([stableMelon]);
      expect(result, true,
          reason: 'Stable melon above game over line should trigger game over');
    });

    test(
        'should not trigger game over for fast-moving melon above game over line',
        () {
      // Create a melon that's moving fast above the game over line (just passing through)
      final fastMelon = Melon(
        id: 'test_fast',
        type: MelonType.cherry,
        x: 200,
        y: GameConstants.gameOverLineHeight - 10, // Above game over line
        radius: MelonType.cherry.radius,
        createdAt: DateTime.now(),
        velocityY: 200, // Moving fast (not stable)
      );

      final result = physicsService.checkGameOver([fastMelon]);
      expect(result, false,
          reason:
              'Fast-moving melon should not trigger game over even if above line');
    });

    test('game over line should be above drop line', () {
      expect(GameConstants.gameOverLineHeight,
          lessThan(GameConstants.dropLineHeight),
          reason: 'Game over line should be above (smaller Y) than drop line');
    });
  });
}
