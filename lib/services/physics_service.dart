import 'dart:math';
import '../models/melon.dart';
import '../constants/game_constants.dart';

/// Improved physics service with natural motion and better merging
/// Focuses on smooth gameplay with less bouncing and easier merging
class PhysicsService {
  static PhysicsService? _instance;
  static PhysicsService get instance => _instance ??= PhysicsService._();

  PhysicsService._();

  final Random _random = Random();

  // Physics properties tuned for natural gameplay
  // Air damping expressed per-second (frame-rate independent).
  // 0.985 means the fruit keeps ~98.5% of its speed after 1 second.
  static const double _airDampingPerSecond = 0.985;
  static const double _groundFriction = 0.8; // Friction when touching ground
  static const double _wallBounce = 0.2; // Very little wall bouncing
  static const double _groundBounce = 0.1; // Minimal ground bouncing

  // Fruit-to-fruit collision response.
  // Keeping restitution very low and adding a bit of friction prevents the
  // "springy" feel that can happen when overlap correction injects energy.
  static const double _fruitRestitution = 0.02;
  static const double _fruitFriction = 0.25;

  // Hard clamp for numerical stability (prevents extreme velocities on spikes).
  static const double _maxLinearSpeed = 2500.0;
  static const double _restingThreshold =
      10.0; // Higher threshold for stability
  // Merge triggers when centers are within (r1+r2)*1.05 — i.e. touching or
  // just barely in contact. Must be >1.0 because physics pushes melons to
  // exactly r1+r2 apart; anything ≤1.0 would never satisfy the condition.
  static const double _mergeDistance = 1.05;

  // Collision solver iterations. A small number (3–5) makes stacks settle
  // smoothly without the rigid/jittery feel from one-pass resolution.
  static const int _solverIterations = 4;

  /// Update physics for all melons with improved collision handling
  List<Melon> updatePhysics(List<Melon> melons, double deltaTime) {
    if (melons.isEmpty) return const [];

    // Position-based dynamics style step:
    // 1) Integrate positions using current velocities
    // 2) Iteratively project constraints (walls/ground + circle collisions)
    // 3) Apply inelastic velocity correction at contacts
    // 4) Keep velocities authoritative (avoid recomputing from positional fixes)
    final dt = max(1e-6, deltaTime).clamp(0.0, 1.0 / 30.0);
    final airDamping = pow(_airDampingPerSecond, dt).toDouble();

    final newX = List<double>.filled(melons.length, 0);
    final newY = List<double>.filled(melons.length, 0);
    final oldX = List<double>.filled(melons.length, 0);
    final oldY = List<double>.filled(melons.length, 0);
    final velX = List<double>.filled(melons.length, 0);
    final velY = List<double>.filled(melons.length, 0);
    final radius = List<double>.filled(melons.length, 0);
    final isLocked = List<bool>.filled(melons.length, false);

    for (int i = 0; i < melons.length; i++) {
      final m = melons[i];
      oldX[i] = m.x;
      oldY[i] = m.y;
      velX[i] = m.velocityX;
      velY[i] = m.velocityY;
      radius[i] = m.radius;
      isLocked[i] = m.isMerging;

      if (isLocked[i]) {
        newX[i] = m.x;
        newY[i] = m.y;
        continue;
      }

      velY[i] += GameConstants.gravity * dt;
      velX[i] *= airDamping;
      velY[i] *= airDamping;

      newX[i] = m.x + velX[i] * dt;
      newY[i] = m.y + velY[i] * dt;
    }

    // Constraint projection iterations
    for (int iter = 0; iter < _solverIterations; iter++) {
      // Walls + ground
      for (int i = 0; i < melons.length; i++) {
        if (isLocked[i]) continue;

        final r = radius[i];

        final minX = GameConstants.wallThickness + r;
        final maxX = GameConstants.gameWidth - GameConstants.wallThickness - r;
        if (newX[i] < minX) {
          newX[i] = minX;
          velX[i] = velX[i].abs() * _wallBounce;
        } else if (newX[i] > maxX) {
          newX[i] = maxX;
          velX[i] = -velX[i].abs() * _wallBounce;
        }

        final groundY =
            GameConstants.gameHeight - GameConstants.wallThickness - r;
        if (newY[i] > groundY) {
          newY[i] = groundY;
          velY[i] = -velY[i] * _groundBounce;
          velX[i] *= _groundFriction;
        }
      }

      // Circle-circle separation (symmetric)
      for (int i = 0; i < melons.length; i++) {
        if (isLocked[i]) continue;
        for (int j = i + 1; j < melons.length; j++) {
          if (isLocked[j]) continue;

          final dx = newX[j] - newX[i];
          final dy = newY[j] - newY[i];
          final dist2 = dx * dx + dy * dy;
          final minDist = radius[i] + radius[j];

          if (dist2 > 0 && dist2 < minDist * minDist) {
            final dist = sqrt(dist2);
            final nx = dx / dist;
            final ny = dy / dist;
            final overlap = minDist - dist;

            // Equal mass: split overlap
            final push = overlap * 0.5;
            newX[i] -= nx * push;
            newY[i] -= ny * push;
            newX[j] += nx * push;
            newY[j] += ny * push;

            // Inelastic contact: remove closing speed and add mild friction.
            // This avoids the "explosive" bounce caused by turning positional
            // corrections into velocity on the next step.
            final relVx = velX[j] - velX[i];
            final relVy = velY[j] - velY[i];
            final vn = relVx * nx + relVy * ny;
            if (vn < 0) {
              final normalImpulse = -(1.0 + _fruitRestitution) * vn * 0.5;
              velX[i] -= normalImpulse * nx;
              velY[i] -= normalImpulse * ny;
              velX[j] += normalImpulse * nx;
              velY[j] += normalImpulse * ny;

              final tx = -ny;
              final ty = nx;
              final vt = relVx * tx + relVy * ty;

              var frictionImpulse = -vt * 0.5;
              final maxFriction = _fruitFriction * normalImpulse.abs();
              frictionImpulse =
                  frictionImpulse.clamp(-maxFriction, maxFriction);

              velX[i] -= frictionImpulse * tx;
              velY[i] -= frictionImpulse * ty;
              velX[j] += frictionImpulse * tx;
              velY[j] += frictionImpulse * ty;
            }
          }
        }
      }
    }

    // Keep velocities authoritative (position projection should not add energy).
    final updated = <Melon>[];
    for (int i = 0; i < melons.length; i++) {
      final m = melons[i];
      if (isLocked[i]) {
        updated.add(m);
        continue;
      }

      final vx = velX[i].clamp(-_maxLinearSpeed, _maxLinearSpeed);
      final vy = velY[i].clamp(-_maxLinearSpeed, _maxLinearSpeed);

      final speed = sqrt(vx * vx + vy * vy);
      final stable = speed < _restingThreshold;
      final stabilityTime = stable ? m.stabilityTime + dt : 0.0;

      updated.add(m.copyWith(
        x: newX[i],
        y: newY[i],
        previousX: oldX[i],
        previousY: oldY[i],
        velocityX: vx,
        velocityY: vy,
        isStable: stable,
        stabilityTime: stabilityTime,
      ));
    }

    return updated;
  }

  /// Check for merges with much more lenient conditions
  List<Melon> checkMerges(List<Melon> melons) {
    List<Melon> result = List.from(melons);
    List<String> toRemove = [];
    List<Melon> toAdd = [];

    for (int i = 0; i < result.length; i++) {
      if (toRemove.contains(result[i].id)) continue;

      for (int j = i + 1; j < result.length; j++) {
        if (toRemove.contains(result[j].id)) continue;

        Melon melon1 = result[i];
        Melon melon2 = result[j];

        // Skip if either melon is merging
        if (melon1.isMerging || melon2.isMerging) continue;

        // Check if same type and close enough
        if (melon1.type == melon2.type && _canMerge(melon1, melon2)) {
          double mergeX = (melon1.x + melon2.x) / 2;
          double mergeY = (melon1.y + melon2.y) / 2;

          // Preserve some momentum but keep it calm; this matches the reference
          // game's feel better than a hard stop (vx/vy = 0) which can make the
          // next solver step look like a bounce.
          final mergedVx = (melon1.velocityX + melon2.velocityX) * 0.3;
          final mergedVy = (melon1.velocityY + melon2.velocityY) * 0.3;

          MelonType? nextType = melon1.type.nextType;

          if (nextType != null) {
            Melon mergedMelon = Melon(
              id: 'merged_${DateTime.now().millisecondsSinceEpoch}_${_random.nextInt(1000)}',
              type: nextType,
              x: mergeX,
              y: mergeY,
              radius: nextType.radius,
              createdAt: DateTime.now(),
              previousX: mergeX,
              previousY: mergeY,
              velocityX:
                  mergedVx.clamp(-_maxLinearSpeed, _maxLinearSpeed).toDouble(),
              velocityY:
                  mergedVy.clamp(-_maxLinearSpeed, _maxLinearSpeed).toDouble(),
              isMerging: false,
              isStable: false,
              stabilityTime: 0,
            );

            toRemove.addAll([melon1.id, melon2.id]);
            toAdd.add(mergedMelon);
            // No break — allow all non-conflicting pairs to merge this frame
          }
        }
      }
    }

    // Apply changes
    result.removeWhere((melon) => toRemove.contains(melon.id));
    result.addAll(toAdd);

    return result;
  }

  /// Distance-based merge check — fires when the two melons are touching.
  /// Watermelons (type 9) are the final tier and cannot evolve further.
  bool _canMerge(Melon melon1, Melon melon2) {
    double dx = melon1.x - melon2.x;
    double dy = melon1.y - melon2.y;
    double distance = sqrt(dx * dx + dy * dy);
    double maxMergeDistance = (melon1.radius + melon2.radius) * _mergeDistance;

    return distance <= maxMergeDistance && melon1.type.value < 9;
  }

  /// Create new melon at drop position
  Melon createMelonAtPosition(MelonType type, double x) {
    // Spawn centered above the drop line so the whole fruit is visible.
    final spawnY = GameConstants.dropLineHeight - type.radius;
    return Melon(
      id: 'drop_${DateTime.now().millisecondsSinceEpoch}_${_random.nextInt(1000)}',
      type: type,
      x: x,
      y: spawnY,
      radius: type.radius,
      createdAt: DateTime.now(),
      previousX: x,
      previousY: spawnY,
      velocityX: 0,
      velocityY: 0,
      isMerging: false,
      isStable: false,
      stabilityTime: 0,
    );
  }

  /// Check game over conditions
  /// Only trigger game over if melons are stable above the line (not just passing through)
  bool checkGameOver(List<Melon> melons, {double? gameOverLineHeight}) {
    // Use provided height or fallback to a reasonable default
    final lineHeight = gameOverLineHeight ?? 100.0;

    // Debug print for web
    print(
        'DEBUG: Checking game over - lineHeight: $lineHeight, melons: ${melons.length}');

    // Check if any melons are stably positioned above the game over line
    for (Melon melon in melons) {
      bool aboveGameOverLine = (melon.y - melon.radius) < lineHeight;
      bool isMovingSlowly = melon.velocityY.abs() < 30.0; // Very slow movement
      bool hasSettled = melon.stabilityTime > 0.5; // Has been stable for a bit

      if (aboveGameOverLine) {
        print(
            'DEBUG: Melon above game over line - y: ${melon.y}, radius: ${melon.radius}, velocityY: ${melon.velocityY}, stabilityTime: ${melon.stabilityTime}');
      }

      // Only trigger game over if melon is clearly settled above the line
      if (aboveGameOverLine && (isMovingSlowly || hasSettled)) {
        print('DEBUG: GAME OVER TRIGGERED!');
        return true;
      }
    }
    return false;
  }
}
