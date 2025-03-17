import 'package:flutter/material.dart';
import 'package:panen_uang_app/providers/user_provider.dart';
import 'package:provider/provider.dart';

class CustomTitleUserLoggedIn extends StatelessWidget {
  final String username;
  final String role;

  const CustomTitleUserLoggedIn(
      {super.key, required this.username, required this.role});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          user?.name ?? 'No data',
          style: const TextStyle(
            fontSize: 18,
          ),
        ),
        Text(
          user?.role ?? "No data",
          style: TextStyle(fontSize: 12, color: Colors.grey[400]),
        ),
      ],
    );
  }
}
