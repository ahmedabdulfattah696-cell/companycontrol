import 'dart:convert';
import 'package:flutter/material.dart';

class Base64ImageWidget extends StatelessWidget {
  final String base64String;
  final IconData fallbackIcon;
  final double iconSize;

  const Base64ImageWidget({
    super.key,
    required this.base64String,
    required this.fallbackIcon,
    this.iconSize = 60,
  });

  @override
  Widget build(BuildContext context) {
    if (base64String.trim().isEmpty) {
      return Center(child: Icon(fallbackIcon, size: iconSize, color: Colors.blueGrey));
    }
    try {
      return Image.memory(
        base64Decode(base64String.trim()),
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            Center(child: Icon(Icons.broken_image, size: iconSize, color: Colors.grey)),
      );
    } catch (e) {
      return Center(child: Icon(fallbackIcon, size: iconSize, color: Colors.blueGrey));
    }
  }
}