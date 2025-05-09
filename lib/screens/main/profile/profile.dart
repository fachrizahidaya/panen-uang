import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:panen_uang_app/components/form/dynamic_form_bottom_sheet.dart';
import 'package:panen_uang_app/components/list-widget/custom_list_widget.dart';
import 'package:panen_uang_app/helpers/show_form_bottom_sheet.dart';
import 'package:panen_uang_app/helpers/show_result_dialog.dart';
import 'package:panen_uang_app/providers/user_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

final List<Map<String, String>> menuList = [
  {"title": "Change Password", "onTap": "", "route": ""},
  {"title": "EULA", "onTap": "", "route": "/eula"},
  {"title": "Privacy Policy", "onTap": "", "route": "/privacy-policy"},
  {"title": "Terms and Conditions", "onTap": "", "route": "/terms-conditions"},
];

class ChangePasswordService extends ChangeNotifier {
  final String baseUrl = '${dotenv.env['API_URL']}/users/change-password';

  Future<void> updatePassword(BuildContext context, String newPassword,
      ValueNotifier<bool> isLoading) async {
    try {
      isLoading.value = true;

      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('access_token');

      final body = jsonEncode({'password': newPassword});
      final response = await http.post(Uri.parse(baseUrl),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json'
          },
          body: body);

      if (response.statusCode == 200) {
        await prefs.remove('access_token');
        if (context.mounted) {
          Provider.of<UserProvider>(context, listen: false).logoutUser();
          Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
        } else {
          if (context.mounted) {
            showResultDialog(
              context: context,
              success: false,
              actionType: '',
            );
          }
        }

        final responseData = jsonDecode(response.body);
        return responseData['message'];
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to update password');
      }
    } catch (e) {
      throw Exception('Error updating password: $e');
    }
  }
}

class _ProfileScreenState extends State<ProfileScreen> {
  void _showChangePasswordForm(
      // User?
      ) {
    final TextEditingController newPasswordController = TextEditingController();

    final fields = [
      FormFieldData(
          label: 'New Password',
          controller: newPasswordController,
          hint: '',
          fieldType: FieldType.password,
          isRequired: true,
          isPassword: true),
    ];

    final isSubmitting = ValueNotifier<bool>(false);

    showFormBottomSheet(
        context: context,
        fields: fields,
        title: 'Ganti Password',
        submitLabel: 'Save',
        isLoading: isSubmitting.value,
        onSubmit: () async {
          if (isSubmitting.value) return;

          bool isValid =
              fields.every((field) => field.controller.text.trim().isNotEmpty);

          if (isValid) {
            final changedPassword = newPasswordController.text.trim();
            // final newPassword = User();
            try {
              isSubmitting.value = true;
              // String? responseMessage;
              await ChangePasswordService()
                  .updatePassword(context, changedPassword, isSubmitting);
              // if (mounted) {
              //   Navigator.pop(context);
              //   showResultDialog(
              //       context: context,
              //       success: true,
              //       actionType: 'edit',
              //       customMessage: responseMessage);
              // }
            } catch (e) {
              if (mounted) {
                showResultDialog(
                    context: context,
                    success: false,
                    actionType: 'edit',
                    customMessage: e.toString());
              }
            } finally {
              isSubmitting.value = false;
            }
          } else {
            showResultDialog(
                context: context, success: false, actionType: 'edit');
          }
        });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: const Color(0xFFEBEBEB),
        child: Column(
          children: [
            Padding(
                padding: const EdgeInsets.all(8),
                child:
                    // Expanded(
                    // child:
                    CustomListWidget<Map<String, String>>(
                  initialItems: menuList,
                  onItemTap: (item) {
                    if (item != null) {
                      if (item['title'] == 'Change Password') {
                        _showChangePasswordForm();
                      } else if (item['route'] != null) {
                        Navigator.pushNamed(context, item['route']!);
                      }
                    }
                  },
                  itemBuilder: (item) {
                    return ListTile(
                      title: Text(item['title']!),
                      // trailing: const Icon(Icons.chevron_right),
                    );
                  },
                )
                // ),
                )
          ],
        ),
      ),
    );
  }
}
