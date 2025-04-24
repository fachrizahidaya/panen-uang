import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final Color? backgroundColor;
  final double fontSize;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double? width;
  final bool isLoading;
  final bool disabled;

  const CustomButton(
      {super.key,
      required this.label,
      required this.onPressed,
      this.backgroundColor,
      this.fontSize = 16.0,
      this.padding =
          const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
      this.borderRadius = 8,
      this.width,
      this.isLoading = false,
      this.disabled = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
        width: width ?? double.infinity,
        child: ElevatedButton(
            onPressed: disabled || isLoading ? null : onPressed,
            style: ElevatedButton.styleFrom(
                backgroundColor: disabled || isLoading
                    ? Colors.grey[400]
                    : (backgroundColor ?? Colors.indigo[500]),
                padding: padding,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(borderRadius))),
            child: isLoading
                ? SizedBox(
                    height: fontSize,
                    width: fontSize,
                    child: const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    label,
                    style: TextStyle(
                        fontSize: fontSize,
                        color: disabled ? Colors.grey[700] : Colors.white),
                  )));
  }
}
