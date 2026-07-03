import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DBHelper {
  static Database? _db;
  static const int dbVersion = 3; // ⬅️ bump this when you update your DB

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  static Future<Database> _initDB() async {
    String dbPath = await getDatabasesPath();
    String path = join(dbPath, "hymn.sqlite");

    // Always check version
    if (!await File(path).exists()) {
      // First install → copy DB
      await _copyDatabase(path);
      // Save version in user DB
      return await openDatabase(
        path,
        version: dbVersion,
        onCreate: (db, version) async {
          await db.execute("PRAGMA user_version = $dbVersion;");
        },
      );
    } else {
      // Open existing DB
      Database db = await openDatabase(path);

      // Check version
      int currentVersion =
          Sqflite.firstIntValue(await db.rawQuery("PRAGMA user_version;")) ?? 0;

      if (currentVersion < dbVersion) {
        // Replace DB with new version
        await db.close();
        await _copyDatabase(path);
        db = await openDatabase(
          path,
          version: dbVersion,
          onCreate: (db, version) async {
            await db.execute("PRAGMA user_version = $dbVersion;");
          },
        );
      }

      return db;
    }
  }

  static Future<void> _copyDatabase(String path) async {
    ByteData data = await rootBundle.load("assets/db/hymn.sqlite");
    List<int> bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );
    await File(path).writeAsBytes(bytes, flush: true);
  }

  // ===================================
  // 🔥 NEW: TOGGLE FAVORITE METHOD
  // ===================================
  static Future<void> toggleFavorite(
    String table,
    int hymnNumber,
    bool isFav,
  ) async {
    final db = await database;
    await db.update(
      table,
      {'is_favorite': isFav ? 1 : 0},
      where:
          'CAST(number AS INTEGER) = ?', // Safe verification casting for numeric strings
      whereArgs: [hymnNumber],
    );
  }

  /// Get all hymns in one table (English or Tagalog)
  static Future<List<Map<String, dynamic>>> getHymns(String table) async {
    final db = await database;
    final results = await db.query(
      table,
      orderBy: "CAST(number AS INTEGER)", // ensures proper numeric sorting
    );
    return results.map((row) => {...row, 'lang': table}).toList();
  }

  /// Search hymns in one table
  static Future<List<Map<String, dynamic>>> searchHymns(
    String table,
    String keyword,
  ) async {
    final db = await database;
    final results = await db.query(
      table,
      where: 'title LIKE ? OR topical_index LIKE ? OR number LIKE ?',
      whereArgs: ['%$keyword%', '%$keyword%', '%$keyword%'],
      orderBy: "CAST(number AS INTEGER)",
    );
    return results.map((row) => {...row, 'lang': table}).toList();
  }

  /// Get hymn by ID from a specific table
  static Future<Map<String, dynamic>?> getHymnById(String table, int id) async {
    final db = await database;
    final result = await db.query(
      table,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (result.isNotEmpty) {
      return {...result.first, 'lang': table};
    }
    return null;
  }

  /// Get the counterpart hymn (English ↔ Tagalog) by number ±1
  static Future<Map<String, dynamic>?> getCounterpartHymnByNumber(
    int number,
    String currentLang,
  ) async {
    final db = await database;
    final table = currentLang == 'english' ? 'tagalog' : 'english';

    final adjustedNumber = currentLang == 'english'
        ? (number + 1).toString()
        : (number - 1).toString();

    final result = await db.query(
      table,
      where: 'number = ?',
      whereArgs: [adjustedNumber],
      limit: 1,
    );

    if (result.isNotEmpty) {
      return {...result.first, 'lang': table};
    }
    return null;
  }

  /// Fetches all hymns marked as favorite from both English and Tagalog tables
  static Future<List<Map<String, dynamic>>> getFavorites() async {
    final db = await database;

    final engFavs = await db.query('english', where: 'is_favorite = 1');
    final tagFavs = await db.query('tagalog', where: 'is_favorite = 1');

    final List<Map<String, dynamic>> combined = [
      ...engFavs.map((h) => {...h, 'lang': 'english'}),
      ...tagFavs.map((h) => {...h, 'lang': 'tagalog'}),
    ];

    // Sort them dynamically by their database order or language
    return combined;
  }
}
