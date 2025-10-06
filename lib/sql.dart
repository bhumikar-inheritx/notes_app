import 'dart:io';

import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  Database? myDb;

  static final table = 'myTable';
  static final columnId = 'id';
  static final columnTitle = 'title';
  static final columnDesc = 'desc';

  DatabaseHelper._privateConstructor();
  static final DatabaseHelper getInstance =
      DatabaseHelper._privateConstructor();

  Future<Database> getDB() async {
    // myDb ??= await openDb();
    // return myDb!;
    if (myDb != null) {
      return myDb!;
    } else {
      myDb = await openDb();
    }
    return myDb!;
  }

  Future<Database> openDb() async {
    Directory appDir = await getApplicationDocumentsDirectory();
    String dbPath = join(appDir.path, 'user.db');
    return await openDatabase(
      dbPath,
      version: 2,
      onCreate: (db, version) {
        db.execute(
          '''create table  $table ($columnId integer primary key AUTOINCREMENT, $columnTitle text not null,  $columnDesc text not null)''',
        );
      },
    );
  }

  Future<bool> addNotes({required String title, required String desc}) async {
    final db = await getDB();
    int rowsEffected = await db.insert(table, {
      columnTitle: title,
      columnDesc: desc,
    });
    return rowsEffected > 0;
  }

  Future<List<Map<String, dynamic>>> getAllNotes() async {
    final db = await getDB();
    List<Map<String, dynamic>> myDb = await db.query(table);
    return myDb;
  }

  Future<bool> updateNotes({
    required String title,
    required String desc,
    required int id,
  }) async {
    final db = await getDB();
    int rowsEffected = await db.update(table, {
      columnTitle: title,
      columnDesc: desc,
    }, where: "$columnId =$id");
    return rowsEffected > 0;
  }

  Future<bool> deleteNotes({required int id}) async {
    final db = await getDB();
    int rowsEffected = await db.delete(
      table,
      where: "$columnId = ?",
      whereArgs: ['$id'],
    );
    return rowsEffected > 0;
  }
}
