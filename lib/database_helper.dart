import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'models/habit.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  static bool isTestMode = false;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('habits.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    if (isTestMode) {
      return await openDatabase(inMemoryDatabasePath, version: 1, onCreate: _createDB);
    }
    if (kIsWeb) {
      // Use ffi on web
      var factory = databaseFactoryFfiWeb;
      return await factory.openDatabase(filePath,
          options: OpenDatabaseOptions(
            version: 1,
            onCreate: _createDB,
          ));
    }
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const boolType = 'INTEGER NOT NULL';

    await db.execute('''
CREATE TABLE habits (
  id $idType,
  title $textType,
  is_completed $boolType
)
''');
  }

  Future<Habit> create(Habit habit) async {
    final db = await instance.database;
    final id = await db.insert('habits', habit.toMap());
    return habit.copyWith(id: id);
  }

  Future<Habit> readHabit(int id) async {
    final db = await instance.database;

    final maps = await db.query(
      'habits',
      columns: ['id', 'title', 'is_completed'],
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Habit.fromMap(maps.first);
    } else {
      throw Exception('ID $id not found');
    }
  }

  Future<List<Habit>> readAllHabits() async {
    final db = await instance.database;
    final result = await db.query('habits', orderBy: 'id ASC');
    return result.map((json) => Habit.fromMap(json)).toList();
  }

  Future<int> update(Habit habit) async {
    final db = await instance.database;

    return db.update(
      'habits',
      habit.toMap(),
      where: 'id = ?',
      whereArgs: [habit.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await instance.database;

    return await db.delete(
      'habits',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
