import 'package:flutter/material.dart';

class BlurryLine extends StatelessWidget {
  const BlurryLine({super.key, required this.width, this.height = 16});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(height / 2),
      ),
    );
  }
}
