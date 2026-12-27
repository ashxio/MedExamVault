import 'package:flutter/material.dart';

import 'duration_chip.dart';

class NoteCard extends StatelessWidget {
  final String title;
  final String subject;
  final String preview;
  final int durationInHours;
  final VoidCallback onTap;

  const NoteCard({
    super.key,
    required this.title,
    required this.subject,
    required this.preview,
    required this.durationInHours,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const Icon(Icons.note_alt_outlined),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text('$subject • $preview'),
        trailing: DurationChip(durationInHours: durationInHours),
        onTap: onTap,
      ),
    );
  }
}
