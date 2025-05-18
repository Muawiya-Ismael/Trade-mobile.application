

import 'package:flutter/services.dart';
class CardExpiryInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    final newText = newValue.text;

    if (newText.isEmpty) {
      return newValue;
    }

    String digitsOnly = newText.replaceAll(RegExp(r'\D'), '');

    if (digitsOnly.length > 4) {
      digitsOnly = digitsOnly.substring(0, 4);
    }

    String formatted = '';

    if (digitsOnly.isNotEmpty) {
      formatted += digitsOnly[0];

      if (digitsOnly.length > 1) {
        formatted += digitsOnly[1];

        formatted += '/';

        if (digitsOnly.length > 2) {
          formatted += digitsOnly[2];

          if (digitsOnly.length > 3) {
            formatted += digitsOnly[3];
          }
        }
      }
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
