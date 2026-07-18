// lib/services/storage_service.dart
import 'package:hive_flutter/hive_flutter.dart';

import '../models/calculation_entry.dart';

class StorageService {
  static const String _boxName = 'ezeetips_box';
  static const String _historyKey = 'calculation_history';
  static late Box<dynamic> _box;

  static Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox<dynamic>(_boxName);
  }

  Future<List<CalculationEntry>> getEntries() async {
    try {
      final raw = _box.get(_historyKey, defaultValue: <dynamic>[]);
      if (raw is! List) return <CalculationEntry>[];

      final entries = <CalculationEntry>[];
      for (final item in raw) {
        if (item is Map) {
          entries.add(CalculationEntry.fromMap(item));
        }
      }

      entries.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return entries;
    } catch (_) {
      return <CalculationEntry>[];
    }
  }

  Future<void> addEntry(CalculationEntry entry) async {
    final entries = await getEntries();
    entries.insert(0, entry);
    if (entries.length > 50) {
      entries.removeRange(50, entries.length);
    }
    await _saveEntries(entries);
  }

  Future<void> deleteEntryAt(int index) async {
    final entries = await getEntries();
    if (index < 0 || index >= entries.length) return;
    entries.removeAt(index);
    await _saveEntries(entries);
  }

  Future<void> clearHistory() async {
    await _box.put(_historyKey, <dynamic>[]);
  }

  Future<void> _saveEntries(List<CalculationEntry> entries) async {
    final data = entries.map((e) => e.toMap()).toList(growable: false);
    await _box.put(_historyKey, data);
  }
}

