// lib/services/receipt_scanner_stub.dart
// Web-safe stub — same API as the mobile implementation but scanning is unavailable.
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
  bool get isSupported => false;

  Future<ReceiptScanResult?> scanReceipt({required ImageSource source}) async {
    return null;
  }

  void dispose() {}
}
