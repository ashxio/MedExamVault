import 'package:flutter/material.dart';

class DurationChip extends StatelessWidget {
  final int durationInHours;

  const DurationChip({
    super.key,
    required this.durationInHours,
  });

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor;
    if (durationInHours < 10) {
      backgroundColor = Colors.green;
    } else if (durationInHours > 20) {
      backgroundColor = Colors.red;
    } else {
      backgroundColor = Colors.orange;
    }

    return Chip(
      label: Text(
        '$durationInHours H',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: backgroundColor,
      shape: const StadiumBorder(),
      side: BorderSide.none,
    );
  }
}
