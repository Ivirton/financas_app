import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../dados/modelos/transacao.dart';
import '../../nucleo/tema/tema_app.dart';
import '../../nucleo/utilitarios/formatadores.dart';
import '../provedores/financas_provedor.dart';
import 'segmentado_pilula.dart';

/// Diálogo para criar Nova Transação ou editar uma transação.
class DialogoTransacao extends StatefulWidget {
  /// Quando informado, o diálogo funciona em modo de edição.
  final Transacao? edicao;

  const DialogoTransacao({super.key, this.edicao});

  static Future<void> mostrar(BuildContext context, {Transacao? edicao}) {
    return showDialog(
      context: context,
      builder: (_) => DialogoTransacao(edicao: edicao),
    );
  }

  @override
  State<DialogoTransacao> createState() => _DialogoTransacaoState();
}

class _DialogoTransacaoState extends State<DialogoTransacao> {
  final _nomeCtrl = TextEditingController();
  final _valorCtrl = TextEditingController();
  final _quantidadeCtrl = TextEditingController();

  late TipoTransacao _tipo;
  late Recorrencia _recorrencia;
  late DateTime _data;
  String? _categoria;
  bool _salvando = false;

  bool get _editando => widget.edicao != null;

  @override
  void initState() {
    super.initState();
    final e = widget.edicao;
    _tipo = e?.tipo ?? TipoTransacao.despesa;
    _recorrencia = e?.recorrencia ?? Recorrencia.unica;
    _data = e?.data ?? DateTime.now();
    _categoria = e?.categoria;
    if (e != null) {
      _nomeCtrl.text = e.nome;
      _valorCtrl.text = e.valor.toStringAsFixed(2).replaceAll('.', ',');
    }
  }

  @override
  void dispose() {
    _nomeCtrl.dispose();
    _valorCtrl.dispose();
    _quantidadeCtrl.dispose();
    super.dispose();
  }

  double? get _valor => Formatadores.paraNumero(_valorCtrl.text);
  int get _quantidade => int.tryParse(_quantidadeCtrl.text.trim()) ?? 0;

  bool get _formularioValido {
    if (_nomeCtrl.text.trim().isEmpty) return false;
    if ((_valor ?? 0) <= 0) return false;
    if (_tipo == TipoTransacao.despesa && _categoria == null) return false;
    if (!_editando &&
        _recorrencia != Recorrencia.unica &&
        (_quantidade < 2 || _quantidade > 120)) {
      return false;
    }
    return true;
  }

  void _selecionarRecorrencia(Recorrencia r) {
    setState(() {
      _recorrencia = r;
      _quantidadeCtrl.text = switch (r) {
        Recorrencia.unica => '',
        Recorrencia.fixa => '12',
        Recorrencia.parcelada => '2',
      };
    });
  }

  Future<void> _escolherData() async {
    final escolhida = await showDatePicker(
      context: context,
      initialDate: _data,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      locale: const Locale('pt', 'BR'),
    );
    if (escolhida != null) setState(() => _data = escolhida);
  }

  Future<void> _salvar() async {
    if (!_formularioValido || _salvando) return;
    setState(() => _salvando = true);

    final provedor = context.read<FinancasProvedor>();
    final categoria = _tipo == TipoTransacao.despesa ? _categoria : null;

    if (_editando) {
      await provedor.editarTransacao(
        widget.edicao!,
        nome: _nomeCtrl.text.trim(),
        valor: _valor!,
        data: _data,
        categoria: categoria,
      );
    } else {
      await provedor.adicionarTransacao(
        nome: _nomeCtrl.text.trim(),
        valor: _valor!,
        data: _data,
        tipo: _tipo,
        recorrencia: _recorrencia,
        categoria: categoria,
        quantidade: _recorrencia == Recorrencia.unica ? 1 : _quantidade,
      );
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final categorias = context.watch<FinancasProvedor>().categorias;
    final despesa = _tipo == TipoTransacao.despesa;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Título e botão de fechar
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _editando ? 'Editar Transação' : 'Nova Transação',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Despesa / Receita
              if (!_editando) ...[
                SegmentadoPilula<TipoTransacao>(
                  expandido: true,
                  valores: TipoTransacao.values,
                  selecionado: _tipo,
                  aoSelecionar: (v) => setState(() => _tipo = v),
                  rotulo: (v) =>
                      v == TipoTransacao.despesa ? 'Despesa' : 'Receita',
                  corSelecionado: (v) => v == TipoTransacao.despesa
                      ? CoresApp.vermelho
                      : CoresApp.verde,
                ),
                const SizedBox(height: 20),
                _rotulo('Tipo'),
                Row(
                  children: [
                    for (final r in Recorrencia.values) ...[
                      Expanded(
                        child: _OpcaoRecorrencia(
                          rotulo: switch (r) {
                            Recorrencia.unica => 'Única',
                            Recorrencia.fixa => 'Fixa',
                            Recorrencia.parcelada => 'Parcelada',
                          },
                          ativo: _recorrencia == r,
                          aoTocar: () => _selecionarRecorrencia(r),
                        ),
                      ),
                      if (r != Recorrencia.parcelada) const SizedBox(width: 8),
                    ],
                  ],
                ),
                const SizedBox(height: 16),
              ],

              _rotulo('Nome'),
              TextField(
                controller: _nomeCtrl,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(hintText: 'Ex: Aluguel'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),

              _rotulo(_recorrencia == Recorrencia.parcelada && !_editando
                  ? 'Valor da parcela (R\$)'
                  : 'Valor (R\$)'),
              TextField(
                controller: _valorCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(hintText: '0,00'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),

              if (!_editando && _recorrencia != Recorrencia.unica) ...[
                _rotulo(_recorrencia == Recorrencia.parcelada
                    ? 'Número de parcelas'
                    : 'Repetir por quantos meses?'),
                TextField(
                  controller: _quantidadeCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(hintText: 'Ex: 12'),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),
              ],

              _rotulo('Data'),
              InkWell(
                onTap: _escolherData,
                borderRadius: BorderRadius.circular(10),
                child: InputDecorator(
                  decoration: const InputDecoration(),
                  child: Row(
                    children: [
                      Expanded(child: Text(Formatadores.data(_data))),
                      const Icon(Icons.calendar_today_outlined, size: 18),
                    ],
                  ),
                ),
              ),

              if (despesa) ...[
                const SizedBox(height: 16),
                _rotulo('Categoria'),
                DropdownButtonFormField<String>(
                  initialValue: categorias.any((c) => c.nome == _categoria)
                      ? _categoria
                      : null,
                  hint: const Text('Selecione',
                      style: TextStyle(color: CoresApp.textoSecundario)),
                  dropdownColor: CoresApp.superficieAlta,
                  borderRadius: BorderRadius.circular(10),
                  items: [
                    for (final c in categorias)
                      DropdownMenuItem(value: c.nome, child: Text(c.nome)),
                  ],
                  onChanged: (v) => setState(() => _categoria = v),
                ),
              ],

              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: FilledButton(
                  onPressed: _formularioValido && !_salvando ? _salvar : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: CoresApp.verde,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        CoresApp.verde.withValues(alpha: 0.35),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(_editando ? 'Salvar' : 'Adicionar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _rotulo(String texto) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          texto,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      );
}

class _OpcaoRecorrencia extends StatelessWidget {
  final String rotulo;
  final bool ativo;
  final VoidCallback aoTocar;

  const _OpcaoRecorrencia({
    required this.rotulo,
    required this.ativo,
    required this.aoTocar,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: aoTocar,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: ativo ? CoresApp.verde.withValues(alpha: 0.15) : null,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: ativo ? CoresApp.verde : CoresApp.borda),
        ),
        child: Text(
          rotulo,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: ativo ? CoresApp.verde : CoresApp.textoSecundario,
          ),
        ),
      ),
    );
  }
}
