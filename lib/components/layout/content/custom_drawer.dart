import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:panen_uang_app/components/button/custom_button.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';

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

class CustomDrawer extends StatefulWidget {
  final Function() onLogout;
  final String token;

  const CustomDrawer({super.key, required this.onLogout, required this.token});

  @override
  State<CustomDrawer> createState() => _CustomDrawerState();
}

class _CustomDrawerState extends State<CustomDrawer> {
  late Future<List<MenuItem>> menuItems;

  @override
  void initState() {
    super.initState();
    menuItems = fetchMenuItems();
  }

  Future<List<MenuItem>> fetchMenuItems() async {
    RoleCheck roleCheck = RoleCheck();
    await roleCheck.loadRoles();
    // final url = Uri.parse("${dotenv.env['API_URL']}/user-role");

    try {
      // final response = await http.get(url, headers: {
      //   'Authorization': 'Bearer $token',
      //   'Content-Type': 'application/json'
      // });

      // if (response.statusCode == 200) {
      // final data = json.decode(response.body);
      List<dynamic> roleData = roleCheck.roles;

      final filteredData = roleData
          .where((menu) =>
              menu['name'] != 'Manajemen Pengguna' &&
              menu['name'] != 'Dashboard')
          .toList();

      return filteredData
          .map<MenuItem>((menu) {
            return MenuItem(
              title: menu['name'],
              subItems: (menu['sub'] as List<dynamic>)
                  .where((sub) => sub['name'] != 'Penomoran')
                  .map<SubMenuItem>((subMenu) {
                return SubMenuItem(
                    title: subMenu['name'], routeName: subMenu['url']);
              }).toList(),
            );
          })
          .whereType<MenuItem>()
          .toList();
      // }
      // else {
      //   throw Exception('Failed to load menu items');
      // }
    } catch (e) {
      throw Exception(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
        child: Column(
      children: [
        DrawerHeader(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/login_logo.png',
                height: 100,
                width: 100,
                fit: BoxFit.contain,
              )
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<MenuItem>>(
              future: menuItems,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No menu items available.'));
                }

                final menuItems = snapshot.data!
                    .where((item) =>
                        item.title != 'Manajemen Pengguna' &&
                        item.title != 'Dashboard')
                    .toList();
                return ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    ...menuItems.map((item) {
                      IconData leadingIcon;
                      if (item.title == 'Master Data') {
                        leadingIcon = Icons.settings;
                      } else if (item.title == 'Persediaan') {
                        leadingIcon = Icons.inventory;
                      } else if (item.title == 'Pembelian') {
                        leadingIcon = Icons.discount;
                      } else if (item.title == 'Distribusi KoPasgat') {
                        leadingIcon = Icons.sync_outlined;
                      } else if (item.title == 'Distribusi Pasgat') {
                        leadingIcon = Icons.sync_alt;
                      } else if (item.title == 'Penjualan') {
                        leadingIcon = Icons.shopping_cart;
                      } else {
                        leadingIcon = Icons.folder;
                      }
                      return ExpansionTile(
                        leading: Icon(leadingIcon, color: Colors.grey[700]),
                        collapsedShape:
                            const RoundedRectangleBorder(side: BorderSide.none),
                        shape:
                            const RoundedRectangleBorder(side: BorderSide.none),
                        title: Text(item.title,
                            style: TextStyle(
                                color: Colors.grey[700], fontSize: 16)),
                        children: item.subItems.map((subItem) {
                          return ListTile(
                            contentPadding: const EdgeInsets.only(left: 40),
                            title: Text(subItem.title),
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.pushNamed(context, subItem.routeName);
                            },
                          );
                        }).toList(),
                      );
                    }),
                  ],
                );
              }),
        ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.all(16),
          child: CustomButton(label: 'LOG OUT', onPressed: widget.onLogout),
        )
      ],
    ));
  }
}
