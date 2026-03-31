import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'melon.dart';

part 'game_state.g.dart';

@JsonSerializable()
class GameState extends Equatable {
  final List<Melon> melons;
  final int score;
  final int highScore;
  final GameStatus status;
  final MelonType nextMelonType;
  final double dropX;
  final bool isGameOver;
  final DateTime lastUpdated;
  // Level progression: current level and the goal fruit to achieve
  final int currentLevel;
  final MelonType goalMelonType;

  const GameState({
    this.melons = const [],
    this.score = 0,
    this.highScore = 0,
    this.status = GameStatus.playing,
    this.nextMelonType = MelonType.cherry,
    this.dropX = 200.0,
    this.isGameOver = false,
    required this.lastUpdated,
    this.currentLevel = 1,
    this.goalMelonType = MelonType.grape,
  });

  factory GameState.initial() {
    return GameState(
      lastUpdated: DateTime.now(),
    );
  }

  factory GameState.fromJson(Map<String, dynamic> json) =>
      _$GameStateFromJson(json);
  Map<String, dynamic> toJson() => _$GameStateToJson(this);

  GameState copyWith({
    List<Melon>? melons,
    int? score,
    int? highScore,
    GameStatus? status,
    MelonType? nextMelonType,
    double? dropX,
    bool? isGameOver,
    DateTime? lastUpdated,
    int? currentLevel,
    MelonType? goalMelonType,
  }) {
    return GameState(
      melons: melons ?? this.melons,
      score: score ?? this.score,
      highScore: highScore ?? this.highScore,
      status: status ?? this.status,
      nextMelonType: nextMelonType ?? this.nextMelonType,
      dropX: dropX ?? this.dropX,
      isGameOver: isGameOver ?? this.isGameOver,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      currentLevel: currentLevel ?? this.currentLevel,
      goalMelonType: goalMelonType ?? this.goalMelonType,
    );
  }

  @override
  List<Object?> get props => [
        melons,
        score,
        highScore,
        status,
        nextMelonType,
        dropX,
        isGameOver,
        lastUpdated,
        currentLevel,
        goalMelonType,
      ];
}

enum GameStatus {
  @JsonValue(0)
  playing,
  @JsonValue(1)
  paused,
  @JsonValue(2)
  gameOver,
  @JsonValue(3)
  loading,
}
