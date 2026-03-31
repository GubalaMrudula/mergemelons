// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'melon.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Melon _$MelonFromJson(Map<String, dynamic> json) => Melon(
      id: json['id'] as String,
      type: $enumDecode(_$MelonTypeEnumMap, json['type']),
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      radius: (json['radius'] as num).toDouble(),
      isStable: json['isStable'] as bool? ?? false,
      isMerging: json['isMerging'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      previousX: (json['previousX'] as num?)?.toDouble(),
      previousY: (json['previousY'] as num?)?.toDouble(),
      stabilityTime: (json['stabilityTime'] as num?)?.toDouble() ?? 0.0,
      velocityX: (json['velocityX'] as num?)?.toDouble() ?? 0.0,
      velocityY: (json['velocityY'] as num?)?.toDouble() ?? 0.0,
    );

Map<String, dynamic> _$MelonToJson(Melon instance) => <String, dynamic>{
      'id': instance.id,
      'type': _$MelonTypeEnumMap[instance.type]!,
      'x': instance.x,
      'y': instance.y,
      'radius': instance.radius,
      'isStable': instance.isStable,
      'isMerging': instance.isMerging,
      'createdAt': instance.createdAt.toIso8601String(),
      'previousX': instance.previousX,
      'previousY': instance.previousY,
      'stabilityTime': instance.stabilityTime,
      'velocityX': instance.velocityX,
      'velocityY': instance.velocityY,
    };

const _$MelonTypeEnumMap = {
  MelonType.cherry: 0,
  MelonType.strawberry: 1,
  MelonType.grape: 2,
  MelonType.orange: 3,
  MelonType.apple: 4,
  MelonType.pear: 5,
  MelonType.peach: 6,
  MelonType.pineapple: 7,
  MelonType.coconut: 8,
  MelonType.watermelon: 9,
};
