// lib/models/calculation_entry.dart
class CalculationEntry {
  const CalculationEntry({
    required this.timestamp,
    required this.restaurantName,
    required this.billAmount,
    required this.tipPercent,
    required this.peopleCount,
    required this.tipAmount,
    required this.total,
    required this.perPersonAmount,
    this.taxAmount = 0,
  });

  final DateTime timestamp;
  final String restaurantName;
  final double billAmount;
  final double tipPercent;
  final int peopleCount;
  final double tipAmount;
  final double total;
  final double perPersonAmount;
  final double taxAmount;

  Map<String, dynamic> toMap() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'restaurantName': restaurantName,
      'billAmount': billAmount,
      'tipPercent': tipPercent,
      'peopleCount': peopleCount,
      'tipAmount': tipAmount,
      'total': total,
      'perPersonAmount': perPersonAmount,
      'taxAmount': taxAmount,
    };
  }

  factory CalculationEntry.fromMap(Map<dynamic, dynamic> map) {
    double parseDouble(dynamic value) {
      if (value is num) return value.toDouble();
      return double.tryParse(value?.toString() ?? '') ?? 0;
    }

    int parseInt(dynamic value) {
      if (value is int) return value;
      return int.tryParse(value?.toString() ?? '') ?? 1;
    }

    final timestamp = DateTime.tryParse(map['timestamp']?.toString() ?? '') ?? DateTime.now();

    return CalculationEntry(
      timestamp: timestamp,
      restaurantName: (map['restaurantName']?.toString() ?? '').trim(),
      billAmount: parseDouble(map['billAmount']),
      tipPercent: parseDouble(map['tipPercent']),
      peopleCount: parseInt(map['peopleCount']).clamp(1, 20),
      tipAmount: parseDouble(map['tipAmount']),
      total: parseDouble(map['total']),
      perPersonAmount: parseDouble(map['perPersonAmount']),
      taxAmount: parseDouble(map['taxAmount']),
    );
  }
}
