// lib/widgets/currency_input_formatter.dart
import 'package:flutter/services.dart';

class CurrencyInputFormatter extends TextInputFormatter {
  static final RegExp _regExp = RegExp(r'^\d+(\.\d{0,2})?$');

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text;
    if (text.isEmpty) return newValue;

    if (text.startsWith('.')) {
      return TextEditingValue(
        text: '0$text',
        selection: const TextSelection.collapsed(offset: 2),
      );
    }

    if (_regExp.hasMatch(text)) {
      return newValue;
    }

    return oldValue;
  }
}

