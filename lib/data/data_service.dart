import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/player_data.dart';
import '../models/game_state.dart';
import '../models/melon.dart';
import '../constants/game_constants.dart';

class DataService {
  static DataService? _instance;
  static DataService get instance => _instance ??= DataService._();

  DataService._();

  SharedPreferences? _prefs;

  Future<void> initialize() async {
    _prefs ??= await SharedPreferences.getInstance();
    // Clear saved game state if the fruit-tier schema has changed.
    // This prevents old 6-tier data from being loaded in the 10-tier game.
    await _migrateSchemIfNeeded();
  }

  static const int _currentSchemaVersion =
      3; // incremented: dropX now physics-space (200.0) not fraction (0.5)
  static const String _schemaVersionKey = 'schema_version';

  Future<void> _migrateSchemIfNeeded() async {
    final saved = _prefs!.getInt(_schemaVersionKey) ?? 0;
    if (saved < _currentSchemaVersion) {
      // Remove saved game (which may have old enum values) but keep high score
      await _prefs!.remove(GameConstants.gameStateKey);
      await _prefs!.setInt(_schemaVersionKey, _currentSchemaVersion);
    }
  }

  Future<void> savePlayerData(PlayerData playerData) async {
    await initialize();
    final jsonString = jsonEncode(playerData.toJson());
    await _prefs!.setString(GameConstants.playerDataKey, jsonString);
  }

  Future<PlayerData> loadPlayerData() async {
    await initialize();
    final jsonString = _prefs!.getString(GameConstants.playerDataKey);

    if (jsonString == null) {
      return PlayerData.initial();
    }

    try {
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return PlayerData.fromJson(json);
    } catch (e) {
      // If there's an error loading, return initial data
      return PlayerData.initial();
    }
  }

  Future<void> saveGameState(GameState gameState) async {
    await initialize();
    final jsonString = jsonEncode(gameState.toJson());
    await _prefs!.setString(GameConstants.gameStateKey, jsonString);
  }

  Future<GameState?> loadGameState() async {
    await initialize();
    final jsonString = _prefs!.getString(GameConstants.gameStateKey);

    if (jsonString == null) {
      return null;
    }

    try {
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      final loaded = GameState.fromJson(json);

      // Migration: radius is derived from type and may change when tuning the
      // game to match reference sizes. Ensure all loaded melons use the current
      // type radius so rendering and physics stay in sync.
      final migratedMelons = loaded.melons
          .map((m) => m.copyWith(radius: m.type.radius))
          .toList(growable: false);

      return loaded.copyWith(melons: migratedMelons);
    } catch (e) {
      // If there's an error loading, return null
      return null;
    }
  }

  Future<void> clearGameState() async {
    await initialize();
    await _prefs!.remove(GameConstants.gameStateKey);
  }

  Future<void> saveSetting(String key, dynamic value) async {
    await initialize();

    if (value is bool) {
      await _prefs!.setBool(key, value);
    } else if (value is int) {
      await _prefs!.setInt(key, value);
    } else if (value is double) {
      await _prefs!.setDouble(key, value);
    } else if (value is String) {
      await _prefs!.setString(key, value);
    }
  }

  Future<T?> loadSetting<T>(String key) async {
    await initialize();

    if (T == bool) {
      return _prefs!.getBool(key) as T?;
    } else if (T == int) {
      return _prefs!.getInt(key) as T?;
    } else if (T == double) {
      return _prefs!.getDouble(key) as T?;
    } else if (T == String) {
      return _prefs!.getString(key) as T?;
    }

    return null;
  }

  Future<void> clearAllData() async {
    await initialize();
    await _prefs!.clear();
  }
}
