// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'game_state.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GameState _$GameStateFromJson(Map<String, dynamic> json) => GameState(
      melons: (json['melons'] as List<dynamic>?)
              ?.map((e) => Melon.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      score: (json['score'] as num?)?.toInt() ?? 0,
      highScore: (json['highScore'] as num?)?.toInt() ?? 0,
      status: $enumDecodeNullable(_$GameStatusEnumMap, json['status']) ??
          GameStatus.playing,
      nextMelonType:
          $enumDecodeNullable(_$MelonTypeEnumMap, json['nextMelonType']) ??
              MelonType.cherry,
      dropX: (json['dropX'] as num?)?.toDouble() ?? 0.5,
      isGameOver: json['isGameOver'] as bool? ?? false,
      lastUpdated: DateTime.parse(json['lastUpdated'] as String),
      currentLevel: (json['currentLevel'] as num?)?.toInt() ?? 1,
      goalMelonType:
          $enumDecodeNullable(_$MelonTypeEnumMap, json['goalMelonType']) ??
              MelonType.grape,
    );

Map<String, dynamic> _$GameStateToJson(GameState instance) => <String, dynamic>{
      'melons': instance.melons,
      'score': instance.score,
      'highScore': instance.highScore,
      'status': _$GameStatusEnumMap[instance.status]!,
      'nextMelonType': _$MelonTypeEnumMap[instance.nextMelonType]!,
      'dropX': instance.dropX,
      'isGameOver': instance.isGameOver,
      'lastUpdated': instance.lastUpdated.toIso8601String(),
      'currentLevel': instance.currentLevel,
      'goalMelonType': _$MelonTypeEnumMap[instance.goalMelonType]!,
    };

const _$GameStatusEnumMap = {
  GameStatus.playing: 0,
  GameStatus.paused: 1,
  GameStatus.gameOver: 2,
  GameStatus.loading: 3,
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
