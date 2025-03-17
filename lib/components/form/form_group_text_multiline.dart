import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/theme.dart';

class FormGroupTextMultiline extends StatelessWidget {
  // ignore: prefer_typing_uninitialized_variables
  final label;
  // ignore: prefer_typing_uninitialized_variables
  final formControl;
  final bool req;
  const FormGroupTextMultiline(
      {super.key, this.label, this.formControl, this.req = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: CustomTheme().fontSize('md'),
              ),
            ),
            CustomTheme().hGap('sm'),
            if (req)
              Text(
                '*',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: CustomTheme().fontSize('md'),
                  fontWeight: CustomTheme().fontWeight('bold'),
                ),
              ),
          ],
        ),
        const SizedBox(
          height: 6,
        ),
        Container(child: formControl),
      ],
    );
  }
}
