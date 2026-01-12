import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/user_profile.dart';

class AuthService {
  // Lazy initialization to avoid accessing Firebase before it's initialized
  FirebaseAuth? _auth;
  FirebaseFirestore? _firestore;
  
  FirebaseAuth get auth {
    _auth ??= FirebaseAuth.instance;
    return _auth!;
  }
  
  FirebaseFirestore get firestore {
    _firestore ??= FirebaseFirestore.instance;
    return _firestore!;
  }

  User? get currentUser => auth.currentUser;
  Stream<User?> get authStateChanges => auth.authStateChanges();

  // Sign in with email and password
  Future<Map<String, dynamic>> signIn(String email, String password) async {
    try {
      UserCredential userCredential = await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update last login
      await _updateLastLogin(userCredential.user!.uid);

      // Get user profile
      UserProfile? profile = await getUserProfile(userCredential.user!.uid);

      return {
        'success': true,
        'user': userCredential.user,
        'profile': profile,
      };
    } on FirebaseAuthException catch (e) {
      return {
        'success': false,
        'error': _getErrorMessage(e),
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'An unexpected error occurred',
      };
    }
  }

  // Sign up with email and password
  Future<Map<String, dynamic>> signUp(
    String email,
    String password,
    String displayName,
    bool isEngineer,
  ) async {
    try {
      UserCredential userCredential =
          await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Create user profile
      UserProfile profile = UserProfile(
        uid: userCredential.user!.uid,
        email: email,
        displayName: displayName,
        isEngineer: isEngineer,
        createdAt: DateTime.now(),
        lastLogin: DateTime.now(),
      );

      await _createUserProfile(profile);

      return {
        'success': true,
        'user': userCredential.user,
        'profile': profile,
      };
    } on FirebaseAuthException catch (e) {
      return {
        'success': false,
        'error': _getErrorMessage(e),
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'An unexpected error occurred',
      };
    }
  }

  // Sign out
  Future<void> signOut() async {
    await auth.signOut();
  }

  // Get user profile from Firestore
  Future<UserProfile?> getUserProfile(String uid) async {
    try {
      DocumentSnapshot doc =
          await firestore.collection('users').doc(uid).get();

      if (doc.exists) {
        return UserProfile.fromJson(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('Error fetching user profile: $e');
      return null;
    }
  }

  // Create user profile in Firestore
  Future<void> _createUserProfile(UserProfile profile) async {
    await firestore.collection('users').doc(profile.uid).set(profile.toJson());
  }

  // Update last login time
  Future<void> _updateLastLogin(String uid) async {
    await firestore.collection('users').doc(uid).update({
      'lastLogin': DateTime.now().toIso8601String(),
    });
  }

  // Get error message from FirebaseAuthException
  String _getErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email';
      case 'wrong-password':
        return 'Wrong password provided';
      case 'invalid-email':
        return 'Invalid email address';
      case 'user-disabled':
        return 'This user account has been disabled';
      case 'email-already-in-use':
        return 'An account already exists with this email';
      case 'weak-password':
        return 'Password is too weak';
      default:
        return 'Authentication failed: ${e.message}';
    }
  }

  // Reset password
  Future<Map<String, dynamic>> resetPassword(String email) async {
    try {
      await auth.sendPasswordResetEmail(email: email);
      return {
        'success': true,
        'message': 'Password reset email sent',
      };
    } on FirebaseAuthException catch (e) {
      return {
        'success': false,
        'error': _getErrorMessage(e),
      };
    }
  }
}
