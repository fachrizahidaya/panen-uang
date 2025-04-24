import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/theme.dart';

class ViewText extends StatelessWidget {
  final String viewLabel;
  final String viewValue;
  const ViewText({super.key, required this.viewLabel, required this.viewValue});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          viewLabel,
          style: TextStyle(
            fontSize: CustomTheme().fontSize('md'),
          ),
        ),
        CustomTheme().vGap('xs'),
        Text(
          viewValue,
          style: TextStyle(
              fontSize: CustomTheme().fontSize('lg'),
              fontWeight: CustomTheme().fontWeight('semibold')),
        ),
      ],
    );
  }
}
