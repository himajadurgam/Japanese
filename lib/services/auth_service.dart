import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  static Future<void> signInWithGoogleWeb() async {
    try {
      final provider = GoogleAuthProvider();
      
      // Always show account picker
      provider.setCustomParameters({
        'prompt': 'select_account',
      });
      
      final userCred = await FirebaseAuth.instance.signInWithPopup(provider);
      final user = userCred.user;
      
      if (user == null) return;

      final userRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
      
      // Use transaction to safely create/update user
      await FirebaseFirestore.instance.runTransaction((tx) async {
        final snap = await tx.get(userRef);
        
        if (!snap.exists) {
          // New user - create document
          tx.set(userRef, {
            'uid': user.uid,
            'name': user.displayName ?? 'User',
            'email': user.email ?? '',
            'photoUrl': user.photoURL ?? '',
            'japaneseScore': 0,
            'italianScore': 0,
            'totalScore': 0,
            'japaneseWordsLearned': 0,
            'italianWordsLearned': 0,
            'totalQuizzesTaken': 0,
            'createdAt': FieldValue.serverTimestamp(),
            'lastLoginAt': FieldValue.serverTimestamp(),
          });
        } else {
          // Existing user - update login time and profile
          tx.update(userRef, {
            'name': user.displayName ?? 'User',
            'email': user.email ?? '',
            'photoUrl': user.photoURL ?? '',
            'lastLoginAt': FieldValue.serverTimestamp(),
          });
        }
      });
    } catch (e) {
      print('Error signing in: $e');
      rethrow;
    }
  }

  static Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
  }
}