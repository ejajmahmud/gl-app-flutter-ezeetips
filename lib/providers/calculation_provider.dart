// lib/providers/calculation_provider.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/calculation_entry.dart';
import '../services/storage_service.dart';

class CalculationProvider extends ChangeNotifier {
  CalculationProvider({required StorageService storageService}) : _storageService = storageService;

  final StorageService _storageService;

  double _billAmount = 0;
  String _restaurantName = '';
  double _tipPercent = 15;
  double? _manualTipAmount;
  int _peopleCount = 1;
  bool _roundTotal = false;
  bool _isBusy = false;
  List<CalculationEntry> _history = <CalculationEntry>[];

  // Tax exclusion fields
  double _taxAmount = 0;
  bool _excludeTax = false;

  double get billAmount => _billAmount;
  String get restaurantName => _restaurantName;
  double get tipPercent => _tipPercent;
  double? get manualTipAmount => _manualTipAmount;
  bool get isManualTipEnabled => _manualTipAmount != null;
  int get peopleCount => _peopleCount;
  bool get roundTotal => _roundTotal;
  bool get isBusy => _isBusy;
  List<CalculationEntry> get history => _history;
  double get taxAmount => _taxAmount;
  bool get excludeTax => _excludeTax;

  /// The base amount used for tip calculation (pre-tax if tax exclusion is on).
  double get _tipBase {
    if (_excludeTax && _taxAmount > 0) {
      final base = _billAmount - _taxAmount;
      return base > 0 ? base : 0;
    }
    return _billAmount;
  }

  double get tipAmount {
    if (_billAmount <= 0) return 0;
    final baseTip = _manualTipAmount ?? (_tipBase * (_tipPercent / 100));
    if (_roundTotal) return total - _billAmount;
    return baseTip;
  }

  double get total {
    if (_billAmount <= 0) return 0;
    final baseTip = _manualTipAmount ?? (_tipBase * (_tipPercent / 100));
    final rawTotal = _billAmount + baseTip;
    if (_roundTotal) return rawTotal.roundToDouble();
    return rawTotal;
  }

  double get perPersonAmount {
    if (_billAmount <= 0) return 0;
    return total / _peopleCount;
  }

  bool get canSave => _billAmount > 0;

  double get effectiveTipPercent {
    if (_billAmount <= 0) return _tipPercent;
    final baseTip = _manualTipAmount ?? (_tipBase * (_tipPercent / 100));
    return (baseTip / _billAmount) * 100;
  }

  // ---------------------------------------------------------------------------
  // Stats getters (computed from history)
  // ---------------------------------------------------------------------------

  double get statsTotalTips =>
      _history.fold(0.0, (sum, e) => sum + e.tipAmount);

  double get statsTotalSpent =>
      _history.fold(0.0, (sum, e) => sum + e.total);

  double get statsAverageTipPercent {
    if (_history.isEmpty) return 0;
    return _history.fold(0.0, (sum, e) => sum + e.tipPercent) / _history.length;
  }

  int get statsCalculationCount => _history.length;

  String get statsMostVisited {
    if (_history.isEmpty) return '';
    final counts = <String, int>{};
    for (final entry in _history) {
      final name = entry.restaurantName.trim();
      if (name.isEmpty) continue;
      counts[name] = (counts[name] ?? 0) + 1;
    }
    if (counts.isEmpty) return '';
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.first.key;
  }

  int get statsMostVisitedCount {
    if (statsMostVisited.isEmpty) return 0;
    return _history.where((e) => e.restaurantName.trim() == statsMostVisited).length;
  }

  double get statsAveragePerPerson {
    if (_history.isEmpty) return 0;
    final splits = _history.where((e) => e.peopleCount > 1).toList();
    if (splits.isEmpty) return 0;
    return splits.fold(0.0, (sum, e) => sum + e.perPersonAmount) / splits.length;
  }

  /// Returns monthly totals for the last 6 months: [{month, tips, spent}].
  List<MonthlyStats> get statsMonthly {
    if (_history.isEmpty) return [];
    final now = DateTime.now();
    final months = <MonthlyStats>[];

    for (int i = 5; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i, 1);
      final entries = _history.where((e) =>
          e.timestamp.year == month.year && e.timestamp.month == month.month);
      final tips = entries.fold(0.0, (sum, e) => sum + e.tipAmount);
      final spent = entries.fold(0.0, (sum, e) => sum + e.total);
      final count = entries.length;
      months.add(MonthlyStats(month: month, tips: tips, spent: spent, count: count));
    }
    return months;
  }

  // ---------------------------------------------------------------------------
  // Setters
  // ---------------------------------------------------------------------------

  void setBillAmount(double value) {
    _billAmount = value < 0 ? 0 : value;
    notifyListeners();
  }

  void setRestaurantName(String value) {
    _restaurantName = value;
    notifyListeners();
  }

  void setTipPercent(double value) {
    _manualTipAmount = null;
    _tipPercent = value.clamp(0, 30);
    notifyListeners();
  }

  void setQuickTip(int percent) {
    _manualTipAmount = null;
    _tipPercent = percent.toDouble().clamp(0, 30);
    notifyListeners();
  }

  void setManualTipAmount(double? value) {
    if (value == null) {
      _manualTipAmount = null;
      notifyListeners();
      return;
    }
    _manualTipAmount = value < 0 ? 0 : value;
    notifyListeners();
  }

  void setTaxAmount(double value) {
    _taxAmount = value < 0 ? 0 : value;
    notifyListeners();
  }

  void toggleExcludeTax(bool value) {
    _excludeTax = value;
    notifyListeners();
  }

  Future<void> incrementPeople() async {
    if (_peopleCount >= 20) return;
    _peopleCount += 1;
    HapticFeedback.selectionClick();
    notifyListeners();
  }

  Future<void> decrementPeople() async {
    if (_peopleCount <= 1) return;
    _peopleCount -= 1;
    HapticFeedback.selectionClick();
    notifyListeners();
  }

  void toggleRoundTotal(bool value) {
    _roundTotal = value;
    notifyListeners();
  }

  void reset() {
    _billAmount = 0;
    _restaurantName = '';
    _tipPercent = 15;
    _manualTipAmount = null;
    _peopleCount = 1;
    _roundTotal = false;
    _taxAmount = 0;
    _excludeTax = false;
    notifyListeners();
  }

  Future<void> loadHistory() async {
    _history = await _storageService.getEntries();
    notifyListeners();
  }

  Future<void> saveCurrentCalculation() async {
    if (!canSave || _isBusy) return;
    _isBusy = true;
    notifyListeners();

    final entry = CalculationEntry(
      timestamp: DateTime.now(),
      restaurantName: _restaurantName.trim(),
      billAmount: _billAmount,
      tipPercent: effectiveTipPercent,
      peopleCount: _peopleCount,
      tipAmount: tipAmount,
      total: total,
      perPersonAmount: perPersonAmount,
      taxAmount: _excludeTax ? _taxAmount : 0,
    );

    await _storageService.addEntry(entry);
    _history = await _storageService.getEntries();

    _isBusy = false;
    notifyListeners();
  }

  Future<void> deleteHistoryAt(int index) async {
    await _storageService.deleteEntryAt(index);
    _history = await _storageService.getEntries();
    notifyListeners();
  }

  Future<void> clearHistory() async {
    await _storageService.clearHistory();
    _history = <CalculationEntry>[];
    notifyListeners();
  }
}

class MonthlyStats {
  const MonthlyStats({
    required this.month,
    required this.tips,
    required this.spent,
    required this.count,
  });

  final DateTime month;
  final double tips;
  final double spent;
  final int count;
}
