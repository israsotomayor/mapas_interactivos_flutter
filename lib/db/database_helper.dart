import 'dart:async';
import 'package:mapas_interactivos/models/maker_model.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _db;
  final String tableMarkers = 'markers';

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'app_recetas_map_markers.db');
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  FutureOr<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableMarkers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        title TEXT NOT NULL
      )
    ''');
  }

  Future<int> insertMarker(MarkerModel marker) async {
    final db = await database;
    return await db.insert(tableMarkers, marker.toMap());
  }

  Future<List<MarkerModel>> getAllMarkers() async {
    final db = await database;
    final res = await db.query(tableMarkers);
    if (res.isEmpty) return [];
    return res.map((m) => MarkerModel.fromMap(m)).toList();
  }

  Future<int> deleteMarker(int id) async {
    final db = await database;
    return await db.delete(tableMarkers, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
