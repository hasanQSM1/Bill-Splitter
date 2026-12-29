import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/saved_bill.dart';
import 'bills_service.dart';

class FirestoreBillsService implements BillsService {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  FirestoreBillsService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  Future<String> _ensureUid() async {
    final currentUser = _auth.currentUser;
    if (currentUser != null) return currentUser.uid;
    final credential = await _auth.signInAnonymously();
    final uid = credential.user?.uid;
    if (uid == null) {
      throw StateError('تعذّر إنشاء جلسة مجهولة في Firebase Auth.');
    }
    return uid;
  }

  CollectionReference<Map<String, dynamic>> _billsCollection(String uid) {
    return _firestore.collection('users').doc(uid).collection('bills');
  }

  @override
  Future<List<SavedBill>> fetchBills() async {
    final uid = await _ensureUid();
    final snapshot = await _billsCollection(uid)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs.map((doc) {
      final data = Map<String, dynamic>.from(doc.data() ?? const {});
      data['id'] = data['id'] ?? doc.id;
      return SavedBill.fromJson(data);
    }).toList();
  }

  @override
  Future<void> saveBill(SavedBill bill) async {
    final uid = await _ensureUid();
    await _billsCollection(uid).doc(bill.id).set(
      bill.toJson(),
      SetOptions(merge: true),
    );
  }

  @override
  Future<void> deleteBill(String id) async {
    final uid = await _ensureUid();
    await _billsCollection(uid).doc(id).delete();
  }
}