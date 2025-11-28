import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/observation.dart';
import '../models/profile.dart';

class DBService {
  static final DBService _instance = DBService._internal();
  factory DBService() => _instance;
  DBService._internal();

  Database? _db;
  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _init();
    return _db!;
  }

  Future<Database> _init() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'cielo_obs.db');

    return openDatabase(path, version: 1, onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE observation(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT,
          datetime TEXT,
          lat REAL,
          lng REAL,
          location_text TEXT,
          duration_sec INTEGER,
          category TEXT,
          sky_condition TEXT,
          description TEXT,
          photo_path TEXT,
          audio_path TEXT,
          created_at TEXT
        );
      ''');
      await db.execute('''
        CREATE TABLE profile(
          id INTEGER PRIMARY KEY,
          name TEXT,
          surname TEXT,
          matricula TEXT,
          photo_path TEXT,
          phrase TEXT
        );
      ''');
    });
  }

  // CRUD Observation
  Future<int> insertObservation(Observation o) async {
    final dbc = await db;
    return await dbc.insert('observation', o.toMap());
  }

  Future<List<Observation>> getAllObservations() async {
    final dbc = await db;
    final res = await dbc.query('observation', orderBy: 'datetime DESC');
    return res.map((e) => Observation.fromMap(e)).toList();
  }

  Future<int> deleteObservation(int id) async {
    final dbc = await db;
    return dbc.delete('observation', where: 'id=?', whereArgs: [id]);
  }

  Future<int> deleteAllObservations() async {
    final dbc = await db;
    return dbc.delete('observation');
  }

  // Profile (single row: id = 1)
  Future<int> saveProfile(Profile p) async {
    final dbc = await db;
    return dbc.insert('profile', p.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<Profile?> getProfile() async {
    final dbc = await db;
    final res = await dbc.query('profile', where: 'id=?', whereArgs: [1]);
    if (res.isEmpty) return null;
    return Profile.fromMap(res.first);
  }
}
