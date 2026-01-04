// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// class AdminMigration {
//   static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

//   // Method to create an admin user
//   static Future<void> createAdminUser({
//     required String email,
//     required String password,
//     required String name,
//     String? adminCode,
//   }) async {
//     try {
//       // Create Firebase Auth user
//       UserCredential userCredential = await FirebaseAuth.instance
//           .createUserWithEmailAndPassword(
//         email: email,
//         password: password,
//       );

//       // Create user document
//       await _firestore
//           .collection('users')
//           .doc(userCredential.user!.uid)
//           .set({
//         'name': name,
//         'email': email,
//         'isAdmin': true,
//         'createdAt': DateTime.now(),
//         'updatedAt': DateTime.now(),
//       });

//       // Create admin document
//       await _firestore
//           .collection('Admin')
//           .doc(userCredential.user!.uid)
//           .set({
//         'name': name,
//         'email': email,
//         'createdAt': DateTime.now(),
//         'code': adminCode, // Optional admin code for extra security
//         'permissions': ['all'], // All permissions
//       });

//       print('Admin user created successfully: $email');
//     } catch (e) {
//       print('Error creating admin user: $e');
//       rethrow;
//     }
//   }

//   // Method to check if user is admin
//   static Future<bool> isUserAdmin(String userId) async {
//     try {
//       final doc = await _firestore
//           .collection('Admin')
//           .doc(userId)
//           .get();
//       return doc.exists;
//     } catch (e) {
//       print('Error checking admin status: $e');
//       return false;
//     }
//   }

//   // Method to migrate existing user to admin
//   static Future<void> migrateToAdmin(String userId, {String? adminCode}) async {
//     try {
//       // Get user data
//       final userDoc = await _firestore
//           .collection('users')
//           .doc(userId)
//           .get();

//       if (!userDoc.exists) {
//         throw Exception('User not found');
//       }

//       final userData = userDoc.data()!;

//       // Create admin document
//       await _firestore
//           .collection('Admin')
//           .doc(userId)
//           .set({
//         'name': userData['name'],
//         'email': userData['email'],
//         'createdAt': DateTime.now(),
//         'code': adminCode,
//         'permissions': ['all'],
//       });

//       // Update user document
//       await _firestore
//           .collection('users')
//           .doc(userId)
//           .update({
//         'isAdmin': true,
//         'updatedAt': DateTime.now(),
//       });

//       print('User migrated to admin successfully');
//     } catch (e) {
//       print('Error migrating user to admin: $e');
//       rethrow;
//     }
//   }

//   // Method to remove admin privileges
//   static Future<void> removeAdmin(String userId) async {
//     try {
//       // Remove from admin collection
//       await _firestore
//           .collection('Admin')
//           .doc(userId)
//           .delete();

//       // Update user document
//       await _firestore
//           .collection('users')
//           .doc(userId)
//           .update({
//         'isAdmin': false,
//         'updatedAt': DateTime.now(),
//       });

//       print('Admin privileges removed successfully');
//     } catch (e) {
//       print('Error removing admin privileges: $e');
//       rethrow;
//     }
//   }

//   // Method to get all admins
//   static Stream<QuerySnapshot> getAdmins() {
//     return _firestore
//         .collection('Admin')
//         .snapshots();
//   }
// }