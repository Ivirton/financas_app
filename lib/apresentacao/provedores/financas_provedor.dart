import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../dados/modelos/categoria.dart';
import '../../dados/modelos/transacao.dart';
import '../../dados/repositorios/categoria_repositorio.dart';
import '../../dados/repositorios/transacao_repositorio.dart';
import '../../nucleo/utilitarios/formatadores.dart';

enum FiltroTipo { todos, receitas, despesas }

enum FiltroStatus { todos, pago, pendente, atrasado }

/// Resumo de receitas e despesas de um mês (usado nos gráficos).
class ResumoMensal {
  final DateTime mes;
  final double receitas;
  final double despesas;

  const ResumoMensal(this.mes, this.receitas, this.despesas);
}

/// Estado central do aplicativo: mês exibido, filtros, lista e operações.
class FinancasProvedor extends ChangeNotifier {
  final TransacaoRepositorio _transacoes = TransacaoRepositorio();
  final CategoriaRepositorio _categoriasRepo = CategoriaRepositorio();

  DateTime _mes = DateTime(DateTime.now().year, DateTime.now().month);
  List<Transacao> _lista = [];
  List<Categoria> _categorias = [];

  FiltroTipo filtroTipo = FiltroTipo.todos;
  FiltroStatus filtroStatus = FiltroStatus.todos;
  String? filtroCategoria;
  bool carregando = true;

  DateTime get mes => _mes;
  List<Categoria> get categorias => _categorias;

  /// Carrega os dados iniciais do banco.
  Future<void> iniciar() async {
    _categorias = await _categoriasRepo.listar();
    await _carregarMes();
  }

  Future<void> _carregarMes() async {
    carregando = true;
    notifyListeners();
    _lista = await _transacoes.listarPorMes(_mes);
    carregando = false;
    notifyListeners();
  }

  // ---------------- Totais do mês (sem filtros) ----------------

  double get totalReceitas =>
      _lista.where((t) => t.ehReceita).fold(0.0, (s, t) => s + t.valor);

  double get totalDespesas =>
      _lista.where((t) => t.ehDespesa).fold(0.0, (s, t) => s + t.valor);

  double get saldo => totalReceitas - totalDespesas;

  // ---------------- Lista filtrada ----------------

  List<Transacao> get transacoesFiltradas {
    return _lista.where((t) {
      if (filtroTipo == FiltroTipo.receitas && !t.ehReceita) return false;
      if (filtroTipo == FiltroTipo.despesas && !t.ehDespesa) return false;
      if (filtroStatus != FiltroStatus.todos) {
        final esperado = StatusTransacao.values.byName(filtroStatus.name);
        if (t.status != esperado) return false;
      }
      if (filtroCategoria != null && t.categoria != filtroCategoria) {
        return false;
      }
      return true;
    }).toList();
  }

  void definirFiltroTipo(FiltroTipo valor) {
    filtroTipo = valor;
    notifyListeners();
  }

  void definirFiltroStatus(FiltroStatus valor) {
    filtroStatus = valor;
    notifyListeners();
  }

  void definirFiltroCategoria(String? valor) {
    filtroCategoria = valor;
    notifyListeners();
  }

  // ---------------- Navegação entre meses ----------------

  Future<void> mesAnterior() async {
    _mes = DateTime(_mes.year, _mes.month - 1);
    await _carregarMes();
  }

  Future<void> proximoMes() async {
    _mes = DateTime(_mes.year, _mes.month + 1);
    await _carregarMes();
  }

  // ---------------- Operações com transações ----------------

  /// Adiciona uma transação. Para fixas gera [quantidade] meses e, para
  /// parceladas, [quantidade] parcelas, todas ligadas por um mesmo grupo.
  Future<void> adicionarTransacao({
    required String nome,
    required double valor,
    required DateTime data,
    required TipoTransacao tipo,
    required Recorrencia recorrencia,
    String? categoria,
    int quantidade = 1,
  }) async {
    final novas = <Transacao>[];
    final grupo = DateTime.now().microsecondsSinceEpoch.toString();

    if (recorrencia == Recorrencia.unica) {
      novas.add(Transacao(
        nome: nome,
        valor: valor,
        data: data,
        tipo: tipo,
        categoria: categoria,
      ));
    } else {
      for (var i = 0; i < quantidade; i++) {
        novas.add(Transacao(
          nome: nome,
          valor: valor,
          data: Formatadores.somarMeses(data, i),
          tipo: tipo,
          recorrencia: recorrencia,
          categoria: categoria,
          grupoId: grupo,
          parcelaAtual: recorrencia == Recorrencia.parcelada ? i + 1 : null,
          totalParcelas:
              recorrencia == Recorrencia.parcelada ? quantidade : null,
        ));
      }
    }

    await _transacoes.inserirVarias(novas);
    // Mostra o mês da primeira data lançada.
    _mes = DateTime(data.year, data.month);
    await _carregarMes();
  }

  Future<void> editarTransacao(
    Transacao original, {
    required String nome,
    required double valor,
    required DateTime data,
    String? categoria,
  }) async {
    await _transacoes.atualizar(original.copiarCom(
      nome: nome,
      valor: valor,
      data: data,
      categoria: categoria,
    ));
    await _carregarMes();
  }

  /// Marca ou desmarca a transação como paga.
  Future<void> alternarPago(Transacao transacao) async {
    await _transacoes.definirPago(transacao.id!, !transacao.pago);
    await _carregarMes();
  }

  Future<void> excluir(Transacao transacao) async {
    await _transacoes.excluir(transacao.id!);
    await _carregarMes();
  }

  Future<void> excluirEProximas(Transacao transacao) async {
    await _transacoes.excluirGrupoAPartirDe(transacao.grupoId!, transacao.data);
    await _carregarMes();
  }

  /// Apaga todas as transações (as categorias são mantidas).
  Future<void> resetar() async {
    await _transacoes.excluirTodas();
    await _carregarMes();
  }

  // ---------------- Categorias ----------------

  Future<bool> adicionarCategoria(String nome) async {
    final criada = await _categoriasRepo.inserir(nome.trim());
    _categorias = await _categoriasRepo.listar();
    notifyListeners();
    return criada;
  }

  Future<void> excluirCategoria(Categoria categoria) async {
    await _categoriasRepo.excluir(categoria.id!);
    _categorias = await _categoriasRepo.listar();
    if (filtroCategoria == categoria.nome) filtroCategoria = null;
    notifyListeners();
  }

  // ---------------- Gráficos ----------------

  /// Despesas do mês atual agrupadas por categoria (maior primeiro).
  Map<String, double> get despesasPorCategoria {
    final mapa = <String, double>{};
    for (final t in _lista.where((t) => t.ehDespesa)) {
      final chave = t.categoria ?? 'Sem categoria';
      mapa[chave] = (mapa[chave] ?? 0) + t.valor;
    }
    final ordenado = mapa.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(ordenado);
  }

  /// Receitas e despesas dos últimos [quantidade] meses até o mês atual.
  Future<List<ResumoMensal>> resumoUltimosMeses({int quantidade = 6}) async {
    final inicio = DateTime(_mes.year, _mes.month - (quantidade - 1), 1);
    final fim = DateTime(_mes.year, _mes.month + 1, 0);
    final todas = await _transacoes.listarIntervalo(inicio, fim);

    final resultado = <ResumoMensal>[];
    for (var i = 0; i < quantidade; i++) {
      final m = DateTime(inicio.year, inicio.month + i);
      final doMes =
          todas.where((t) => t.data.year == m.year && t.data.month == m.month);
      resultado.add(ResumoMensal(
        m,
        doMes.where((t) => t.ehReceita).fold(0.0, (s, t) => s + t.valor),
        doMes.where((t) => t.ehDespesa).fold(0.0, (s, t) => s + t.valor),
      ));
    }
    return resultado;
  }

  // ---------------- Exportação ----------------

  /// Gera um arquivo CSV com todas as transações e abre o compartilhamento.
  Future<void> exportarCsv() async {
    final todas = await _transacoes.listarTodas();
    final linhas = StringBuffer('\uFEFF'); // BOM para o Excel reconhecer UTF-8
    linhas.writeln(
        'Nome;Tipo;Recorrência;Categoria;Vencimento;Valor;Situação');

    String escapar(String? t) => '"${(t ?? '').replaceAll('"', '""')}"';

    for (final t in todas) {
      linhas.writeln([
        escapar(t.nomeExibicao),
        t.ehDespesa ? 'Despesa' : 'Receita',
        switch (t.recorrencia) {
          Recorrencia.unica => 'Única',
          Recorrencia.fixa => 'Fixa',
          Recorrencia.parcelada => 'Parcelada',
        },
        escapar(t.categoria),
        Formatadores.data(t.data),
        t.valor.toStringAsFixed(2).replaceAll('.', ','),
        switch (t.status) {
          StatusTransacao.pago => 'Pago',
          StatusTransacao.pendente => 'Pendente',
          StatusTransacao.atrasado => 'Atrasado',
        },
      ].join(';'));
    }

    final pasta = await getTemporaryDirectory();
    final arquivo = File('${pasta.path}/minhas_financas.csv');
    await arquivo.writeAsString(linhas.toString());

    await Share.shareXFiles(
      [XFile(arquivo.path, mimeType: 'text/csv')],
      subject: 'Minhas Finanças',
    );
  }
}
