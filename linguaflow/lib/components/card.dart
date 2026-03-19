import 'dart:math';
import 'package:flutter/material.dart';

class FlashcardWidget extends StatelessWidget {
  final String text;
  final bool isFront;
  final VoidCallback onTap;

  const FlashcardWidget({
    super.key,
    required this.text,
    required this.isFront,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        color: isFront ? Colors.indigo : Colors.white,
        child: Container(
          width: double.infinity,
          height: 300,
          alignment: Alignment.center,
          padding: const EdgeInsets.all(24),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: isFront ? Colors.white : Colors.indigo,
            ),
          ),
        ),
      ),
    );
  }
}