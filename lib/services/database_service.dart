import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    return doc.data();
  }

  Future<void> saveUserProfile({
    required String uid,
    required String name,
    required String email,
    required String phone,
    required String country,
    required String city,
    required String village,
  }) async {
    await _firestore.collection('users').doc(uid).set({
      'uid': uid,
      'name': name.trim(),
      'email': email.trim(),
      'phone': phone.trim(),
      'country': country.trim(),
      'city': city.trim(),
      'village': village.trim(),
      'role': 'farmer',
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  CollectionReference<Map<String, dynamic>> _farms(String uid) {
    return _firestore.collection('users').doc(uid).collection('farms');
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getFarms(String uid) {
    return _farms(uid).orderBy('updatedAt', descending: true).snapshots();
  }

  Future<void> addFarm(String uid, Map<String, dynamic> data) async {
    await _farms(uid).add(data);
  }

  Future<void> updateFarm(
    String uid,
    String farmId,
    Map<String, dynamic> data,
  ) async {
    await _farms(uid).doc(farmId).update(data);
  }

  // Delete all crop documents before deleting their parent farm.
  // Uses batches to stay within Firestore's 500-write limit.
  Future<void> deleteFarm(String uid, String farmId) async {
    final farmRef = _farms(uid).doc(farmId);
    final cropsSnapshot = await farmRef.collection('crops').get();

    for (var start = 0; start < cropsSnapshot.docs.length; start += 400) {
      final batch = _firestore.batch();
      final end = (start + 400 < cropsSnapshot.docs.length)
          ? start + 400
          : cropsSnapshot.docs.length;

      for (final crop in cropsSnapshot.docs.sublist(start, end)) {
        batch.delete(crop.reference);
      }

      await batch.commit();
    }

    await farmRef.delete();
  }

  CollectionReference<Map<String, dynamic>> _crops(
    String uid,
    String farmId,
  ) {
    return _farms(uid).doc(farmId).collection('crops');
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getCrops(
    String uid,
    String farmId,
  ) {
    return _crops(uid, farmId)
        .orderBy('updatedAt', descending: true)
        .snapshots();
  }

  Future<void> addCrop(
    String uid,
    String farmId,
    Map<String, dynamic> data,
  ) async {
    await _crops(uid, farmId).add(data);
  }

  Future<void> updateCrop(
    String uid,
    String farmId,
    String cropId,
    Map<String, dynamic> data,
  ) async {
    await _crops(uid, farmId).doc(cropId).update(data);
  }

  Future<void> deleteCrop(
    String uid,
    String farmId,
    String cropId,
  ) async {
    await _crops(uid, farmId).doc(cropId).delete();
  }
}
