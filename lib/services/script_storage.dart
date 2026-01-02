import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/script_item.dart';
import '../models/profile.dart';

class ScriptStorage {
  static const String _storageKey = 'shortcuts_dashboard_scripts';
  static const String _profilesKey = 'shortcuts_dashboard_profiles';
  static const String _activeProfileKey = 'shortcuts_dashboard_active_profile';
  static const String _defaultProfileId = 'default';

  // Profile Management

  // Get all profiles
  static Future<List<Profile>> loadProfiles() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_profilesKey);

    if (jsonString == null || jsonString.isEmpty) {
      // Create default profile
      final defaultProfile = Profile(
        id: _defaultProfileId,
        name: 'Default',
        description: 'Default profile',
        createdAt: DateTime.now(),
        lastUsed: DateTime.now(),
      );
      await saveProfiles([defaultProfile]);
      return [defaultProfile];
    }

    try {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList
          .map((json) => Profile.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error loading profiles: $e');
      return [];
    }
  }

  // Save all profiles
  static Future<void> saveProfiles(List<Profile> profiles) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = profiles.map((profile) => profile.toJson()).toList();
    final jsonString = jsonEncode(jsonList);
    await prefs.setString(_profilesKey, jsonString);
  }

  // Get active profile ID
  static Future<String> getActiveProfileId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_activeProfileKey) ?? _defaultProfileId;
  }

  // Set active profile
  static Future<void> setActiveProfile(String profileId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_activeProfileKey, profileId);

    // Update last used time
    final profiles = await loadProfiles();
    final profileIndex = profiles.indexWhere((p) => p.id == profileId);
    if (profileIndex != -1) {
      profiles[profileIndex] = profiles[profileIndex].copyWith(
        lastUsed: DateTime.now(),
      );
      await saveProfiles(profiles);
    }
  }

  // Script Management (per profile)

  // Get storage key for a specific profile
  static String _getProfileScriptsKey(String profileId) {
    return '${_storageKey}_$profileId';
  }

  // Save scripts to local storage for specific profile
  static Future<void> saveScripts(
    List<ScriptItem> scripts, {
    String? profileId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final activeProfileId = profileId ?? await getActiveProfileId();
    final key = _getProfileScriptsKey(activeProfileId);

    final jsonList = scripts.map((script) => script.toJson()).toList();
    final jsonString = jsonEncode(jsonList);
    await prefs.setString(key, jsonString);
  }

  // Load scripts from local storage for specific profile
  static Future<List<ScriptItem>> loadScripts({String? profileId}) async {
    final prefs = await SharedPreferences.getInstance();
    final activeProfileId = profileId ?? await getActiveProfileId();
    final key = _getProfileScriptsKey(activeProfileId);
    final jsonString = prefs.getString(key);

    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      return jsonList
          .map((json) => ScriptItem.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error loading scripts: $e');
      return [];
    }
  }

  // Clear all scripts for specific profile
  static Future<void> clearScripts({String? profileId}) async {
    final prefs = await SharedPreferences.getInstance();
    final activeProfileId = profileId ?? await getActiveProfileId();
    final key = _getProfileScriptsKey(activeProfileId);
    await prefs.remove(key);
  }

  // Delete a profile and its scripts
  static Future<void> deleteProfile(String profileId) async {
    if (profileId == _defaultProfileId) {
      throw Exception('Cannot delete default profile');
    }

    // Delete profile scripts
    await clearScripts(profileId: profileId);

    // Remove from profiles list
    final profiles = await loadProfiles();
    profiles.removeWhere((p) => p.id == profileId);
    await saveProfiles(profiles);

    // If deleted profile was active, switch to default
    final activeProfileId = await getActiveProfileId();
    if (activeProfileId == profileId) {
      await setActiveProfile(_defaultProfileId);
    }
  }
}
