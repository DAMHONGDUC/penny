import 'package:cloud_firestore/cloud_firestore.dart';

/// Every cloud path of one signed-in user, `users/{uid}/…` (PLAN.md §3).
final class UserStore {
  UserStore(this._db, this.uid);

  static const String users = 'users';

  final FirebaseFirestore _db;
  final String uid;

  FirebaseFirestore get db => _db;

  DocumentReference<Map<String, Object?>> get user => _db.collection(users).doc(uid);

  /// Registered Secure Enclave keys; the unlock functions read them (PLAN.md §2.1).
  CollectionReference<Map<String, Object?>> get devices => user.collection('devices');

  CollectionReference<Map<String, Object?>> get categoryTemplates => user.collection('category_templates');

  CollectionReference<Map<String, Object?>> get months => user.collection('months');

  CollectionReference<Map<String, Object?>> monthCategories(String monthKey) => months.doc(monthKey).collection('categories');

  CollectionReference<Map<String, Object?>> get wallets => user.collection('wallets');

  CollectionReference<Map<String, Object?>> get transactions => user.collection('transactions');

  CollectionReference<Map<String, Object?>> get merchants => user.collection('merchants');

  CollectionReference<Map<String, Object?>> get receipts => user.collection('receipts');

  CollectionReference<Map<String, Object?>> get savedQrs => user.collection('saved_qrs');

  CollectionReference<Map<String, Object?>> get quickNoteMessages => user.collection('quick_note_messages');

  DocumentReference<Map<String, Object?>> get budget => user.collection('settings').doc('budget');

  CollectionReference<Map<String, Object?>> get budgetAlerts => user.collection('budget_alerts');
}
