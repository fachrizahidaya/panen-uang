import 'dart:convert';

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'user.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE user (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id TEXT,
            referensi_id TEXT,
            access_token TEXT NOT NULL,
            kategori TEXT,
            name TEXT,
            email TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE roles (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            role_data TEXT NOT NULL
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE roles (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              role_data TEXT NOT NULL
            )
          ''');
        }
      },
    );
  }

  Future<void> insertUserData(Map<String, dynamic> userData) async {
    final db = await instance.database;
    await db.insert(
      'user',
      {
        'user_id': userData['user_id'].toString(),
        'referensi_id': userData['referensi_id'].toString(),
        'access_token': userData['access_token'],
        'kategori': userData['kategori'] ?? '',
        'name': userData['name'] ?? '',
        'email': userData['email'] ?? '',
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, dynamic>?> getUserData() async {
    final db = await instance.database;
    final result = await db.query('user', limit: 1);
    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  Future<void> clearUserData() async {
    final db = await instance.database;
    await db.delete('user');
  }

  Future<String?> getAccessToken() async {
    final db = await instance.database;
    final result = await db.query('user', columns: ['access_token'], limit: 1);

    if (result.isNotEmpty) {
      return result.first['access_token'] as String?;
    }
    return null;
  }

  // Store roles (overwrites existing)
  Future<void> insertRoles(List<dynamic> roles) async {
    final db = await instance.database;
    String rolesJson = jsonEncode(roles);

    await db.transaction((txn) async {
      await txn.delete('roles'); // Ensure only one entry
      await txn.insert('roles', {'role_data': rolesJson});
    });
  }

  // Retrieve roles from database
  Future<List<dynamic>> getRoles() async {
    final db = await instance.database;
    final result = await db.query('roles', columns: ['role_data'], limit: 1);
    return result.isNotEmpty
        ? jsonDecode(result.first['role_data'] as String)
        : [];
  }

  // Clear roles table
  Future<void> clearRoles() async {
    final db = await instance.database;
    await db.delete('roles');
  }
}
