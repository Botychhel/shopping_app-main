import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../shared/constants/app_constants.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  Future<User?> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      await _saveUserToSharedPreferences(result.user!);
      return result.user;
    } catch (e) {
      throw e;
    }
  }

  Future<User?> signInWithGoogle() async {
    try {
      // Trigger the Google Sign-In flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        return null; // User canceled the sign-in
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Create a new credential
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the Google credential
      UserCredential result = await _auth.signInWithCredential(credential);

      // Check if this is a new user
      if (result.additionalUserInfo?.isNewUser ?? false) {
        // Create user document in Firestore for new users
        await _firestore
            .collection(AppConstants.usersCollection)
            .doc(result.user!.uid)
            .set({
              'name': result.user!.displayName,
              'email': result.user!.email,
              'photoUrl': result.user!.photoURL,
              'createdAt': DateTime.now(),
              'updatedAt': DateTime.now(),
            });
      } else {
        // Update existing user's last login timestamp
        await _firestore
            .collection(AppConstants.usersCollection)
            .doc(result.user!.uid)
            .update({
              'updatedAt': DateTime.now(),
              'lastLoginAt': DateTime.now(),
            });
      }

      await _saveUserToSharedPreferences(result.user!);
      return result.user;
    } catch (e) {
      throw e;
    }
  }

  Future<User?> registerWithEmailAndPassword(
    String email,
    String password,
    String name,
  ) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // Create user document in Firestore
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(result.user!.uid)
          .set({
            'name': name,
            'email': email.trim(),
            'createdAt': DateTime.now(),
            'updatedAt': DateTime.now(),
          });

      await _saveUserToSharedPreferences(result.user!);
      return result.user;
    } catch (e) {
      throw e;
    }
  }

  Future<void> _saveUserToSharedPreferences(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.userIdKey, user.uid);
    await prefs.setString(AppConstants.userEmailKey, user.email ?? '');
    await prefs.setString(AppConstants.userNameKey, user.displayName ?? '');
    await prefs.setString(AppConstants.userImageKey, user.photoURL ?? '');
    await prefs.setBool(AppConstants.isLoggedInKey, true);

    // Check and save admin status
    final isAdmin = await checkAdminStatus(user.uid);
    await prefs.setBool(AppConstants.isAdminKey, isAdmin);
    if (isAdmin) {
      await prefs.setString(AppConstants.adminNameKey, user.displayName ?? '');
    }
  }

  Future<void> signOut() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      await _auth.signOut();
      await _googleSignIn.signOut();
    } catch (e) {
      throw e;
    }
  }

  Future<bool> checkAdminStatus(String userId) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.adminCollection)
          .doc(userId)
          .get();
      return doc.exists;
    } catch (e) {
      return false;
    }
  }

  // Optional: Get current user from SharedPreferences
  static Future<Map<String, dynamic>?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString(AppConstants.userIdKey);

    if (userId == null) return null;

    return {
      'uid': userId,
      'email': prefs.getString(AppConstants.userEmailKey),
      'name': prefs.getString(AppConstants.userNameKey),
      'image': prefs.getString(AppConstants.userImageKey),
      'isAdmin': prefs.getBool(AppConstants.isAdminKey) ?? false,
      'isLoggedIn': prefs.getBool(AppConstants.isLoggedInKey) ?? false,
    };
  }
}
