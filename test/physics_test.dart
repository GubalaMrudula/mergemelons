import 'package:flutter_test/flutter_test.dart';
import 'package:merge_melons/services/physics_service.dart';
import 'package:merge_melons/models/melon.dart';

void main() {
  group('Game Over Logic Tests', () {
    late PhysicsService physicsService;

    setUp(() {
      physicsService = PhysicsService.instance;
    });

    test('should not trigger game over for fast-moving melon', () {
      // Create a melon that's moving fast (just passing through)
      final fastMelon = Melon(
        id: 'test_fast',
        type: MelonType.cherry,
        x: 200,
        y: 50, // Above arbitrary position
        radius: MelonType.cherry.radius,
        createdAt: DateTime.now(),
        velocityY: 200, // Moving fast (not stable)
      );

      final result = physicsService.checkGameOver([fastMelon]);
      expect(result, false,
          reason: 'Fast-moving melon should not trigger game over');
    });

    test('should trigger game over for slow/stable melon', () {
      // Create a melon that's moving slowly (stable)
      final slowMelon = Melon(
        id: 'test_slow',
        type: MelonType.cherry,
        x: 200,
        y: 50, // Above arbitrary position
        radius: MelonType.cherry.radius,
        createdAt: DateTime.now(),
        velocityY: 10, // Moving slowly (stable)
      );

      final result = physicsService.checkGameOver([slowMelon]);
      expect(result, true,
          reason: 'Slow-moving melon should trigger game over when above line');
    });

    test('physics service should exist', () {
      expect(physicsService, isNotNull);
    });
  });
}
