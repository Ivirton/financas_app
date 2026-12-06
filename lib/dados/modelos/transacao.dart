import '../../nucleo/utilitarios/formatadores.dart';

///  despesa ou uma receita .
enum TipoTransacao { despesa, receita }


enum Recorrencia { unica, fixa, parcelada }

/// Situação de pagamento.
enum StatusTransacao { pago, pendente, atrasado }


class Transacao {
  final int? id;
  final String nome;
  final double valor;
  final DateTime data; 
  final TipoTransacao tipo;
  final Recorrencia recorrencia;
  final String? categoria;
  final bool pago;

  


  final String? grupoId;
  final int? parcelaAtual;
  final int? totalParcelas;

  const Transacao({
    this.id,
    required this.nome,
    required this.valor,
    required this.data,
    required this.tipo,
    this.recorrencia = Recorrencia.unica,
    this.categoria,
    this.pago = false,
    this.grupoId,
    this.parcelaAtual,
    this.totalParcelas,
  });

  bool get ehDespesa => tipo == TipoTransacao.despesa;
  bool get ehReceita => tipo == TipoTransacao.receita;

  


  String get nomeExibicao {
    if (recorrencia == Recorrencia.parcelada &&
        parcelaAtual != null &&
        totalParcelas != null) {
      return '$nome $parcelaAtual/$totalParcelas';
    }
    return nome;
  }

  StatusTransacao get status {
    if (pago) return StatusTransacao.pago;
    final hoje = DateTime.now();
    final hojeSemHora = DateTime(hoje.year, hoje.month, hoje.day);
    final vencimento = DateTime(data.year, data.month, data.day);
    return vencimento.isBefore(hojeSemHora)
        ? StatusTransacao.atrasado
        : StatusTransacao.pendente;
  }

  Transacao copiarCom({
    String? nome,
    double? valor,
    DateTime? data,
    String? categoria,
    bool? pago,
  }) {
    return Transacao(
      id: id,
      nome: nome ?? this.nome,
      valor: valor ?? this.valor,
      data: data ?? this.data,
      tipo: tipo,
      recorrencia: recorrencia,
      categoria: categoria ?? this.categoria,
      pago: pago ?? this.pago,
      grupoId: grupoId,
      parcelaAtual: parcelaAtual,
      totalParcelas: totalParcelas,
    );
  }



  Map<String, Object?> paraMapa() => {
        if (id != null) 'id': id,
        'nome': nome,
        'valor': valor,
        'data': Formatadores.dataIso(data),
        'tipo': tipo.name,
        'recorrencia': recorrencia.name,
        'categoria': categoria,
        'pago': pago ? 1 : 0,
        'grupo_id': grupoId,
        'parcela_atual': parcelaAtual,
        'total_parcelas': totalParcelas,
      };

  factory Transacao.deMapa(Map<String, Object?> mapa) => Transacao(
        id: mapa['id'] as int?,
        nome: mapa['nome'] as String,
        valor: (mapa['valor'] as num).toDouble(),
        data: Formatadores.dataDeIso(mapa['data'] as String),
        tipo: TipoTransacao.values.byName(mapa['tipo'] as String),
        recorrencia: Recorrencia.values.byName(mapa['recorrencia'] as String),
        categoria: mapa['categoria'] as String?,
        pago: (mapa['pago'] as int) == 1,
        grupoId: mapa['grupo_id'] as String?,
        parcelaAtual: mapa['parcela_atual'] as int?,
        totalParcelas: mapa['total_parcelas'] as int?,
      );
}
