import 'dart:async';

import 'package:flutter/material.dart';
import 'package:panen_uang_app/components/layout/top/custom_app_bar.dart';
import 'package:panen_uang_app/components/list-widget/master-data/panglima.dart';
import 'package:panen_uang_app/helpers/auth/role_check.dart';
import 'package:panen_uang_app/models/master-data/panglima.dart';

class PanglimaScreen extends StatefulWidget {
  const PanglimaScreen({super.key});

  @override
  State<PanglimaScreen> createState() => _PanglimaScreenState();
}

class _PanglimaScreenState extends State<PanglimaScreen> {
  final PanglimaService _panglimaService = PanglimaService();
  final RoleService _roleService = RoleService();
  final RoleCheck _roleCheck = RoleCheck();
  String _searchQuery = '';

  bool _canCreate = false;
  bool _canUpdate = false;

  @override
  void initState() {
    super.initState();
    _panglimaService.fetchPanglimas(isInitialLoad: true);
    _initializeRoles();
  }

  Future<void> _initializeRoles() async {
    try {
      await _roleService.fetchRole();
      await _roleCheck.loadRoles();

      setState(() {
        _canCreate = _roleCheck.checkRole("Panglima", "create");
        _canUpdate = _roleCheck.checkRole("Panglima", "update");
      });
    } catch (e) {
      throw Exception('Error initializing roles: $e');
    }
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
    });
    _panglimaService.fetchPanglimas(
        isInitialLoad: true, searchQuery: _searchQuery);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Panglima',
        onBack: () {
          Navigator.pop(context);
        },
      ),
      body: Container(
        color: const Color(0xFFEBEBEB),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: TextField(
                decoration: InputDecoration(
                    hintText: 'Search',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none),
                    filled: true,
                    fillColor: Colors.white),
                onChanged: _onSearchChanged,
              ),
            ),
            Expanded(
                child: PanglimaListWidget(
              apiUrl: _panglimaService.baseUrl,
              searchQuery: _searchQuery,
              canUpdate: _canUpdate,
              canCreate: _canCreate,
            ))
          ],
        ),
      ),
    );
  }
}
