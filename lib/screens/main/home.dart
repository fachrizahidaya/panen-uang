import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:panen_uang_app/components/layout/content/custom_drawer.dart';
import 'package:panen_uang_app/components/layout/top/custom_logged_in.dart';
import 'package:panen_uang_app/components/layout/bottom/custom_navbar.dart';
import 'package:panen_uang_app/helpers/show_delete_confirmation.dart';
import 'package:panen_uang_app/helpers/show_result_dialog.dart';
import 'package:panen_uang_app/providers/user_provider.dart';
import 'package:panen_uang_app/screens/main/dashboard/dashboard.dart';
import 'package:panen_uang_app/screens/main/notification.dart';
import 'package:panen_uang_app/screens/main/profile/profile.dart';
import 'package:panen_uang_app/screens/main/time.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class MenuItem {
  final String title;
  final List<SubMenuItem> subItems;

  MenuItem({required this.title, required this.subItems});
}

class SubMenuItem {
  final String title;
  final String routeName;

  SubMenuItem({required this.title, required this.routeName});
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const TimeScreen(),
    const NotificationScreen(),
    const ProfileScreen(),
  ];

  Future<void> _submitLogout(BuildContext context) async {
    String url = '${dotenv.env['API_URL']}/logout';

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString('access_token');
    final isLoading = ValueNotifier<bool>(false);

    if (token != null) {
      try {
        isLoading.value = true;

        final response = await http.post(Uri.parse(url),
            headers: {
              'Authorization': 'Bearer $token',
            },
            body: null);

        await prefs.remove('access_token');

        if (response.statusCode == 200) {
          if (context.mounted) {
            Provider.of<UserProvider>(context, listen: false).logoutUser();
            Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
          }
        } else {
          if (context.mounted) {
            showResultDialog(
              context: context,
              success: false,
              actionType: '',
            );
          }

          throw Exception('Logout failed');
        }
      } catch (e) {
        if (context.mounted) {
          showResultDialog(
            context: context,
            success: false,
            actionType: '',
          );
        }
        throw Exception(e);
      } finally {
        isLoading.value = false;
      }
    } else {
      showResultDialog(
        // ignore: use_build_context_synchronously
        context: context,
        success: false,
        actionType: '',
      );
      throw Exception('No token found, unable to logout');
    }
  }

  Future<void> _logout(BuildContext context) async {
    final isLoading = ValueNotifier<bool>(false);

    if (context.mounted) {
      showDeleteConfirmationDialog(
        context: context,
        isLoading: isLoading.value,
        onConfirm: () {
          _submitLogout(context);
        },
        title: 'Logout',
        message: 'Anda yakin ingin keluar aplikasi?',
      );
    }
  }

  void _onItemTapped(int index) {
    if (_selectedIndex != index) {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final username = Provider.of<UserProvider>(context).user?.username ?? '';
    final role = Provider.of<UserProvider>(context).user?.role ?? '';

    return FutureBuilder<String?>(
        future: SharedPreferences.getInstance()
            .then((prefs) => prefs.getString('access_token')),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text('Error fetching token'));
          }

          final token = snapshot.data!;
          return Scaffold(
            appBar: AppBar(
              title: CustomTitleUserLoggedIn(username: username, role: role),
            ),
            drawer:
                CustomDrawer(onLogout: () => _logout(context), token: token),
            body: _screens[_selectedIndex],
            bottomNavigationBar: CustomNavbar(
                currentIndex: _selectedIndex, onTap: _onItemTapped),
          );
        });
  }
}
