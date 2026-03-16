import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PresenceService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  Timer? _presenceTimer;

  void startPresence() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    if (_presenceTimer != null) return;

    _updateActive(true);

    _presenceTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _updateActive(true);
    });
  }

  void stopPresence() {
    _presenceTimer?.cancel();
    _updateActive(false);
  }

  Future<void> _updateActive(bool active) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    await _firestore.collection('users').doc(uid).update({
      'isActive': active,
      'lastSeen': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot> getActiveUsers() {
    return _firestore
        .collection('users')
        .where('isActive', isEqualTo: true)
        .snapshots();
  }

  /// Other users (excluding current) who are currently active in the app.
  Future<List<Map<String, dynamic>>> getOtherActiveUsers() async {
    final myUid = _auth.currentUser?.uid;
    if (myUid == null) return [];
    final snapshot = await _firestore
        .collection('users')
        .where('isActive', isEqualTo: true)
        .get();
    final list = <Map<String, dynamic>>[];
    for (final doc in snapshot.docs) {
      if (doc.id == myUid) continue;
      final data = doc.data();
      final phone = data['phoneNumber'] as String?;
      if (phone == null || phone.isEmpty) continue;
      list.add({
        'uid': doc.id,
        'email': data['email'] as String?,
        'phoneNumber': phone,
        'displayName': (data['email'] as String?) ?? phone,
      });
    }
    return list;
  }

  /// All registered app users (excluding current). Includes active and inactive.
  Future<List<Map<String, dynamic>>> getAllRegisteredUsers() async {
    final myUid = _auth.currentUser?.uid;
    if (myUid == null) return [];
    final snapshot = await _firestore.collection('users').get();
    final list = <Map<String, dynamic>>[];
    for (final doc in snapshot.docs) {
      if (doc.id == myUid) continue;
      final data = doc.data();
      final phone = data['phoneNumber'] as String? ?? '';
      final email = data['email'] as String? ?? '';
      if (phone.isEmpty && email.isEmpty) continue;
      list.add({
        'uid': doc.id,
        'email': email,
        'phoneNumber': phone,
        'displayName': email.isNotEmpty ? email : phone,
        'isActive': data['isActive'] == true,
      });
    }
    list.sort((a, b) =>
        (a['displayName'] as String).compareTo(b['displayName'] as String));
    return list;
  }

  Future<Map<String, bool>> getActivePhoneNumbers(Set<String> phoneNumbers) async {
    if (phoneNumbers.isEmpty) return {};
    final normalized = phoneNumbers.map((p) => _normalize(p)).where((p) => p.isNotEmpty).toSet();
    final result = <String, bool>{};
    final list = normalized.toList();
    for (var i = 0; i < list.length; i += 10) {
      final chunk = list.skip(i).take(10).toList();
      final snapshot = await _firestore
          .collection('users')
          .where('phoneNumber', whereIn: chunk)
          .where('isActive', isEqualTo: true)
          .get();
      for (final doc in snapshot.docs) {
        final phone = doc.get('phoneNumber') as String?;
        if (phone != null) result[phone] = true;
      }
    }
    return result;
  }

  String _normalize(String phone) {
    String p = phone.replaceAll(RegExp(r'[^\d+]'), '');
    if (!p.startsWith('+')) p = '+91$p';
    return p;
  }
}
