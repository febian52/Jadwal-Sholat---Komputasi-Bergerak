import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart';
// Nggak perlu import path_provider & dart:io lagi

class DBHelper {
  static Database? _db;

  Future<Database?> get db async {
    if (_db != null) return _db;
    _db = await initDB();
    return _db;
  }

  Future<Database?> initDB() async {
    if (kIsWeb) {
      print("SQLite tidak mendukung penyimpanan file .db di Web Chrome.");
      return null; 
    }

    // KUNCI JAWABANNYA DI SINI:
    // getDatabasesPath() di Android bakal masuk ke folder memori HP.
    // Di Windows, otomatis balik ke folder .dart_tool lu yang lama!
    String databasesPath = await getDatabasesPath();
    String path = join(databasesPath, 'jurnal_ibadah.db');

    print("Lokasi Database Sekarang: $path");

    return await openDatabase(
      path, 
      version: 1, 
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE ibadah (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            tanggal TEXT,
            waktu TEXT,
            status TEXT
          )
        ''');
      },
    );
  }

  Future<int> insert(Map<String, dynamic> row) async {
    Database? dbClient = await db;
    if (dbClient == null) return 0;
    return await dbClient.insert('ibadah', row);
  }

  Future<List<Map<String, dynamic>>> queryAll() async {
    Database? dbClient = await db;
    if (dbClient == null) return [];
    return await dbClient.query('ibadah');
  }

  Future<int> update(Map<String, dynamic> row) async {
    Database? dbClient = await db;
    if (dbClient == null) return 0;
    int id = row['id'];
    return await dbClient.update('ibadah', row, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> delete(int id) async {
    Database? dbClient = await db;
    if (dbClient == null) return 0;
    return await dbClient.delete('ibadah', where: 'id = ?', whereArgs: [id]);
  }
}