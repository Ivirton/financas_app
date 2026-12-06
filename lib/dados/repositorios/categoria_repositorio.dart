import 'package:sqflite/sqflite.dart';

import '../banco/banco_dados.dart';
import '../modelos/categoria.dart';


class CategoriaRepositorio {
  static const String _tabela = 'categorias';

  Future<List<Categoria>> listar() async {
    final db = await BancoDados.instancia.banco;
    final linhas = await db.query(_tabela, orderBy: 'nome COLLATE NOCASE ASC');
    return linhas.map(Categoria.deMapa).toList();
  }

  
  Future<bool> inserir(String nome) async {
    final db = await BancoDados.instancia.banco;
    final id = await db.insert(
      _tabela,
      {'nome': nome},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    return id > 0;
  }

  Future<void> excluir(int id) async {
    final db = await BancoDados.instancia.banco;
    await db.delete(_tabela, where: 'id = ?', whereArgs: [id]);
  }
}
