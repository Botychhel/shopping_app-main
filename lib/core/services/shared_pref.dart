import 'package:shared_preferences/shared_preferences.dart';
import '../../shared/constants/app_constants.dart';

class SharedPrefService {
  static Future<void> saveUserData(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.userIdKey, userData['userId'] ?? '');
    await prefs.setString(AppConstants.userNameKey, userData['userName'] ?? '');
    await prefs.setString(AppConstants.userEmailKey, userData['userEmail'] ?? '');
    await prefs.setString(AppConstants.userImageKey, userData['userImage'] ?? '');
    await prefs.setBool(AppConstants.isAdminKey, userData['isAdmin'] ?? false);
  }

  static Future<Map<String, dynamic>> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'userId': prefs.getString(AppConstants.userIdKey) ?? '',
      'userName': prefs.getString(AppConstants.userNameKey) ?? '',
      'userEmail': prefs.getString(AppConstants.userEmailKey) ?? '',
      'userImage': prefs.getString(AppConstants.userImageKey) ?? '',
      'isAdmin': prefs.getBool(AppConstants.isAdminKey) ?? false,
    };
  }

  static Future<void> clearUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.userIdKey);
    await prefs.remove(AppConstants.userNameKey);
    await prefs.remove(AppConstants.userEmailKey);
    await prefs.remove(AppConstants.userImageKey);
    await prefs.remove(AppConstants.isAdminKey);
  }

  static Future<bool> isUserLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.userIdKey) != null &&
        prefs.getString(AppConstants.userIdKey)!.isNotEmpty;
  }

  static Future<bool> isAdmin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(AppConstants.isAdminKey) ?? false;
  }
}