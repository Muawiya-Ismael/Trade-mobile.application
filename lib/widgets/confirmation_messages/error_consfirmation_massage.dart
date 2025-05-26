import 'package:another_flushbar/flushbar.dart';
import 'package:flutter/material.dart';

class ErrorConfirmationMassage {
  static void show(BuildContext context, String message) {
    final theme = Theme.of(context);

    Flushbar(
      message: message,
      messageColor: Colors.black,
      duration: const Duration(seconds: 2),
      backgroundColor: theme.colorScheme.error,
      flushbarPosition: FlushbarPosition.TOP,
    ).show(context);
  }
}
