import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/theme.dart';

class ProcessPopup extends StatelessWidget {
  const ProcessPopup({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Center(
        child: Container(
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.all(Radius.circular(12)),
            color: Colors.white,
          ),
          width: MediaQuery.of(context).size.width * 0.7,
          padding: const EdgeInsets.symmetric(
            vertical: 16,
            horizontal: 20,
          ),
          child: Row(
            children: [
              SizedBox(
                height: 30,
                width: 30,
                child: CircularProgressIndicator(
                  color: CustomTheme().colors('base'),
                  strokeWidth: 1,
                ),
              ),
              const SizedBox(
                width: 16,
              ),
              Text(
                'Processing...',
                style: TextStyle(
                  fontSize: CustomTheme().fontSize('lg'),
                  fontWeight: CustomTheme().fontWeight('semibold'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
