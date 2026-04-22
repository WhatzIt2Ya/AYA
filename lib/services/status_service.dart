// lib/services/status_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class StatusService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Update the user's STATUS field (string)
  Future<void> updateStatus(String uid, String status) async {
    try {
      await _db.collection('users').doc(uid).set(
        {
          "status": status,
          "updatedAt": FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } catch (e) {
      print("🔥 Error updating status: $e");
    }
  }

  /// Stream ALL family members (users collection)
  Stream<List<Map<String, dynamic>>> watchFamily() {
    return _db.collection('users').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();

        return {
          "uid": doc.id,
          "displayName": data["displayName"] ?? "",
          "status": data["status"] ?? "offline",
          "updatedAt": data["updatedAt"] is Timestamp
              ? data["updatedAt"]
              : null,
        };
      }).toList();
    });
  }

  /// Optional: Get a single user once
  Future<Map<String, dynamic>?> getUser(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      if (!doc.exists) return null;

      final data = doc.data() ?? {};

      return {
        "uid": doc.id,
        "displayName": data["displayName"] ?? "",
        "status": data["status"] ?? "offline",
        "updatedAt": data["updatedAt"],
      };
    } catch (e) {
      print("🔥 Error fetching user: $e");
      return null;
    }
  }
}
