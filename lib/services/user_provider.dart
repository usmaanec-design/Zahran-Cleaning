import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProvider extends ChangeNotifier {
  String? _userId;
  String? _userRole;
  String? _userName;
  bool _isAuthenticated = false;

  // Getters
  String? get userId => _userId;
  String? get userRole => _userRole;
  String? get userName => _userName;
  bool get isAuthenticated => _isAuthenticated;
  bool get isAdmin => _userRole == 'admin';
  bool get isSupervisor => _userRole == 'supervisor';

  // User ko set karna
  void setUser({
    required String userId,
    required String userRole,
    required String userName, required String userNameAr,
  }) async {
    _userId = userId;
    _userRole = userRole;
    _userName = userName;
    _isAuthenticated = true;

    // Save to SharedPreferences for persistence
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userId', userId);
    await prefs.setString('userRole', userRole);
    await prefs.setString('userName', userName);

    notifyListeners();
  }

  // User ko logout karna
  void logout() async {
    _userId = null;
    _userRole = null;
    _userName = null;
    _isAuthenticated = false;

    // Clear SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userId');
    await prefs.remove('userRole');
    await prefs.remove('userName');

    notifyListeners();
  }

  // App startup par saved user data load karna
  Future<void> loadSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final savedUserId = prefs.getString('userId');
    final savedUserRole = prefs.getString('userRole');
    final savedUserName = prefs.getString('userName');

    if (savedUserId != null && savedUserRole != null && savedUserName != null) {
      _userId = savedUserId;
      _userRole = savedUserRole;
      _userName = savedUserName;
      _isAuthenticated = true;
      notifyListeners();
    }
  }

  // User role update karna
  void updateUserRole(String newRole) async {
    _userRole = newRole;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userRole', newRole);
    
    notifyListeners();
  }
  // In your UserProvider class
void clearUser() {
  _userId = null;
  _userRole = null;
  _userName = null;
  _isAuthenticated = false;
  notifyListeners();
}
} 