import 'package:flutter/material.dart';

class CustomBadge extends StatefulWidget {
  final String label;
  final String size;
  final Color bgColor;
  final Color? textColor;
  const CustomBadge(
      {super.key,
      required this.label,
      required this.size,
      required this.bgColor,
      this.textColor});

  @override
  State<CustomBadge> createState() => _CustomBadgeState();
}

class _CustomBadgeState extends State<CustomBadge> {
  late double fontSize;

  @override
  void initState() {
    super.initState();
    switch (widget.size) {
      case 'xs':
        fontSize = 10;
        break;
      case 'sm':
        fontSize = 12;
        break;
      case 'md':
        fontSize = 14;
        break;
      case 'lg':
        fontSize = 16;
        break;
      default:
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      decoration: BoxDecoration(
        color: widget.bgColor,
        borderRadius: const BorderRadius.all(
          Radius.circular(16),
        ),
      ),
      child: Text(
        widget.label,
        style: TextStyle(
          color: widget.textColor ?? Colors.white,
          fontSize: fontSize,
          fontWeight: FontWeight.w400,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
