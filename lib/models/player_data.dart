import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'player_data.g.dart';

@JsonSerializable()
class PlayerData extends Equatable {
  final int highScore;
  final int totalGamesPlayed;
  final int totalMelonsMerged;
  final DateTime firstPlayDate;
  final DateTime lastPlayDate;
  final Map<String, int> achievementProgress;
  final bool soundEnabled;
  final bool musicEnabled;
  final bool hapticFeedbackEnabled;

  const PlayerData({
    this.highScore = 0,
    this.totalGamesPlayed = 0,
    this.totalMelonsMerged = 0,
    required this.firstPlayDate,
    required this.lastPlayDate,
    this.achievementProgress = const {},
    this.soundEnabled = true,
    this.musicEnabled = true,
    this.hapticFeedbackEnabled = true,
  });

  factory PlayerData.initial() {
    final now = DateTime.now();
    return PlayerData(
      firstPlayDate: now,
      lastPlayDate: now,
    );
  }

  factory PlayerData.fromJson(Map<String, dynamic> json) =>
      _$PlayerDataFromJson(json);
  Map<String, dynamic> toJson() => _$PlayerDataToJson(this);

  PlayerData copyWith({
    int? highScore,
    int? totalGamesPlayed,
    int? totalMelonsMerged,
    DateTime? firstPlayDate,
    DateTime? lastPlayDate,
    Map<String, int>? achievementProgress,
    bool? soundEnabled,
    bool? musicEnabled,
    bool? hapticFeedbackEnabled,
  }) {
    return PlayerData(
      highScore: highScore ?? this.highScore,
      totalGamesPlayed: totalGamesPlayed ?? this.totalGamesPlayed,
      totalMelonsMerged: totalMelonsMerged ?? this.totalMelonsMerged,
      firstPlayDate: firstPlayDate ?? this.firstPlayDate,
      lastPlayDate: lastPlayDate ?? this.lastPlayDate,
      achievementProgress: achievementProgress ?? this.achievementProgress,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      musicEnabled: musicEnabled ?? this.musicEnabled,
      hapticFeedbackEnabled:
          hapticFeedbackEnabled ?? this.hapticFeedbackEnabled,
    );
  }

  @override
  List<Object?> get props => [
        highScore,
        totalGamesPlayed,
        totalMelonsMerged,
        firstPlayDate,
        lastPlayDate,
        achievementProgress,
        soundEnabled,
        musicEnabled,
        hapticFeedbackEnabled,
      ];
}
