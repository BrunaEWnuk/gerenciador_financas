import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/transacao.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('financas.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE transacoes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        descricao TEXT,
        valor REAL,
        tipo TEXT,
        data TEXT,
        latitude REAL,
        longitude REAL,
        estabelecimento TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE registros_localizacao (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        latitude REAL,
        longitude REAL,
        data TEXT
      )
    ''');
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE transacoes ADD COLUMN latitude REAL');
      await db.execute('ALTER TABLE transacoes ADD COLUMN longitude REAL');
      await db.execute('ALTER TABLE transacoes ADD COLUMN estabelecimento TEXT');
    }
  }

  Future<int> insert(Transacao transacao) async {
    final db = await instance.database;
    return await db.insert('transacoes', transacao.toMap());
  }

  Future<List<Transacao>> getAll() async {
    final db = await instance.database;
    final result = await db.query('transacoes', orderBy: 'id DESC');
    return result.map((json) => Transacao.fromMap(json)).toList();
  }

  Future<int> update(Transacao transacao) async {
    final db = await instance.database;
    return await db.update(
      'transacoes',
      transacao.toMap(),
      where: 'id = ?',
      whereArgs: [transacao.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await instance.database;
    return await db.delete(
      'transacoes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> insertLocalizacao(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert('registros_localizacao', row);
  }

  Future<List<Map<String, dynamic>>> getAllLocalizacoes() async {
    final db = await instance.database;
    return await db.query('registros_localizacao', orderBy: 'id DESC');
  }

  Future<int> deleteLocalizacao(int id) async {
    final db = await instance.database;
    return await db.delete(
      'registros_localizacao',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> clearLocalizacoes() async {
    final db = await instance.database;
    return await db.delete('registros_localizacao');
  }
}
