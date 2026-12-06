import '../../nucleo/utilitarios/formatadores.dart';
import '../banco/banco_dados.dart';
import '../modelos/transacao.dart';


class TransacaoRepositorio {
  static const String _tabela = 'transacoes';

  Future<List<Transacao>> listarPorMes(DateTime mes) {
    final inicio = DateTime(mes.year, mes.month, 1);
    final fim = DateTime(mes.year, mes.month + 1, 0);
    return listarIntervalo(inicio, fim);
  }

  Future<List<Transacao>> listarIntervalo(DateTime inicio, DateTime fim) async {
    final db = await BancoDados.instancia.banco;
    final linhas = await db.query(
      _tabela,
      where: 'data BETWEEN ? AND ?',
      whereArgs: [Formatadores.dataIso(inicio), Formatadores.dataIso(fim)],
      orderBy: 'data ASC, id ASC',
    );
    return linhas.map(Transacao.deMapa).toList();
  }

  Future<List<Transacao>> listarTodas() async {
    final db = await BancoDados.instancia.banco;
    final linhas = await db.query(_tabela, orderBy: 'data ASC, id ASC');
    return linhas.map(Transacao.deMapa).toList();
  }


  /// Insere várias transações de uma vez .
  Future<void> inserirVarias(List<Transacao> transacoes) async {
    final db = await BancoDados.instancia.banco;
    final lote = db.batch();
    for (final t in transacoes) {
      lote.insert(_tabela, t.paraMapa());
    }
    await lote.commit(noResult: true);
  }

  Future<void> atualizar(Transacao transacao) async {
    final db = await BancoDados.instancia.banco;
    await db.update(
      _tabela,
      transacao.paraMapa(),
      where: 'id = ?',
      whereArgs: [transacao.id],
    );
  }


  Future<void> definirPago(int id, bool pago) async {
    final db = await BancoDados.instancia.banco;
    await db.update(
      _tabela,
      {'pago': pago ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }


  Future<void> excluir(int id) async {
    final db = await BancoDados.instancia.banco;
    await db.delete(_tabela, where: 'id = ?', whereArgs: [id]);
  }

  
  Future<void> excluirGrupoAPartirDe(String grupoId, DateTime data) async {
    final db = await BancoDados.instancia.banco;
    await db.delete(
      _tabela,
      where: 'grupo_id = ? AND data >= ?',
      whereArgs: [grupoId, Formatadores.dataIso(data)],
    );
  }




  Future<void> excluirTodas() async {
    final db = await BancoDados.instancia.banco;
    await db.delete(_tabela);
  }
}
