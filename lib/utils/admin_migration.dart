// // Migration for existing admin
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// class ExistingAdminMigrator {
//   static Future<void> migrateExistingAdmin() async {
//     try {
//       final firestore = FirebaseFirestore.instance;

//       // Get your existing admin from Firestore
//       final adminQuery = await firestore
//           .collection('Admin') // Your old admin collection
//           .limit(1)
//           .get();

//       if (adminQuery.docs.isNotEmpty) {
//         final oldAdmin = adminQuery.docs.first.data();
//         final email = oldAdmin['username']; // or whatever field has email
//         final password = oldAdmin['password'];

//         print('🔄 Migrating existing admin: $email');

//         // Create in Firebase Auth
//         final UserCredential userCredential = await FirebaseAuth.instance
//             .createUserWithEmailAndPassword(email: email, password: password);

//         // Create in new users collection
//         await firestore.collection('users').doc(userCredential.user!.uid).set({
//           'uid': userCredential.user!.uid,
//           'email': email,
//           'displayName': 'Administrator',
//           'role': 'admin',
//           'createdAt': FieldValue.serverTimestamp(),
//           'updatedAt': FieldValue.serverTimestamp(),
//           'migratedFromOldSystem': true,
//         });

//         print('✅ Existing admin migrated successfully');
//       }
//     } catch (e) {
//       print('❌ Migration error: $e');
//     }
//   }
// }
