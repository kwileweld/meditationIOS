import 'package:flutter/material.dart';

class MeditationCard extends StatelessWidget {
  final String title;
  final String duration;
  final VoidCallback onTap;

  const MeditationCard({super.key, required this.title, required this.duration, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(title),
        subtitle: Text(duration),
        trailing: const Icon(Icons.play_arrow_rounded),
        onTap: onTap,
      ),
    );
  }
}