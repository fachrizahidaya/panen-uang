import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/theme.dart';

class ConfirmPopup extends StatelessWidget {
  final String title;
  final String message;
  // ignore: prefer_typing_uninitialized_variables
  final actionNo;
  // ignore: prefer_typing_uninitialized_variables
  final actionYes;

  const ConfirmPopup(
      {super.key,
      required this.title,
      required this.message,
      this.actionNo,
      this.actionYes});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
      },
      child: Scaffold(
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
            child: Wrap(
              alignment: WrapAlignment.center,
              children: [
                Column(
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(
                      height: 16,
                    ),
                    Text(
                      message,
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          height: 35,
                          width: 80,
                          child: TextButton(
                            onPressed: actionNo,
                            style: CustomTheme().secondaryButton(),
                            child: const Text(
                              'Tidak',
                              style: TextStyle(fontSize: 14),
                            ),
                          ),
                        ),
                        const SizedBox(
                          width: 8,
                        ),
                        SizedBox(
                          height: 35,
                          width: 80,
                          child: TextButton(
                            onPressed: actionYes,
                            style: CustomTheme().primaryButton(),
                            child: const Text(
                              'Ya',
                              style: TextStyle(fontSize: 14),
                            ),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
