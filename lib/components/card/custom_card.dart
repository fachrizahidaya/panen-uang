import 'package:flutter/material.dart';

class CustomCard extends StatelessWidget {
  final Widget child;
  final bool? canUpdate;

  const CustomCard({super.key, required this.child, this.canUpdate});

  @override
  Widget build(BuildContext context) {
    return Container(
        padding: const EdgeInsets.only(right: 2),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: child),
            // if (canUpdate == true)
            const Icon(
              Icons.chevron_right,
            )
          ],
        ));
  }
}
