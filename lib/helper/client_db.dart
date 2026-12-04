import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'table_db.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class ClientDb {
  final _databaseName = "ess.db";
  final _databaseVersion = 6;
  static Database _db;

  Future initDatabase(int phase) async {
    try {
      var databasesPath = await getDatabasesPath();
      String path = join(databasesPath, _databaseName);

      if (phase == 0) {
        if (_db != null) _db.close();
        _db = await openDatabase(path,
            version: _databaseVersion,
            onCreate: _onCreate,
            onUpgrade: _onUpgrade);
      } else if (phase == 1) {
        // ignore: prefer_conditional_assignment
        if (_db == null) _db = await openDatabase(path);
      } else {
        if (!await checkDatabase())
          // ignore: curly_braces_in_flow_control_structures
          return throw ('Please Initialize Offline Data First');
        // ignore: prefer_conditional_assignment
        if (_db == null) _db = await openDatabase(path);
      }
    } catch (e) {
      return throw (e.toString());
    }
  }

  Future destroyDatabase() async {
    try {
      var databasesPath = await getDatabasesPath();
      String path = join(databasesPath, _databaseName);
      await deleteDatabase(path);
      _db = null;
    } catch (e) {
      return throw (e.toString());
    }
  }

  Future<bool> checkDatabase() async {
    try {
      var databasesPath = await getDatabasesPath();
      String path = join(databasesPath, _databaseName);
      return await databaseExists(path);
    } catch (e) {
      return throw (e.toString());
    }
  }

  Future _onCreate(Database db, int version) async {
    try {
      final List<String> table = TableDb().getTable();
      for (String x in table) {
        db.execute(x);
      }
    } catch (e) {
      return throw (e.toString());
    }
  }

  Future<int> insert(String table, Map<String, dynamic> row) async {
    try {
      return await _db.insert(table, row,
          conflictAlgorithm: ConflictAlgorithm.replace);
    } catch (e) {
      return throw (e.toString());
    }
  }

  Future<List<Map<String, dynamic>>> getTableData(String table) async {
    try {
      return await _db.query(table);
    } catch (e) {
      return throw (e.toString());
    }
  }

  Future<List<Map<String, dynamic>>> getTableDataFilter(
      String table, int id, String key) async {
    try {
      return await _db.query(table, where: '$key = ?', whereArgs: [id]);
    } catch (e) {
      return throw (e.toString());
    }
  }

  Future<List<Map<String, dynamic>>> getTableDataFilterStr(
      String table, String str, String key) async {
    try {
      return await _db.query(table, where: '$key = ?', whereArgs: [str]);
    } catch (e) {
      return throw (e.toString());
    }
  }

  Future<List<Map<String, dynamic>>> queryRaw(String sqlText) async {
    return await _db.rawQuery(sqlText);
  }

  Future<int> update(String table, Map<String, dynamic> row, String key) async {
    try {
      int id = row[key];
      return await _db.update(table, row, where: '$key = ?', whereArgs: [id]);
    } catch (e) {
      return throw (e.toString());
    }
  }

  Future<int> updateRaw(String sqlText) async {
    try {
      return await _db.rawUpdate(sqlText);
    } catch (e) {
      return throw (e.toString());
    }
  }

  Future<int> getNextKey(String table, String key) async {
    try {
      final data = await _db.rawQuery('SELECT MAX($key)+1 as id FROM $table');
      return data.first['id'] != null
          ? int.parse(data.first['id'].toString()) + 100
          : 1;
    } catch (e) {
      return throw (e.toString());
    }
  }

  Future<int> getCount(String table, String key, int id) async {
    try {
      final data = await _db
          .rawQuery('SELECT COUNT(*) as id FROM $table WHERE $key = $id');
      return data != null ? data.first['id'] : 1;
    } catch (e) {
      return throw (e.toString());
    }
  }

  Future<int> delete(String table, String key, int id) async {
    try {
      return await _db.delete(table, where: '$key = ?', whereArgs: [id]);
    } catch (e) {
      return throw (e.toString());
    }
  }

  Future<int> deleteString(String table, String key, String str) async {
    try {
      return await _db.delete(table, where: '$key = ?', whereArgs: [str]);
    } catch (e) {
      return throw (e.toString());
    }
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    try {
      // ALTER TABLE
      if (oldVersion < 2) {
        const FlutterSecureStorage().deleteAll();
        db.execute("Alter Table Wifi Add Column wifi_location_code TEXT NULL");
      }
      if (oldVersion < 3) {
        const FlutterSecureStorage().deleteAll();
      }
      if (oldVersion < 4) {
        const FlutterSecureStorage().deleteAll();
      }
      //v1.1.5
      if (oldVersion < 5) {
        db.execute("CREATE TABLE News (ID TEXT PRIMARY KEY )");
      }
      if (oldVersion < 6) {
        db.execute(
            "Alter Table AttendanceIn Add Column time_zone_offset TEXT NULL");
        db.execute(
            "Alter Table AttendanceOut Add Column time_zone_offset TEXT NULL");
      }
    } catch (e) {
      return throw (e.toString());
    }
  }
}
