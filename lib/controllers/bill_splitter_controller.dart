import 'package:flutter/foundation.dart';
import '../models/custom_item.dart';
import '../models/saved_bill.dart';
import '../services/bills_service.dart';

class BillSplitterController extends ChangeNotifier {
  final BillsService _billsService;

  BillSplitterController({BillsService? billsService})
      : _billsService = billsService ?? InMemoryBillsService();

  String _billTitle = '';
  DateTime _billDate = DateTime.now();
  double _totalBill = 0.0;
  int _sharedPeopleCount = 2;
  final List<CustomItem> _customItems = [];
  final List<SavedBill> _savedBills = [];
  bool _hasCalculated = false;
  bool _isLoadingBills = false;

  String get billTitle => _billTitle;
  DateTime get billDate => _billDate;
  double get totalBill => _totalBill;
  int get sharedPeopleCount => _sharedPeopleCount;
  List<CustomItem> get customItems => List.unmodifiable(_customItems);
  List<SavedBill> get savedBills => List.unmodifiable(_savedBills);
  bool get hasCalculated => _hasCalculated;
  bool get isLoadingBills => _isLoadingBills;

  double get totalCustomDeductions =>
      _customItems.fold(0.0, (sum, item) => sum + item.amount);

  double get remainingBill =>
      (_totalBill - totalCustomDeductions).clamp(0.0, double.infinity);

  double get perPersonShare =>
      _sharedPeopleCount > 0 ? remainingBill / _sharedPeopleCount : 0.0;

  bool get isDeductionExceeded =>
      totalCustomDeductions > _totalBill && _totalBill > 0;

  Future<void> loadBills() async {
    _isLoadingBills = true;
    notifyListeners();
    try {
      final items = await _billsService.fetchBills();
      _savedBills
        ..clear()
        ..addAll(items);
    } finally {
      _isLoadingBills = false;
      notifyListeners();
    }
  }

  void setBillTitle(String value) {
    _billTitle = value;
    notifyListeners();
  }

  void setBillDate(DateTime date) {
    _billDate = DateTime(date.year, date.month, date.day);
    notifyListeners();
  }

  void setTotalBill(String value) {
    final parsed = double.tryParse(value.trim()) ?? 0.0;
    _totalBill = parsed < 0 ? 0.0 : parsed;
    _hasCalculated = false;
    notifyListeners();
  }

  void incrementPeople() {
    _sharedPeopleCount++;
    _hasCalculated = false;
    notifyListeners();
  }

  void decrementPeople() {
    if (_sharedPeopleCount > 1) {
      _sharedPeopleCount--;
      _hasCalculated = false;
      notifyListeners();
    }
  }

  void addCustomItem(String name, double amount) {
    if (amount <= 0) return;
    _customItems.add(
      CustomItem(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: name.trim().isEmpty ? 'شخص مستثنى' : name.trim(),
        amount: amount,
      ),
    );
    _hasCalculated = false;
    notifyListeners();
  }

  void removeCustomItem(String id) {
    _customItems.removeWhere((item) => item.id == id);
    _hasCalculated = false;
    notifyListeners();
  }

  Future<void> calculateAndSaveSplit() async {
    if (_totalBill <= 0 || isDeductionExceeded) return;
    _hasCalculated = true;

    final bill = SavedBill(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: _billTitle.trim().isEmpty ? 'فاتورة بدون اسم' : _billTitle.trim(),
      totalBill: _totalBill,
      sharedPeopleCount: _sharedPeopleCount,
      remainingBill: remainingBill,
      perPersonShare: perPersonShare,
      customItems: List<CustomItem>.from(_customItems),
      createdAt: _billDate,
    );

    await _billsService.saveBill(bill);
    await loadBills();
  }

  Future<void> deleteSavedBill(String id) async {
    await _billsService.deleteBill(id);
    await loadBills();
  }

  void loadBillIntoEditor(SavedBill bill) {
    _billTitle = bill.title;
    _billDate = bill.createdAt;
    _totalBill = bill.totalBill;
    _sharedPeopleCount = bill.sharedPeopleCount;
    _customItems
      ..clear()
      ..addAll(bill.customItems);
    _hasCalculated = true;
    notifyListeners();
  }

  void reset() {
    _billTitle = '';
    _billDate = DateTime.now();
    _totalBill = 0.0;
    _sharedPeopleCount = 2;
    _customItems.clear();
    _hasCalculated = false;
    notifyListeners();
  }
}