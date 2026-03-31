// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'player_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlayerData _$PlayerDataFromJson(Map<String, dynamic> json) => PlayerData(
      highScore: (json['highScore'] as num?)?.toInt() ?? 0,
      totalGamesPlayed: (json['totalGamesPlayed'] as num?)?.toInt() ?? 0,
      totalMelonsMerged: (json['totalMelonsMerged'] as num?)?.toInt() ?? 0,
      firstPlayDate: DateTime.parse(json['firstPlayDate'] as String),
      lastPlayDate: DateTime.parse(json['lastPlayDate'] as String),
      achievementProgress:
          (json['achievementProgress'] as Map<String, dynamic>?)?.map(
                (k, e) => MapEntry(k, (e as num).toInt()),
              ) ??
              const {},
      soundEnabled: json['soundEnabled'] as bool? ?? true,
      musicEnabled: json['musicEnabled'] as bool? ?? true,
      hapticFeedbackEnabled: json['hapticFeedbackEnabled'] as bool? ?? true,
    );

Map<String, dynamic> _$PlayerDataToJson(PlayerData instance) =>
    <String, dynamic>{
      'highScore': instance.highScore,
      'totalGamesPlayed': instance.totalGamesPlayed,
      'totalMelonsMerged': instance.totalMelonsMerged,
      'firstPlayDate': instance.firstPlayDate.toIso8601String(),
      'lastPlayDate': instance.lastPlayDate.toIso8601String(),
      'achievementProgress': instance.achievementProgress,
      'soundEnabled': instance.soundEnabled,
      'musicEnabled': instance.musicEnabled,
      'hapticFeedbackEnabled': instance.hapticFeedbackEnabled,
    };
