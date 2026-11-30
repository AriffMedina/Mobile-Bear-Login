import 'package:flutter/material.dart';

/// Read-only field that opens a date picker on tap; shows "Sin registrar" when empty.
class DateField extends StatelessWidget {
  const DateField({super.key, required this.label, required this.value, required this.onTap});

  final String label;
  final DateTime? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final date = value;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.calendar_today_rounded),
        ),
        child: Text(date == null ? 'Sin registrar' : '${date.day}/${date.month}/${date.year}'),
      ),
    );
  }
}
