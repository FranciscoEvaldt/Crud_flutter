import 'package:postgres/postgres.dart';

class DatabaseConfig {
  static Future<PostgreSQLConnection> connect() async {
    final conn = PostgreSQLConnection(
      'localhost',
      5433,        
      'test_cervante', 
      username: 'postgres',
      password: '2450',
    );

    await conn.open();
    return conn;
  }
}

class DatabaseHelper {
  static Future<void> inserirCadastro(String nome, int numero) async {
    if (nome.trim().isEmpty || numero <= 0) {
      throw Exception('Todos os campos são obrigatórios e número deve ser > 0.');
    }

    final conn = await DatabaseConfig.connect();

    var result = await conn.query(
      'SELECT id FROM cadastro WHERE numero = @numero',
      substitutionValues: {'numero': numero},
    );
    if (result.isNotEmpty) {
      await conn.close();
      throw Exception('Número já existe!');
    }

    await conn.query(
      'INSERT INTO cadastro (nome, numero) VALUES (@nome, @numero)',
      substitutionValues: {
        'nome': nome,
        'numero': numero,
      },
    );

    await conn.close();
  }

  static Future<void> atualizarCadastro(int id, String nome, int numero) async {
    if (nome.trim().isEmpty || numero <= 0) {
      throw Exception('Todos os campos são obrigatórios e número deve ser > 0.');
    }

    final conn = await DatabaseConfig.connect();

    var result = await conn.query(
      'SELECT id FROM cadastro WHERE numero = @numero AND id != @id',
      substitutionValues: {'numero': numero, 'id': id},
    );
    if (result.isNotEmpty) {
      await conn.close();
      throw Exception('Número já existe!');
    }

    await conn.query(
      'UPDATE cadastro SET nome=@nome, numero=@numero WHERE id=@id',
      substitutionValues: {'nome': nome, 'numero': numero, 'id': id},
    );

    await conn.close();
  }

  static Future<void> deletarCadastro(int id) async {
    final conn = await DatabaseConfig.connect();

    await conn.query(
      'DELETE FROM cadastro WHERE id=@id',
      substitutionValues: {'id': id},
    );

    await conn.close();
  }

  static Future<List<Map<String, dynamic>>> listarCadastros() async {
    final conn = await DatabaseConfig.connect();

    var results = await conn.query('SELECT * FROM cadastro ORDER BY id DESC');

    await conn.close();

    return results.map((row) {
      return {
        'id': row[0],
        'nome': row[1],
        'numero': row[2],
      };
    }).toList();
  }
}
