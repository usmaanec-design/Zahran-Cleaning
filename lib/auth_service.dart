import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'models/user.dart';
import 'models/supervisor.dart';

class AuthService extends ChangeNotifier {
  AppUser? _currentUser;
  Supervisor? _currentSupervisor;

  AppUser? get currentUser => _currentUser;
  Supervisor? get currentSupervisor => _currentSupervisor;
  bool get isSignedIn => _currentUser != null;
  bool get isSupervisor => _currentSupervisor != null;
  String? get currentArea => _currentSupervisor?.areaId;
  String? get currentUid => _currentUser?.uid;

  AuthService() {
    _loadUserFromPrefs();
  }

  /// Get current user (alternative to the getter)
  Future<AppUser?> getCurrentUser() async {
    if (_currentUser == null) {
      await _loadUserFromPrefs();
    }
    return _currentUser;
  }

  /// Sign in and store user data
  Future<void> signIn(AppUser user, {Supervisor? supervisorData}) async {
    if (_currentUser?.uid != user.uid) {
      _currentUser = user;
      _currentSupervisor = supervisorData;
      
      await _saveUserToPrefs(user);
      if (supervisorData != null) {
        await _saveSupervisorToPrefs(supervisorData);
      }
      
      notifyListeners();
    }
  }

  /// Update supervisor data (for when supervisor profile changes)
  Future<void> updateSupervisorData(Supervisor supervisor) async {
    _currentSupervisor = supervisor;
    await _saveSupervisorToPrefs(supervisor);
    notifyListeners();
  }

  Future<void> signOut() async {
    _currentUser = null;
    _currentSupervisor = null;
    await _removeUserFromPrefs();
    notifyListeners();
  }

  /// Save user to SharedPreferences
  Future<void> _saveUserToPrefs(AppUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('currentUser', user.encodeToString());
  }

  /// Save supervisor data to SharedPreferences
  Future<void> _saveSupervisorToPrefs(Supervisor supervisor) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('currentSupervisor', jsonEncode(supervisor.toJson()));
  }

  /// Load user from SharedPreferences
Future<void> _loadUserFromPrefs() async {
  final prefs = await SharedPreferences.getInstance();
  
  // Load user
  final userData = prefs.getString('currentUser');
  if (userData != null) {
    try {
      _currentUser = AppUser.decodeFromString(userData);
      
      // Load supervisor data if available
      final supervisorData = prefs.getString('currentSupervisor');
      if (supervisorData != null) {
        final supervisorJson = jsonDecode(supervisorData) as Map<String, dynamic>;
        // Pass both the JSON data and document ID (using empty string if ID not available)
        _currentSupervisor = Supervisor.fromJson(supervisorJson, supervisorJson['id'] ?? '');
      }

      if (kDebugMode) {
        print("Loaded user from prefs: ${_currentUser?.uid}");
        print("Supervisor data: ${_currentSupervisor?.toJson()}");
      }

      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print("Error loading saved user: $e");
      }
      await _removeUserFromPrefs();
    }
  }
}

  /// Remove saved user data
  Future<void> _removeUserFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('currentUser');
    await prefs.remove('currentSupervisor');
  }

  /// Clear all auth data (for testing/debugging)
  Future<void> clearAllAuthData() async {
    await _removeUserFromPrefs();
    _currentUser = null;
    _currentSupervisor = null;
    notifyListeners();
  }
}