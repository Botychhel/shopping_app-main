// lib/services/auth_service.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../shared/constants/app_constants.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // User data getter
  User? get currentUser => _auth.currentUser;
  String? get userId => _auth.currentUser?.uid;
  String? get userEmail => _auth.currentUser?.email;

  // Auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // SIGN IN with email/password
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
      await _ensureUserDocumentExists(result.user!);
      return result.user;
    } catch (e) {
      throw e;
    }
  }

  // Static sign in method (for your existing code)
  static Future<User?> signIn(String email, String password) async {
    try {
      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email.trim(), password: password);

      print('✅ Firebase sign in successful: ${userCredential.user?.email}');
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      print('❌ Firebase auth error: ${e.code} - ${e.message}');
      throw e;
    } catch (e) {
      print('❌ General auth error: $e');
      throw e;
    }
  }

  // REGISTER with email/password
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
            'role': 'customer',
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          });

      await _saveUserToSharedPreferences(result.user!);
      return result.user;
    } catch (e) {
      throw e;
    }
  }

  // GOOGLE SIGN IN
  Future<User?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      UserCredential result = await _auth.signInWithCredential(credential);
      User user = result.user!;

      // Ensure user document exists
      await _ensureUserDocumentExists(user);
      await _saveUserToSharedPreferences(user);

      return user;
    } catch (e) {
      print('Google sign in error: $e');
      rethrow;
    }
  }

  // PASSWORD RESET
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } catch (e) {
      throw e.toString();
    }
  }

  // Static password reset (alternative)
  static Future<void> resetPasswordStatic(String email) async {
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email.trim());
    } catch (e) {
      throw e.toString();
    }
  }

  // SIGN OUT
  Future<void> signOut() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.userIdKey);
      await prefs.remove(AppConstants.userEmailKey);
      await prefs.remove(AppConstants.userNameKey);
      await prefs.remove(AppConstants.userImageKey);
      await prefs.remove(AppConstants.isAdminKey);
      await prefs.remove(AppConstants.adminNameKey);
      await prefs.setBool(
        AppConstants.isLoggedInKey,
        false,
      ); // Set to false instead of remove
      await _googleSignIn.signOut();
      await _auth.signOut();
    } catch (e) {
      throw e;
    }
  }

  // CHECK ADMIN STATUS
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

  // GET USER ROLE from Firestore
  Future<String?> getUserRole(String uid) async {
    try {
      DocumentSnapshot userDoc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .get();

      if (userDoc.exists) {
        return userDoc['role'] as String?;
      }
      return null;
    } catch (e) {
      print('Get user role error: $e');
      return null;
    }
  }

  // PRIVATE: Save user to shared preferences
  Future<void> _saveUserToSharedPreferences(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.userIdKey, user.uid);
    await prefs.setString(AppConstants.userEmailKey, user.email ?? '');
    await prefs.setString(
      AppConstants.userNameKey,
      user.displayName ?? user.email!.split('@')[0],
    );
    await prefs.setBool(AppConstants.isLoggedInKey, true);

    if (user.photoURL != null) {
      await prefs.setString(AppConstants.userImageKey, user.photoURL!);
    }
  }

  // PRIVATE: Ensure user document exists
  Future<void> _ensureUserDocumentExists(User user) async {
    final userDoc = await _firestore
        .collection(AppConstants.usersCollection)
        .doc(user.uid)
        .get();

    if (!userDoc.exists) {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .set({
            'uid': user.uid,
            'email': user.email,
            'name': user.displayName ?? user.email!.split('@')[0],
            'photoURL': user.photoURL,
            'role': 'customer',
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          });
    }
  }
}
