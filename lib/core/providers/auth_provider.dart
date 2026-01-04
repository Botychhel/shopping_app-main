import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../shared/constants/app_constants.dart';
import '../../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  // State
  bool _isLoading = true;
  bool _isLoggedIn = false;
  bool _isAdmin = false;
  User? _user;
  String _userName = '';
  String _userEmail = '';
  String _userImage = '';
  StreamSubscription<User?>? _authSubscription;

  // Getters
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  bool get isAdmin => _isAdmin;
  User? get user => _user;
  String get userName => _userName;
  String get userEmail => _userEmail;
  String get userImage => _userImage;

  AuthProvider() {
    print('🔄 AuthProvider initialized');
    _initializeAuth();
  }

  void _initializeAuth() async {
    try {
      // First load from shared preferences for immediate UI
      await _loadFromSharedPreferences();

      // Then listen to auth changes
      _authSubscription = _authService.authStateChanges.listen(
        _handleAuthStateChange,
      );
    } catch (e) {
      print('💥 Auth initialization error: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _handleAuthStateChange(User? firebaseUser) async {
    print('🔄 Auth state changed: ${firebaseUser?.email}');

    _user = firebaseUser;
    _isLoggedIn = firebaseUser != null;

    print(
      '📊 Before processing - isLoading: $_isLoading, isLoggedIn: $_isLoggedIn',
    );

    if (firebaseUser != null) {
      await _loadUserData(firebaseUser.uid);
      await _checkAdminStatus(firebaseUser.uid);
    } else {
      await _clearUserData();
    }

    _isLoading = false;
    print(
      '📊 After processing - isLoading: $_isLoading, isLoggedIn: $_isLoggedIn',
    );
    print('🚀 Calling notifyListeners()...');
    notifyListeners();
    print('✅ notifyListeners() called');
  }

  Future<void> _loadUserData(String userId) async {
    try {
      print('📖 Loading user data for UID: $userId');

      // Get user document from Firestore
      final userDoc = await FirebaseFirestore.instance
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .get();

      print('📄 User document exists: ${userDoc.exists}');

      if (userDoc.exists) {
        final data = userDoc.data()!;
        _userName = data['name'] ?? data['displayName'] ?? '';
        _userEmail = data['email'] ?? '';
        _userImage = data['photoURL'] ?? data['imageUrl'] ?? '';

        // Save to shared preferences
        await _saveToSharedPreferences();

        print('✅ User loaded: $_userEmail, Name: $_userName');
      } else {
        print('❌ User document not found');
        // Your AuthService will create the document automatically
        _userName = _user?.displayName ?? _user?.email?.split('@')[0] ?? '';
        _userEmail = _user?.email ?? '';
        _userImage = _user?.photoURL ?? '';

        await _saveToSharedPreferences();
      }
    } catch (e) {
      print('💥 Error loading user data: $e');
    }
  }

  Future<void> _checkAdminStatus(String userId) async {
    try {
      final adminDoc = await FirebaseFirestore.instance
          .collection(AppConstants.adminCollection)
          .doc(userId)
          .get();

      _isAdmin = adminDoc.exists;

      // Also check user role from users collection
      final userRole = await _authService.getUserRole(userId);
      if (userRole == 'admin') {
        _isAdmin = true;
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(AppConstants.isAdminKey, _isAdmin);

      print('👑 Admin status: $_isAdmin');
    } catch (e) {
      print('💥 Error checking admin status: $e');
    }
  }

  // Authentication Methods
  Future<bool> signIn({required String email, required String password}) async {
    try {
      print('🔐 Attempting sign in: $email');
      _isLoading = true;
      notifyListeners();

      await _authService.signInWithEmailAndPassword(email, password);
      print('✅ Sign in successful');
      return true;
    } catch (e) {
      print('❌ Sign in failed: $e');
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      print('📝 Attempting sign up: $email');
      _isLoading = true;
      notifyListeners();

      // Step 1: Register the user
      await _authService.registerWithEmailAndPassword(
        email,
        password,
        displayName,
      );
      print('✅ Step 1: Registration successful');

      // Step 2: Wait a moment for user creation
      await Future.delayed(const Duration(seconds: 1));

      // Step 3: Manually sign in
      print('🔐 Attempting manual login after signup...');
      final user = await _authService.signInWithEmailAndPassword(
        email,
        password,
      );
      print('✅ Step 3: Manual login successful');

      // Step 4: IMPORTANT - Manually trigger auth state change
      if (user != null) {
        print('🔄 Manually triggering auth state change for new user');
        await _handleAuthStateChange(user);
      } else {
        print('❌ Manual login returned null user');
        // Fallback: Check current Firebase user
        final currentUser = _authService.currentUser;
        if (currentUser != null) {
          print('🔄 Falling back to current Firebase user');
          await _handleAuthStateChange(currentUser);
        }
      }

      print('🎉 Signup process completed successfully');
      return true;
    } catch (e) {
      print('❌ Sign up failed: $e');
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> signOut() async {
    try {
      print('🚪 Starting sign out process...');
      _isLoading = true;
      notifyListeners();

      await _authService.signOut();
      await _clearUserData();

      // Clear shared preferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      _isLoading = false;

      print('🔄 Force calling notifyListeners() after signout');
      notifyListeners();

      print('✅ Sign out process completed successfully');
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      print('❌ Error signing out: $e');
      rethrow;
    }
  }

  Future<bool> signInWithGoogle() async {
    try {
      _isLoading = true;
      notifyListeners();

      await _authService.signInWithGoogle();
      print('✅ Google sign in successful');
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      print('❌ Google sign in failed: $e');
      rethrow;
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      await _authService.resetPassword(email);
      print('✅ Password reset email sent');
    } catch (e) {
      print('❌ Password reset failed: $e');
      rethrow;
    }
  }

  // User Data Management
  Future<void> updateUserData(Map<String, dynamic> userData) async {
    try {
      if (_user != null) {
        // Update Firestore
        await FirebaseFirestore.instance
            .collection(AppConstants.usersCollection)
            .doc(_user!.uid)
            .update({...userData, 'updatedAt': FieldValue.serverTimestamp()});

        // Update local state
        if (userData.containsKey('name') ||
            userData.containsKey('displayName')) {
          _userName = userData['name'] ?? userData['displayName'] ?? _userName;
        }
        if (userData.containsKey('email')) {
          _userEmail = userData['email'] ?? _userEmail;
        }
        if (userData.containsKey('photoURL') ||
            userData.containsKey('imageUrl')) {
          _userImage =
              userData['photoURL'] ?? userData['imageUrl'] ?? _userImage;
        }

        // Save to shared preferences
        await _saveToSharedPreferences();

        notifyListeners();
        print('✅ User data updated successfully');
      }
    } catch (e) {
      print('💥 Error updating user data: $e');
      rethrow;
    }
  }

  // Shared Preferences
  Future<void> _saveToSharedPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.userNameKey, _userName);
      await prefs.setString(AppConstants.userEmailKey, _userEmail);
      await prefs.setString(AppConstants.userImageKey, _userImage);
      await prefs.setBool(AppConstants.isAdminKey, _isAdmin);
      await prefs.setBool(AppConstants.isLoggedInKey, _isLoggedIn);
    } catch (e) {
      print('💥 Error saving to shared preferences: $e');
    }
  }

  Future<void> _loadFromSharedPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _userName = prefs.getString(AppConstants.userNameKey) ?? '';
      _userEmail = prefs.getString(AppConstants.userEmailKey) ?? '';
      _userImage = prefs.getString(AppConstants.userImageKey) ?? '';
      _isAdmin = prefs.getBool(AppConstants.isAdminKey) ?? false;
      _isLoggedIn = prefs.getBool(AppConstants.isLoggedInKey) ?? false;

      print(
        '📱 Loaded from shared preferences: $_userEmail, loggedIn: $_isLoggedIn',
      );

      notifyListeners();
    } catch (e) {
      print('💥 Error loading from shared preferences: $e');
    }
  }

  Future<void> _clearUserData() async {
    _isLoggedIn = false;
    _isAdmin = false;
    _user = null;
    _userName = '';
    _userEmail = '';
    _userImage = '';

    notifyListeners();
  }

  // Helper method to check if user needs to see onboarding
  Future<bool> shouldShowOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('hasSeenOnboarding') != true;
  }

  // Mark onboarding as completed
  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasSeenOnboarding', true);
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
