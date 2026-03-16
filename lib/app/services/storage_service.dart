import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService extends GetxService {
  late SharedPreferences _preferences;

  static const String _userRoleKey = 'user_role';
  static const String _userIdKey = 'user_id';
  static const String _isFirstTimeKey = 'is_first_time';
  static const String _rememberMeKey = 'remember_me';
  static const String _savedEmailKey = 'saved_email';

  String? get userRole => _preferences.getString(_userRoleKey);
  String? get userID => _preferences.getString(_userIdKey);
  bool get isFirstTimeUser => _preferences.getBool(_isFirstTimeKey) ?? true;

  bool get getRememberMe => _preferences.getBool(_rememberMeKey) ?? true;
  Future<bool> setRememberMe(bool value) async {
    return await _preferences.setBool(_rememberMeKey, value);
  }

  String? get getSavedEmail => _preferences.getString(_savedEmailKey);
  Future<bool> setSavedEmail(String? email) async {
    if (email == null || email.isEmpty) {
      return await _preferences.remove(_savedEmailKey);
    }
    return await _preferences.setString(_savedEmailKey, email);
  }

  Future<bool> clearSavedEmail() async {
    return await _preferences.remove(_savedEmailKey);
  }

  Future<StorageService> init() async {
    _preferences = await SharedPreferences.getInstance();
    return this;
  }

  Future<bool> setuserRole(String userRole) async {
    return await _preferences.setString(_userRoleKey, userRole);
  }

  Future<bool> setUserId(String id) async {
    return await _preferences.setString(_userIdKey, id);
  }

  bool get isLoggedIn => userRole != null && userID != null;

  Future<bool> setFirstTimeUser(bool isfirstTime) async {
    return await _preferences.setBool(_isFirstTimeKey, isfirstTime);
  }

  bool get isAdmin => userRole == 'admin';
  bool get isHrManager => userRole == 'hr_manager';
  bool get isEmployee => userRole == 'employee';

  Future<void> clearAuth() async {
    await _preferences.remove(_userIdKey);
    await _preferences.remove(_userRoleKey);
    await _preferences.remove(_savedEmailKey);
  }
}
