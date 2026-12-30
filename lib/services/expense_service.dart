import 'package:cloud_firestore/cloud_firestore.dart';

class ExpenseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _expenses(String uid) {
    return _firestore.collection('users').doc(uid).collection('expenses');
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getExpenses(String uid) {
    return _expenses(uid).orderBy('date', descending: true).snapshots();
  }

  Future<void> addExpense({
    required String uid,
    required String farmId,
    required String farmName,
    required String title,
    required String category,
    required double amount,
    required DateTime date,
    String notes = '',
  }) async {
    await _expenses(uid).add({
      'farmId': farmId,
      'farmName': farmName,
      'title': title.trim(),
      'category': category,
      'amount': amount,
      'date': Timestamp.fromDate(date),
      'notes': notes.trim(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateExpense({
    required String uid,
    required String expenseId,
    required String farmId,
    required String farmName,
    required String title,
    required String category,
    required double amount,
    required DateTime date,
    String notes = '',
  }) async {
    await _expenses(uid).doc(expenseId).update({
      'farmId': farmId,
      'farmName': farmName,
      'title': title.trim(),
      'category': category,
      'amount': amount,
      'date': Timestamp.fromDate(date),
      'notes': notes.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteExpense({
    required String uid,
    required String expenseId,
  }) async {
    await _expenses(uid).doc(expenseId).delete();
  }
}
