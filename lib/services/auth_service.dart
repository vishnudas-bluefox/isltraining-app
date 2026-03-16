import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Cached phone for email users (loaded from Firestore on sign-in).
  String? _cachedPhoneNumber;

  User? get currentUser => _auth.currentUser;

  String? get currentUserPhone {
    final user = _auth.currentUser;
    if (user == null) return null;
    if (_cachedPhoneNumber != null) return _cachedPhoneNumber;
    final p = user.phoneNumber;
    if (p == null) return null;
    return _normalizePhone(p);
  }

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Sign up with email, password, and phone number (for contact matching).
  Future<String?> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String phoneNumber,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = cred.user?.uid;
      if (uid == null) return null;
      _cachedPhoneNumber = _normalizePhone(phoneNumber);
      await _firestore.collection('users').doc(uid).set({
        'uid': uid,
        'email': email.trim(),
        'phoneNumber': _cachedPhoneNumber,
        'lastSeen': FieldValue.serverTimestamp(),
        'isActive': true,
      }, SetOptions(merge: true));
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Sign up failed';
    }
  }

  /// Load current user's phone from Firestore. Call when app starts so incoming calls work after restart.
  Future<void> loadUserPhoneIfNeeded() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null || _cachedPhoneNumber != null) return;
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      final phone = doc.data()?['phoneNumber'] as String?;
      if (phone != null && phone.isNotEmpty) _cachedPhoneNumber = _normalizePhone(phone);
    } catch (_) {}
  }

  /// Sign in with email and password. Loads phone from Firestore for presence/calls.
  Future<String?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = _auth.currentUser?.uid;
      if (uid == null) return null;
      final doc = await _firestore.collection('users').doc(uid).get();
      final data = doc.data();
      _cachedPhoneNumber = data?['phoneNumber'] as String?;
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Sign in failed';
    }
  }

  String _normalizePhone(String phone) {
    String p = phone.replaceAll(RegExp(r'[^\d+]'), '');
    if (!p.startsWith('+')) p = '+91$p';
    return p;
  }

  Future<void> signOut() async {
    final uid = _auth.currentUser?.uid;
    if (uid != null) {
      try {
        await _firestore.collection('users').doc(uid).update({
          'isActive': false,
          'lastSeen': FieldValue.serverTimestamp(),
        });
      } catch (_) {}
    }
    _cachedPhoneNumber = null;
    await _auth.signOut();
  }
}
