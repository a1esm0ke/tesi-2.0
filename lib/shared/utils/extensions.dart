import 'package:flutter/material.dart';

extension BuildContextX on BuildContext {
  void showSnackBar(String message,
      {Color? backgroundColor, Duration? duration}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        duration: duration ?? const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void showErrorSnackBar(String message) {
    showSnackBar(message, backgroundColor: const Color(0xFFE03E3E));
  }

  void showSuccessSnackBar(String message) {
    showSnackBar(message, backgroundColor: const Color(0xFF2E7D32));
  }

  void showWarningSnackBar(String message) {
    showSnackBar(message, backgroundColor: const Color(0xFFFF9800));
  }
}

extension StringX on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  String toTitleCase() {
    return split(' ').map((String w) => w.capitalize()).join(' ');
  }

  bool get isValidEmail =>
      RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(this);
}

extension DateTimeX on DateTime {
  String toIsoString() => toUtc().toIso8601String();

  String formatForDisplay() {
    return '${day.toString().padLeft(2, '0')}/${month.toString().padLeft(2, '0')}/$year';
  }
}

extension IterableX<T> on Iterable<T> {
  T? firstWhereOrNull(bool Function(T) test) {
    for (final T element in this) {
      if (test(element)) return element;
    }
    return null;
  }
}

extension MapX<K, V> on Map<K, V> {
  V? getValueOrNull(K key) {
    return this[key];
  }
}
