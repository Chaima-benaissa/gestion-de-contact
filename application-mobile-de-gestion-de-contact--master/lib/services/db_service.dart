import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

class DBService {
  DBService._privateConstructor();
  static final DBService instance = DBService._privateConstructor();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    await init();
    return _db!;
  }

  Future<void> init() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, 'contacts_app.db');
    _db = await openDatabase(path, version: 1, onCreate: _onCreate);
    await _seedAdmin();
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        firstName TEXT,
        lastName TEXT,
        email TEXT UNIQUE,
        passwordHash TEXT,
        dob TEXT,
        role TEXT,
        createdAt TEXT
      );
    ''');
    await db.execute('''
      CREATE TABLE contacts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        ownerId INTEGER,
        name TEXT,
        phone TEXT,
        email TEXT,
        address TEXT,
        notes TEXT,
        createdAt TEXT,
        updatedAt TEXT,
        FOREIGN KEY (ownerId) REFERENCES users(id)
      );
    ''');
  }

  Future<void> _seedAdmin() async {
    final db = await database;
    final res = await db.query('users', where: 'email = ?', whereArgs: ['admin@example.com']);
    if (res.isEmpty) {
      final pw = _hashPassword('admin123');
      await db.insert('users', {
        'firstName': 'Admin',
        'lastName': 'User',
        'email': 'admin@example.com',
        'passwordHash': pw,
        'dob': DateTime(1990,1,1).toIso8601String(),
        'role': 'admin',
        'createdAt': DateTime.now().toIso8601String(),
      });
    }
  }

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    final db = await database;
    final res = await db.query('users', where: 'email = ?', whereArgs: [email]);
    if (res.isEmpty) return null;
    return res.first;
  }

  Future<int> createUser(Map<String, dynamic> user) async {
    final db = await database;
    return await db.insert('users', user);
  }

  Future<Map<String, dynamic>?> getUserById(int id) async {
    final db = await database;
    final res = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (res.isEmpty) return null;
    return res.first;
  }

  Future<int> insertContact(Map<String, dynamic> contact) async {
    final db = await database;
    return await db.insert('contacts', contact);
  }

  Future<int> updateContact(int id, Map<String, dynamic> values) async {
    final db = await database;
    return await db.update('contacts', values, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteContact(int id) async {
    final db = await database;
    return await db.delete('contacts', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> getContacts({int? ownerId}) async {
    final db = await database;
    if (ownerId == null) {
      return await db.query('contacts', orderBy: 'createdAt DESC');
    } else {
      return await db.query('contacts', where: 'ownerId = ?', whereArgs: [ownerId], orderBy: 'createdAt DESC');
    }
  }

  String hashPassword(String password) => _hashPassword(password);
}
