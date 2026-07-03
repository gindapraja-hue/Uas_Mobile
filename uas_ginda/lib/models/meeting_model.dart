import 'package:flutter/material.dart';

class Meeting {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String content;
  final String date; // Tambahkan ini

  Meeting({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.content,
    required this.date,
  });
}