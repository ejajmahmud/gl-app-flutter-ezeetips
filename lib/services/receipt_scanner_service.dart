// lib/services/receipt_scanner_service.dart
// Conditional export: uses the real ML Kit scanner on mobile, a no-op stub on web.
export 'receipt_scanner_stub.dart'
    if (dart.library.io) 'receipt_scanner_mobile.dart';
