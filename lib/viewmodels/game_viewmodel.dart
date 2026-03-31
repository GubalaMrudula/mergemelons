import 'dart:async';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/game_state.dart';
import '../models/melon.dart';
import '../models/player_data.dart';
import '../services/physics_service.dart';
import '../data/data_service.dart';
import '../constants/game_constants.dart';

/// Game ViewModel that manages the core game state and logic
/// Uses Riverpod for state management and provides methods for game actions
/// Handles physics updates, merging, scoring, and persistence
class GameViewModel extends StateNotifier<GameState> {
  GameViewModel() : super(GameState.initial()) {
    _initialize();
  }

  // Services for game functionality
  final PhysicsService _physicsService = PhysicsService.instance;
  final DataService _dataService = DataService.instance;
  final Random _random = Random();

  // Timer for physics updates - runs 60 FPS for smooth gameplay
  Timer? _gameTimer;
  DateTime _lastUpdateTime = DateTime.now();

  // Cooldown prevents spamming drops before the previous fruit has settled
  DateTime? _lastDropTime;
  static const double _dropCooldownSeconds = 0.8;

  // Player data tracking for high scores and statistics
  PlayerData _playerData = PlayerData.initial();

  /// Initialize the game by loading saved data and starting the game loop
  /// Sets up persistent storage and begins physics calculations
  Future<void> _initialize() async {
    await _loadPlayerData();
    await _loadGameState();
    _startGameLoop();
  }

  /// Load player progress and settings from local storage
  /// Includes high scores, games played, and user preferences
  Future<void> _loadPlayerData() async {
    _playerData = await _dataService.loadPlayerData();
    state = state.copyWith(highScore: _playerData.highScore);
  }

  /// Attempt to restore previous game session if it exists
  /// Allows players to continue where they left off
  Future<void> _loadGameState() async {
    final savedState = await _dataService.loadGameState();
    if (savedState != null && !savedState.isGameOver) {
      state = savedState;
    }
  }

  /// Start the main game loop that updates physics at 60 FPS
  /// Calculates delta time for smooth frame-independent movement
  void _startGameLoop() {
    _gameTimer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      if (state.status == GameStatus.playing) {
        _updateGame();
      }
    });
  }

  /// Core game update method called every frame
  /// Handles physics simulation, collision detection, and merge checking
  void _updateGame() {
    final now = DateTime.now();
    final deltaTime = now.difference(_lastUpdateTime).inMilliseconds / 1000.0;
    _lastUpdateTime = now;

    // Update physics for all melons (gravity, collisions)
    List<Melon> updatedMelons =
        _physicsService.updatePhysics(state.melons, deltaTime);

    // Check for merges between touching melons of same type
    updatedMelons = _physicsService.checkMerges(updatedMelons);

    // Calculate score from any new merges that occurred
    int scoreIncrease = _calculateScoreIncrease(state.melons, updatedMelons);
    int newScore = state.score + scoreIncrease;

    // Check if the goal fruit was just created — advance the level
    int newLevel = state.currentLevel;
    MelonType newGoal = state.goalMelonType;
    for (final m in updatedMelons) {
      if (!state.melons.any((old) => old.id == m.id) &&
          m.type == state.goalMelonType) {
        newLevel = state.currentLevel + 1;
        // Each level advances the goal by one tier, capped at watermelon
        final nextGoalIdx = (state.goalMelonType.value + 1).clamp(0, 9);
        newGoal = MelonType.values[nextGoalIdx];
        break;
      }
    }

    // Check if game over conditions are met
    bool gameOver = _physicsService.checkGameOver(
      updatedMelons,
      gameOverLineHeight: GameConstants.gameOverLineHeight,
    );

    // Update the game state with all changes
    state = state.copyWith(
      melons: updatedMelons,
      score: newScore,
      highScore: max(newScore, state.highScore),
      isGameOver: gameOver,
      status: gameOver ? GameStatus.gameOver : state.status,
      lastUpdated: now,
      currentLevel: newLevel,
      goalMelonType: newGoal,
    );

    // Handle game over scenario
    if (gameOver && state.status == GameStatus.gameOver) {
      _handleGameOver();
    }

    // Periodically save game state for persistence
    if (now.difference(state.lastUpdated).inSeconds > 5) {
      _saveGameState();
    }
  }

  /// Calculate points earned from merges in this frame
  /// Compares old and new melon lists to find scoring opportunities and track merge count
  /// Implements chain reaction bonuses as specified in GDD
  int _calculateScoreIncrease(List<Melon> oldMelons, List<Melon> newMelons) {
    int scoreIncrease = 0;
    int mergeCount = 0;

    // Find melons that were created through merging.
    // Dropped melons already exist in oldMelons so isNewMelon is false for them;
    // only merged (newly created) melons evaluate to true here.
    for (Melon newMelon in newMelons) {
      bool isNewMelon = !oldMelons.any((old) => old.id == newMelon.id);
      if (isNewMelon) {
        int basePoints = newMelon.type.points;
        scoreIncrease += basePoints;
        mergeCount++;
      }
    }

    // Chain reaction bonus: Award extra points for multiple merges in same frame
    if (mergeCount > 1) {
      int chainBonus = (mergeCount - 1) * 50; // 50 bonus points per extra merge
      scoreIncrease += chainBonus;
    }

    // Update player merge statistics
    if (mergeCount > 0) {
      _playerData = _playerData.copyWith(
        totalMelonsMerged: _playerData.totalMelonsMerged + mergeCount,
      );
    }

    return scoreIncrease;
  }

  /// Drop a new melon at the specified horizontal position.
  /// Enforces a short cooldown so players cannot spam-drop before the
  /// previous fruit has had time to settle.
  void dropMelon(double dropX) {
    if (state.status != GameStatus.playing) return;

    final now = DateTime.now();
    if (_lastDropTime != null &&
        now.difference(_lastDropTime!).inMilliseconds <
            (_dropCooldownSeconds * 1000).toInt()) {
      return; // Still within drop cooldown
    }
    _lastDropTime = now;

    // Constrain drop position within game boundaries
    double constrainedX = dropX.clamp(
      GameConstants.wallThickness + state.nextMelonType.radius,
      GameConstants.gameWidth -
          GameConstants.wallThickness -
          state.nextMelonType.radius,
    );

    // Create new melon at drop position
    Melon newMelon = _physicsService.createMelonAtPosition(
        state.nextMelonType, constrainedX);

    // Generate next melon type randomly from available small types
    MelonType nextType =
        MelonType.values[_random.nextInt(GameConstants.nextMelonTypes.length)];

    // Update game state with new melon and next type
    state = state.copyWith(
      melons: [...state.melons, newMelon],
      nextMelonType: nextType,
      dropX: constrainedX,
      lastUpdated: DateTime.now(),
    );
  }

  /// Update the preview position for the next melon drop
  /// Shows player where melon will be dropped before release
  void updateDropPosition(double x) {
    double constrainedX = x.clamp(
      GameConstants.wallThickness + state.nextMelonType.radius,
      GameConstants.gameWidth -
          GameConstants.wallThickness -
          state.nextMelonType.radius,
    );

    state = state.copyWith(dropX: constrainedX);
  }

  /// Handle game over scenario by saving data and updating statistics
  /// Records final score and increments play counters
  void _handleGameOver() {
    _gameTimer?.cancel();

    // Update player statistics
    _playerData = _playerData.copyWith(
      highScore: max(_playerData.highScore, state.score),
      totalGamesPlayed: _playerData.totalGamesPlayed + 1,
      lastPlayDate: DateTime.now(),
    );

    // Save updated player data and clear current game state
    _savePlayerData();
    _dataService.clearGameState();
  }

  /// Start a new game by resetting all game state
  /// Clears melons, resets score, generates first melon type
  void startNewGame() {
    state = GameState.initial().copyWith(
      nextMelonType: MelonType
          .values[_random.nextInt(GameConstants.nextMelonTypes.length)],
      highScore: _playerData.highScore,
      dropX: GameConstants.gameWidth / 2,
    );

    _lastUpdateTime = DateTime.now();
    if (_gameTimer == null || !_gameTimer!.isActive) {
      _startGameLoop();
    }
  }

  /// Pause or resume the game by changing status
  /// Stops physics updates while maintaining game state
  void togglePause() {
    if (state.status == GameStatus.playing) {
      state = state.copyWith(status: GameStatus.paused);
    } else if (state.status == GameStatus.paused) {
      state = state.copyWith(status: GameStatus.playing);
      _lastUpdateTime = DateTime.now(); // Reset timer to prevent large delta
    }
  }

  /// Save current game state to persistent storage
  /// Allows players to continue games after app restart
  Future<void> _saveGameState() async {
    await _dataService.saveGameState(state);
  }

  /// Save player data including high scores and statistics
  /// Maintains progress across game sessions
  Future<void> _savePlayerData() async {
    await _dataService.savePlayerData(_playerData);
  }

  /// Get current player statistics and settings
  /// Used by UI components to display progress information
  PlayerData get playerData => _playerData;

  /// Clean up resources when ViewModel is disposed
  /// Prevents memory leaks and saves final state
  @override
  void dispose() {
    _gameTimer?.cancel();
    _saveGameState();
    _savePlayerData();
    super.dispose();
  }
}

/// Provider for the Game ViewModel - main game state management
/// This is the primary state provider that UI components will watch
final gameViewModelProvider =
    StateNotifierProvider<GameViewModel, GameState>((ref) {
  return GameViewModel();
});

/// Provider for player data - separate from game state for settings/stats
/// Allows UI to access player information without rebuilding on game updates
final playerDataProvider = Provider<PlayerData>((ref) {
  final gameViewModel = ref.watch(gameViewModelProvider.notifier);
  return gameViewModel.playerData;
});
