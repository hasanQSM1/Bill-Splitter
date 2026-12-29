import '../models/saved_bill.dart';

abstract class BillsService {
  Future<List<SavedBill>> fetchBills();
  Future<void> saveBill(SavedBill bill);
  Future<void> deleteBill(String id);
}

/// تخزين مؤقت في الذاكرة لحين ربط FirebaseFirestore.
/// عند الربط: أنشئ FirestoreBillsService implements BillsService
/// واستخدم collection('users/{uid}/bills') أو collection('bills').
class InMemoryBillsService implements BillsService {
  final List<SavedBill> _bills = [];

  @override
  Future<List<SavedBill>> fetchBills() async {
    return List.unmodifiable(_bills);
  }

  @override
  Future<void> saveBill(SavedBill bill) async {
    _bills.removeWhere((b) => b.id == bill.id);
    _bills.insert(0, bill);
  }

  @override
  Future<void> deleteBill(String id) async {
    _bills.removeWhere((b) => b.id == id);
  }
}