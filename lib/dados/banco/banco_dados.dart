import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';



/// Categorias criadas  na primeira execução.
const List<String> categoriasPadrao = [
  'Cartão de Crédito',
  'Moradia',
  'Alimentação',
  'Transporte',
  'Lazer',
  'Outros',
];

/// Gerencia banco SQLite local .
class BancoDados {
  BancoDados._();


  static final BancoDados instancia = BancoDados._();


  Database? _banco;

  Future<Database> get banco async => _banco ??= await _abrir();


  Future<Database> _abrir() async {
    final caminho = join(await getDatabasesPath(), 'financas.db');
    return openDatabase(
      caminho,
      version: 1,
      onCreate: _aoCriar,
    );
  }




  Future<void> _aoCriar(Database db, int versao) async {
    await db.execute('''
      CREATE TABLE categorias (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL UNIQUE
      )
    ''');

    await db.execute('''
      CREATE TABLE transacoes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL,
        valor REAL NOT NULL,
        data TEXT NOT NULL,
        tipo TEXT NOT NULL,
        recorrencia TEXT NOT NULL,
        categoria TEXT,
        pago INTEGER NOT NULL DEFAULT 0,
        grupo_id TEXT,
        parcela_atual INTEGER,
        total_parcelas INTEGER
      )
    ''');




    await db.execute('CREATE INDEX idx_transacoes_data ON transacoes (data)');
    await db
        .execute('CREATE INDEX idx_transacoes_grupo ON transacoes (grupo_id)');

    final lote = db.batch();
    for (final nome in categoriasPadrao) {
      lote.insert('categorias', {'nome': nome});
    }
    await lote.commit(noResult: true);
  }
}
