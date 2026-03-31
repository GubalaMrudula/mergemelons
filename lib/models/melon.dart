import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'melon.g.dart';

@JsonSerializable()
class Melon extends Equatable {
  final String id;
  final MelonType type;
  final double x;
  final double y;
  final double radius;
  final bool isStable;
  final bool isMerging;
  final DateTime createdAt;

  // Physics properties for natural motion
  final double? previousX;
  final double? previousY;
  final double stabilityTime;
  final double velocityX;
  final double velocityY;

  const Melon({
    required this.id,
    required this.type,
    required this.x,
    required this.y,
    required this.radius,
    this.isStable = false,
    this.isMerging = false,
    required this.createdAt,
    this.previousX,
    this.previousY,
    this.stabilityTime = 0.0,
    this.velocityX = 0.0,
    this.velocityY = 0.0,
  });

  factory Melon.fromJson(Map<String, dynamic> json) => _$MelonFromJson(json);
  Map<String, dynamic> toJson() => _$MelonToJson(this);

  Melon copyWith({
    String? id,
    MelonType? type,
    double? x,
    double? y,
    double? radius,
    bool? isStable,
    bool? isMerging,
    DateTime? createdAt,
    double? previousX,
    double? previousY,
    double? stabilityTime,
    double? velocityX,
    double? velocityY,
  }) {
    return Melon(
      id: id ?? this.id,
      type: type ?? this.type,
      x: x ?? this.x,
      y: y ?? this.y,
      radius: radius ?? this.radius,
      isStable: isStable ?? this.isStable,
      isMerging: isMerging ?? this.isMerging,
      createdAt: createdAt ?? this.createdAt,
      previousX: previousX ?? this.previousX,
      previousY: previousY ?? this.previousY,
      stabilityTime: stabilityTime ?? this.stabilityTime,
      velocityX: velocityX ?? this.velocityX,
      velocityY: velocityY ?? this.velocityY,
    );
  }

  @override
  List<Object?> get props => [
        id,
        type,
        x,
        y,
        radius,
        isStable,
        isMerging,
        createdAt,
        previousX,
        previousY,
        stabilityTime,
        velocityX,
        velocityY
      ];
}

enum MelonType {
  @JsonValue(0)
  cherry, // Tier 1 - Initial drop
  @JsonValue(1)
  strawberry, // Tier 2 - Cherry + Cherry
  @JsonValue(2)
  grape, // Tier 3 - Strawberry + Strawberry
  @JsonValue(3)
  orange, // Tier 4 - Grape + Grape
  @JsonValue(4)
  apple, // Tier 5 - Orange + Orange
  @JsonValue(5)
  pear, // Tier 6 - Apple + Apple
  @JsonValue(6)
  peach, // Tier 7 - Pear + Pear
  @JsonValue(7)
  pineapple, // Tier 8 - Peach + Peach
  @JsonValue(8)
  coconut, // Tier 9 - Pineapple + Pineapple
  @JsonValue(9)
  watermelon, // Tier 10 - Coconut + Coconut (Final)
}

// Global scale factor for fruit sizes.
// Keeping this as a single knob makes it easy to match the reference game's
// visual proportions while keeping physics and rendering in sync.
const double _melonRadiusScale = 1.3;

extension MelonTypeExtension on MelonType {
  double get radius {
    switch (this) {
      case MelonType.cherry:
        return 12.0 * _melonRadiusScale;
      case MelonType.strawberry:
        return 17.0 * _melonRadiusScale;
      case MelonType.grape:
        return 22.0 * _melonRadiusScale;
      case MelonType.orange:
        return 28.0 * _melonRadiusScale;
      case MelonType.apple:
        return 34.0 * _melonRadiusScale;
      case MelonType.pear:
        return 40.0 * _melonRadiusScale;
      case MelonType.peach:
        return 46.0 * _melonRadiusScale;
      case MelonType.pineapple:
        return 52.0 * _melonRadiusScale;
      case MelonType.coconut:
        return 58.0 * _melonRadiusScale;
      case MelonType.watermelon:
        return 65.0 * _melonRadiusScale;
    }
  }

  int get points {
    switch (this) {
      case MelonType.cherry:
        return 1;
      case MelonType.strawberry:
        return 3;
      case MelonType.grape:
        return 6;
      case MelonType.orange:
        return 10;
      case MelonType.apple:
        return 15;
      case MelonType.pear:
        return 21;
      case MelonType.peach:
        return 28;
      case MelonType.pineapple:
        return 36;
      case MelonType.coconut:
        return 45;
      case MelonType.watermelon:
        return 55;
    }
  }

  String get name {
    switch (this) {
      case MelonType.cherry:
        return 'Cherry';
      case MelonType.strawberry:
        return 'Strawberry';
      case MelonType.grape:
        return 'Grape';
      case MelonType.orange:
        return 'Orange';
      case MelonType.apple:
        return 'Apple';
      case MelonType.pear:
        return 'Pear';
      case MelonType.peach:
        return 'Peach';
      case MelonType.pineapple:
        return 'Pineapple';
      case MelonType.coconut:
        return 'Coconut';
      case MelonType.watermelon:
        return 'Watermelon';
    }
  }

  MelonType? get nextType {
    final index = MelonType.values.indexOf(this);
    if (index < MelonType.values.length - 1) {
      return MelonType.values[index + 1];
    }
    return null;
  }

  // Canonical asset path for the fruit image sprite
  String get assetPath {
    switch (this) {
      case MelonType.cherry:
        return 'lib/Assets/Images/Melons/Sweet_melon_fruit_1.png';
      case MelonType.strawberry:
        return 'lib/Assets/Images/Melons/Rose_Apple_fruit_2.png';
      case MelonType.grape:
        return 'lib/Assets/Images/Melons/Orange_fruit_3.png';
      case MelonType.orange:
        return 'lib/Assets/Images/Melons/Apple_fruit_4.png';
      case MelonType.apple:
        return 'lib/Assets/Images/Melons/Dragon_fruit_5.png';
      case MelonType.pear:
        return 'lib/Assets/Images/Melons/Coconut_fruit_6.png';
      case MelonType.peach:
        return 'lib/Assets/Images/Melons/Musk_melon_fruit_7.png';
      case MelonType.pineapple:
        return 'lib/Assets/Images/Melons/Jack_Fruit_8.png';
      case MelonType.coconut:
        return 'lib/Assets/Images/Melons/Pumpkin_fruit_9.png';
      case MelonType.watermelon:
        return 'lib/Assets/Images/Melons/Water_melon_fruit_10.png';
    }
  }

  // Get numeric value for comparisons and arithmetic
  int get value {
    switch (this) {
      case MelonType.cherry:
        return 0;
      case MelonType.strawberry:
        return 1;
      case MelonType.grape:
        return 2;
      case MelonType.orange:
        return 3;
      case MelonType.apple:
        return 4;
      case MelonType.pear:
        return 5;
      case MelonType.peach:
        return 6;
      case MelonType.pineapple:
        return 7;
      case MelonType.coconut:
        return 8;
      case MelonType.watermelon:
        return 9;
    }
  }

  // Comparison operators for type evolution
  bool operator <(MelonType other) => value < other.value;
  bool operator >(MelonType other) => value > other.value;
  bool operator <=(MelonType other) => value <= other.value;
  bool operator >=(MelonType other) => value >= other.value;

  // Arithmetic operators for type evolution
  MelonType operator +(int increment) {
    int newValue = value + increment;
    if (newValue > 9) newValue = 9; // Cap at watermelon (tier 10)
    return MelonType.values[newValue];
  }

  MelonType operator -(int decrement) {
    int newValue = value - decrement;
    if (newValue < 0) newValue = 0; // Floor at cherry
    return MelonType.values[newValue];
  }
}
