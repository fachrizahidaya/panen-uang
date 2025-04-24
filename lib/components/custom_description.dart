import 'package:flutter/material.dart';

class CustomDescription extends StatelessWidget {
  final String text;
  final double fontSize;
  final Color? color;
  final TextAlign textAlign;
  final FontWeight fontWeight;
  final EdgeInsetsGeometry padding;

  const CustomDescription({
    super.key,
    required this.text,
    this.fontSize = 16.0, // Default font size
    this.color, // Default color
    this.textAlign = TextAlign.left, // Default alignment
    this.fontWeight = FontWeight.normal, // Default font weight
    this.padding = const EdgeInsets.all(8.0), // Default padding
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Text(
        text,
        textAlign: textAlign,
        style: TextStyle(
            fontSize: fontSize,
            color: color ?? Colors.grey[600],
            fontWeight: fontWeight),
      ),
    );
  }
}
