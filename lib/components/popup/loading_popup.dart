import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/theme.dart';

class LoadingPopup extends StatelessWidget {
  // ignore: prefer_typing_uninitialized_variables
  final message;
  const LoadingPopup({super.key, this.message});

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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Row(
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Loading...',
                        style: TextStyle(
                          fontSize: CustomTheme().fontSize('lg'),
                          fontWeight: CustomTheme().fontWeight('semibold'),
                        ),
                      ),
                      if (message != null)
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CustomTheme().vGap('md'),
                            Text(
                              message,
                              style: TextStyle(
                                fontSize: CustomTheme().fontSize('sm'),
                              ),
                            )
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
