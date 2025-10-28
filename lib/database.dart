import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';
import 'dart:io';

class DatabaseHelper {
  static late Database db;

  static Future<void> init() async {
    sqfliteFfiInit();
    var databaseFactory = databaseFactoryFfi;

    String dbPath = join(Directory.current.path, 'app.db');
    db = await databaseFactory.openDatabase(dbPath);

    await _createTables();
  }

  static Future<void> _createTables() async {
    
    await db.execute('''
      CREATE TABLE IF NOT EXISTS cadastro (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL,
        numero INTEGER NOT NULL UNIQUE CHECK(numero > 0)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS log (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        operacao TEXT NOT NULL,
        datahora TEXT NOT NULL
      )
    ''');
  }

  static Future<void> inserirCadastro(String nome, int numero) async {
    await db.insert('cadastro', {
      'nome': nome,
      'numero': numero,
    });
    await _inserirLog('Insert');
  }

  static Future<void> atualizarCadastro(int id, String nome, int numero) async {
    await db.update('cadastro', {'nome': nome, 'numero': numero}, where: 'id = ?', whereArgs: [id]);
    await _inserirLog('Update');
  }

  static Future<void> deletarCadastro(int id) async {
    await db.delete('cadastro', where: 'id = ?', whereArgs: [id]);
    await _inserirLog('Delete');
  }

  static Future<List<Map<String, dynamic>>> listarCadastros() async {
    return await db.query('cadastro', orderBy: 'id DESC');
  }

  static Future<void> _inserirLog(String operacao) async {
    await db.insert('log', {
      'operacao': operacao,
      'datahora': DateTime.now().toIso8601String(),
    });
  }

  static Future<List<Map<String, dynamic>>> listarLogs() async {
    return await db.query('log', orderBy: 'id DESC');
  }
}
