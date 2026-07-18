// lib/services/receipt_scanner_mobile.dart
import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

class ReceiptScanResult {
  const ReceiptScanResult({this.total, this.tax, this.subtotal, this.rawText = ''});

  final double? total;
  final double? tax;
  final double? subtotal;
  final String rawText;

  bool get hasData => total != null || subtotal != null;
}

class ReceiptScannerService {
  final _picker = ImagePicker();
  final _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);

  bool get isSupported => true;

  Future<ReceiptScanResult?> scanReceipt({required ImageSource source}) async {
    final image = await _picker.pickImage(source: source, imageQuality: 85);
    if (image == null) return null;

    try {
      final inputImage = InputImage.fromFilePath(image.path);
      final recognized = await _textRecognizer.processImage(inputImage);
      final text = recognized.text;

      return _parseReceipt(text);
    } finally {
      // Clean up the temporary file
      try {
        await File(image.path).delete();
      } catch (_) {}
    }
  }

  ReceiptScanResult _parseReceipt(String text) {
    final lines = text.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();

    double? total;
    double? tax;
    double? subtotal;

    // Patterns ordered by specificity — first match wins for each field.
    final totalPatterns = [
      RegExp(r'(?:grand\s*total|total\s*due|amount\s*due|balance\s*due)[:\s]*\$?\s*(\d+[.,]\d{2})', caseSensitive: false),
      RegExp(r'(?:total)[:\s]*\$?\s*(\d+[.,]\d{2})', caseSensitive: false),
      RegExp(r'\$\s*(\d+[.,]\d{2})\s*$', caseSensitive: false),
    ];

    final taxPatterns = [
      RegExp(r'(?:sales\s*tax|tax|hst|gst|vat)[:\s]*\$?\s*(\d+[.,]\d{2})', caseSensitive: false),
    ];

    final subtotalPatterns = [
      RegExp(r'(?:subtotal|sub\s*total|sub-total)[:\s]*\$?\s*(\d+[.,]\d{2})', caseSensitive: false),
    ];

    // Walk lines in reverse — totals tend to be near the bottom.
    for (final line in lines.reversed) {
      // Try subtotal
      if (subtotal == null) {
        for (final pattern in subtotalPatterns) {
          final match = pattern.firstMatch(line);
          if (match != null) {
            subtotal = _parseCurrency(match.group(1)!);
            break;
          }
        }
      }

      // Try tax
      if (tax == null) {
        for (final pattern in taxPatterns) {
          final match = pattern.firstMatch(line);
          if (match != null) {
            tax = _parseCurrency(match.group(1)!);
            break;
          }
        }
      }

      // Try total (only first two patterns — the generic $ pattern is a fallback)
      if (total == null) {
        for (final pattern in totalPatterns.take(2)) {
          final match = pattern.firstMatch(line);
          if (match != null) {
            total = _parseCurrency(match.group(1)!);
            break;
          }
        }
      }
    }

    // Fallback: pick the largest dollar amount on the receipt as total.
    if (total == null) {
      final allAmounts = <double>[];
      final amountPattern = RegExp(r'\$?\s*(\d+[.,]\d{2})');
      for (final line in lines) {
        for (final match in amountPattern.allMatches(line)) {
          final value = _parseCurrency(match.group(1)!);
          if (value != null) allAmounts.add(value);
        }
      }
      if (allAmounts.isNotEmpty) {
        allAmounts.sort();
        total = allAmounts.last;
      }
    }

    return ReceiptScanResult(
      total: total,
      tax: tax,
      subtotal: subtotal,
      rawText: text,
    );
  }

  double? _parseCurrency(String raw) {
    final cleaned = raw.replaceAll(',', '.');
    return double.tryParse(cleaned);
  }

  void dispose() {
    _textRecognizer.close();
  }
}
