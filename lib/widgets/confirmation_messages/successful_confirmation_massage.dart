import 'package:another_flushbar/flushbar.dart';
import 'package:flutter/material.dart';

class SuccessfulConfirmationMassage {
  static void show(BuildContext context, String message) {
    final theme = Theme.of(context);

    Flushbar(
      message: message,
      messageColor: theme.colorScheme.onPrimary,
      duration: const Duration(seconds: 2),
      backgroundColor: theme.colorScheme.primary,
      flushbarPosition: FlushbarPosition.TOP,
    ).show(context);
  }
}
