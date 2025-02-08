import 'package:shared_preferences/shared_preferences.dart';

// Helper class to interact with SharedPreferences for local storage operations
class LocalStorageHelper {
  // Private constructor to prevent direct instantiation
  LocalStorageHelper._privateConstructor();
  // Singleton instance of LocalStorageHelper
  static final LocalStorageHelper instance = LocalStorageHelper._privateConstructor();
  // Keys used for storing data
  static const String exampleValue = 'example_value';
  static const String imgNumber = 'imgNumber';
  static const String userId = 'userId';
  static const String userName = 'userName';
  static const String projectName = 'projectName';
  static const String voteNumber = 'voteNumber';
  static const String createOrJoinRoom = 'createOrJoinRoom';
  static const String hip = 'hip';
  // Method to save a string value to SharedPreferences
  Future<void> saveString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  // Method to retrieve a string value from SharedPreferences
  Future<String?> getString(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  // Method to save an integer value to SharedPreferences
  Future<void> saveInt(String key, int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(key, value);
  }

  // Method to retrieve an integer value from SharedPreferences
  Future<int?> getInt(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(key);
  }

  // Method to save a boolean value to SharedPreferences
  Future<void> saveBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

// Method to retrieve a boolean value from SharedPreferences
  Future<bool?> getBool(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(key);
  }

// Method to save a double value to SharedPreferences
  Future<void> saveDouble(String key, double value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(key, value);
  }

// Method to retrieve a double value from SharedPreferences
  Future<double?> getDouble(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(key);
  }

// Method to save a list of strings to SharedPreferences
  Future<void> saveStringList(String key, List<String> value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(key, value);
  }

// Method to retrieve a list of strings from SharedPreferences
  Future<List<String>?> getStringList(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(key);
  }

// Method to remove a specific key-value pair from SharedPreferences
  Future<void> remove(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }

// Method to clear all data from SharedPreferences
  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
