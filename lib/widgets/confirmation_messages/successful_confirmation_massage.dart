import 'package:another_flushbar/flushbar.dart';
import 'package:flutter/material.dart';

class SuccessfulConfirmationMassage {
  static void show(BuildContext context, String message) {

    Flushbar(
      message: message,
      messageColor: Colors.white,
      duration: const Duration(seconds: 2),
      backgroundColor: Colors.green,
      flushbarPosition: FlushbarPosition.TOP,
    ).show(context);
  }
}
