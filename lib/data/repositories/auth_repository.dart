import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:borrowback/domain/models/app_user.dart';
import 'firestore_date_utils.dart';

/// Abstraction for authentication and user profile operations.
abstract class AuthRepository {
  Stream<AppUser?> get authStateChanges;
  AppUser? get currentUser;

  Future<AppUser> signIn({required String email, required String password});
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
    String? indexNumber,
  });
  Future<void> signOut();
}

/// Firebase Authentication + Firestore user profile implementation.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  AppUser? _cachedUser;

  @override
  AppUser? get currentUser => _cachedUser;

  @override
  Stream<AppUser?> get authStateChanges {
    return _auth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) {
        _cachedUser = null;
        return null;
      }
      final doc =
          await _firestore.collection('users').doc(firebaseUser.uid).get();
      if (doc.exists && doc.data() != null) {
        _cachedUser = AppUser.fromMap(doc.data()!);
      } else {
        _cachedUser = AppUser(
          uid: firebaseUser.uid,
          name: firebaseUser.displayName ?? 'Student',
          email: firebaseUser.email ?? '',
        );
      }
      return _cachedUser;
    });
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final uid = credential.user!.uid;
    final doc = await _firestore.collection('users').doc(uid).get();
    if (doc.exists && doc.data() != null) {
      _cachedUser = AppUser.fromMap(doc.data()!);
    } else {
      _cachedUser = AppUser(
        uid: uid,
        name: credential.user!.displayName ?? email.split('@').first,
        email: email.trim(),
      );
    }
    return _cachedUser!;
  }

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
    String? indexNumber,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await credential.user!.updateDisplayName(name.trim());

    final user = AppUser(
      uid: credential.user!.uid,
      name: name.trim(),
      email: email.trim(),
      indexNumber: indexNumber?.trim(),
    );

    final data = user.toMap()..['createdAt'] = toTimestamp(user.createdAt);
    await _firestore.collection('users').doc(user.uid).set(data);
    _cachedUser = user;
    return user;
  }

  @override
  Future<void> signOut() async {
    _cachedUser = null;
    await _auth.signOut();
  }
}
