import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';

void errorToast(String text) {
  toastification.show(
      autoCloseDuration: const Duration(seconds: 3),
      style: ToastificationStyle.fillColored,
      showProgressBar: true,
      title: Text(text),
      type: ToastificationType.error);
}
