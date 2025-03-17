import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/theme.dart';

class FormGroup extends StatelessWidget {
  // ignore: prefer_typing_uninitialized_variables
  final label;
  // ignore: prefer_typing_uninitialized_variables
  final formControl;
  final bool req;
  final bool? disabled;

  const FormGroup({
    super.key,
    this.label,
    this.formControl,
    this.req = false,
    this.disabled,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDisabled = disabled ?? false;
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
        // SizedBox(height: 40, child: formControl),
        AbsorbPointer(
          absorbing: isDisabled, // Prevent interactions when disabled
          child: Opacity(
            opacity: isDisabled ? 0.5 : 1.0, // Adjust opacity if disabled
            child: formControl,
          ),
        ),
      ],
    );
  }
}
