import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';

/// Firestore-only call signaling. When receiver is online they get "Incoming video call".
/// Stream URLs (send/receive endpoints) will be integrated when you provide them.
class CallService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final Uuid _uuid = const Uuid();

  Future<String> createCall(
    String calleePhoneNumber,
    String calleeName, {
    String? callerName,
  }) async {
    final channelId = _uuid.v4();
    final callerUid = _auth.currentUser?.uid ?? '';
    final callerPhone = _auth.currentUser?.phoneNumber ?? '';

    await _firestore.collection('calls').doc(channelId).set({
      'channelId': channelId,
      'callerUid': callerUid,
      'callerPhone': callerPhone,
      'callerName': callerName ?? 'Someone',
      'calleePhone': calleePhoneNumber,
      'calleeName': calleeName,
      'status': 'ringing',
      'createdAt': FieldValue.serverTimestamp(),
    });

    return channelId;
  }

  Stream<DocumentSnapshot> watchCall(String channelId) {
    return _firestore.collection('calls').doc(channelId).snapshots();
  }

  /// Receiver (online) gets notified via this stream → show "Incoming video call" dialog.
  Stream<QuerySnapshot> watchIncomingCalls(String myPhoneNumber) {
    return _firestore
        .collection('calls')
        .where('calleePhone', isEqualTo: myPhoneNumber)
        .where('status', isEqualTo: 'ringing')
        .snapshots();
  }

  Future<void> acceptCall(String channelId) async {
    await _firestore.collection('calls').doc(channelId).update({
      'status': 'connected',
    });
  }

  Future<void> endCall(String channelId) async {
    await _firestore.collection('calls').doc(channelId).update({
      'status': 'ended',
    });
  }
}
