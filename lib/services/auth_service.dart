import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../firebase_options.dart';
import '../models/user_model.dart';

/// User-facing exception thrown by [AuthService].
class AuthServiceException implements Exception {
  const AuthServiceException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Handles Firebase Auth sessions and `users/{uid}` RBAC profiles.
class AuthService {
  AuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _firestore.collection('users');

  /// Signs in with email/password and verifies an active `users/{uid}` profile.
  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: password.trim(),
      );
      final uid = credential.user?.uid;
      if (uid == null) {
        throw const AuthServiceException('Sign-in failed. Please try again.');
      }

      final profile = await _fetchUserProfile(uid);
      if (!profile.isActive) {
        await _auth.signOut();
        throw const AuthServiceException(
          'This account has been deactivated by the Owner.',
        );
      }
      return profile;
    } on FirebaseAuthException catch (e) {
      throw AuthServiceException(_mapAuthError(e));
    }
  }

  /// Registers a new Owner account and writes `users/{uid}` with `role: 'OWNER'`.
  Future<UserModel> signUpOwner({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final normalizedEmail = email.trim().toLowerCase();
      final credential = await _auth.createUserWithEmailAndPassword(
        email: normalizedEmail,
        password: password.trim(),
      );
      final uid = credential.user?.uid;
      if (uid == null) {
        throw const AuthServiceException('Account creation failed.');
      }

      final user = UserModel(
        uid: uid,
        name: name.trim(),
        email: normalizedEmail,
        role: 'OWNER',
        isActive: true,
      );

      await _usersRef.doc(uid).set({
        ...user.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });
      return user;
    } on FirebaseAuthException catch (e) {
      throw AuthServiceException(_mapAuthError(e));
    }
  }

  /// Restores the currently signed-in Firebase user profile, if any.
  Future<UserModel?> loadCurrentUser() async {
    final current = _auth.currentUser;
    if (current == null) return null;
    try {
      final profile = await _fetchUserProfile(current.uid);
      if (!profile.isActive) {
        await _auth.signOut();
        return null;
      }
      return profile;
    } catch (_) {
      await _auth.signOut();
      return null;
    }
  }

  /// Streams all `STAFF` accounts (readable by Owner per `firestore.rules`).
  Stream<List<UserModel>> watchStaffMembers() {
    return _usersRef.where('role', isEqualTo: 'STAFF').snapshots().map((
      snapshot,
    ) {
      final list = snapshot.docs
          .map((doc) => UserModel.fromMap(doc.data(), id: doc.id))
          .toList();
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return list;
    });
  }

  /// Owner-only: creates a Staff login using a secondary [FirebaseApp]
  /// so the primary Owner session remains signed in.
  Future<void> createStaff({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    FirebaseApp? secondaryApp;
    try {
      secondaryApp = await Firebase.initializeApp(
        name: 'StaffCreator',
        options: DefaultFirebaseOptions.currentPlatform,
      );
      final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);
      final credential = await secondaryAuth.createUserWithEmailAndPassword(
        email: normalizedEmail,
        password: password.trim(),
      );
      final uid = credential.user?.uid;
      if (uid == null) {
        throw const AuthServiceException('Failed to create staff account.');
      }

      // Primary Owner session writes the Firestore user document.
      await _usersRef.doc(uid).set({
        'uid': uid,
        'name': name.trim(),
        'email': normalizedEmail,
        'role': 'STAFF',
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      });

      await secondaryAuth.signOut();
    } on FirebaseAuthException catch (e) {
      throw AuthServiceException(_mapAuthError(e));
    } finally {
      if (secondaryApp != null) {
        await secondaryApp.delete();
      }
    }
  }

  /// Owner-only: updates a user's display name in `users/{uid}`.
  Future<void> updateProfileName({
    required String uid,
    required String name,
  }) async {
    await _usersRef.doc(uid).update({'name': name.trim()});
  }

  /// Owner-only: toggles a staff member's `isActive` flag.
  Future<void> setStaffActive({
    required String uid,
    required bool isActive,
  }) async {
    await _usersRef.doc(uid).update({'isActive': isActive});
  }

  Future<void> signOut() => _auth.signOut();

  Future<UserModel> _fetchUserProfile(String uid) async {
    final doc = await _usersRef.doc(uid).get();
    final data = doc.data();
    if (!doc.exists || data == null) {
      throw const AuthServiceException(
        'User profile not found in Firestore. Please contact the Owner.',
      );
    }
    return UserModel.fromMap(data, id: doc.id);
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'network-request-failed':
        return 'Network error. Check your internet connection.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }
}
