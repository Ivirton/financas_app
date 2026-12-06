import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../dados/modelos/transacao.dart';
import '../../nucleo/tema/tema_app.dart';
import '../../nucleo/utilitarios/formatadores.dart';
import '../provedores/financas_provedor.dart';
import 'dialogo_transacao.dart';


class ItemTransacao extends StatelessWidget {
  final Transacao transacao;

  const ItemTransacao({super.key, required this.transacao});

  Color get _corStatus => switch (transacao.status) {
        StatusTransacao.pago => CoresApp.verde,
        StatusTransacao.atrasado => CoresApp.vermelho,
        StatusTransacao.pendente => CoresApp.textoSecundario,
      };

  String get _textoStatus => switch (transacao.status) {
        StatusTransacao.pago => 'pago',
        StatusTransacao.atrasado => 'atrasado',
        StatusTransacao.pendente => 'pendente',
      };

  @override
  Widget build(BuildContext context) {
    final provedor = context.read<FinancasProvedor>();
    final pago = transacao.pago;

    final subtitulo = [
      Formatadores.data(transacao.data),
      if (transacao.categoria != null) transacao.categoria!,
    ].join('  •  ');

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
        child: Row(
          children: [
            // Marcador de pago / pendente
            InkWell(
              customBorder: const CircleBorder(),
              onTap: () => provedor.alternarPago(transacao),
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: pago ? CoresApp.verde : Colors.transparent,
                  border: Border.all(
                    color: pago ? CoresApp.verde : CoresApp.textoSecundario,
                    width: 2,
                  ),
                ),
                child: pago
                    ? const Icon(Icons.check, size: 18, color: Colors.white)
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transacao.nomeExibicao,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      decoration: pago ? TextDecoration.lineThrough : null,
                      color: pago ? CoresApp.textoSecundario : Colors.white,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: '$subtitulo  '),
                        TextSpan(
                          text: _textoStatus,
                          style: TextStyle(
                            color: _corStatus,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    style: const TextStyle(
                      fontSize: 12,
                      color: CoresApp.textoSecundario,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '${transacao.ehReceita ? '+ ' : ''}${Formatadores.moeda(transacao.valor)}',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: transacao.ehReceita ? CoresApp.verde : Colors.white,
              ),
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert,
                  size: 20, color: CoresApp.textoSecundario),
              onSelected: (acao) {
                if (acao == 'editar') {
                  DialogoTransacao.mostrar(context, edicao: transacao);
                } else if (acao == 'excluir') {
                  _confirmarExclusao(context);
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'editar', child: Text('Editar')),
                PopupMenuItem(value: 'excluir', child: Text('Excluir')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmarExclusao(BuildContext context) async {
    final provedor = context.read<FinancasProvedor>();

    // Transação única: confirmação simples.
    if (transacao.grupoId == null) {
      final confirmou = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Excluir transação'),
          content: Text('Deseja excluir "${transacao.nomeExibicao}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: TextButton.styleFrom(foregroundColor: CoresApp.vermelho),
              child: const Text('Excluir'),
            ),
          ],
        ),
      );
      if (confirmou == true) await provedor.excluir(transacao);
      return;
    }

    
    final escolha = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir transação'),
        content: Text(
          '"${transacao.nome}" se repete em outros meses. '
          'O que deseja excluir?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'uma'),
            child: const Text('Só esta'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'proximas'),
            style: TextButton.styleFrom(foregroundColor: CoresApp.vermelho),
            child: const Text('Esta e as próximas'),
          ),
        ],
      ),
    );
    if (escolha == 'uma') await provedor.excluir(transacao);
    if (escolha == 'proximas') await provedor.excluirEProximas(transacao);
  }
}
