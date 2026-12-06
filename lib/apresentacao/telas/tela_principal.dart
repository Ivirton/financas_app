import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../nucleo/tema/tema_app.dart';
import '../provedores/financas_provedor.dart';
import '../widgets/barra_filtros.dart';
import '../widgets/barra_inferior_resumo.dart';
import '../widgets/cartoes_resumo.dart';
import '../widgets/dialogo_transacao.dart';
import '../widgets/item_transacao.dart';
import '../widgets/seletor_mes.dart';
import 'tela_categorias.dart';
import 'tela_docs.dart';
import 'tela_graficos.dart';

/// Tela inicial: resumo do mês, filtros e lista de transações.
class TelaPrincipal extends StatelessWidget {
  const TelaPrincipal({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<FinancasProvedor>();
    final transacoes = p.transacoesFiltradas;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 840),
                  child: CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                        sliver: SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Minhas Finanças',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Controle suas receitas e despesas',
                                style: TextStyle(
                                  color: CoresApp.textoSecundario,
                                  fontSize: 13.5,
                                ),
                              ),
                              const SizedBox(height: 14),
                              _AcoesCabecalho(),
                              const SizedBox(height: 8),
                              const SeletorMes(),
                              const SizedBox(height: 8),
                              const CartoesResumo(),
                              const SizedBox(height: 16),
                              const BarraFiltros(),
                            ],
                          ),
                        ),
                      ),
                      if (p.carregando)
                        const SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (transacoes.isEmpty)
                        const SliverFillRemaining(
                          hasScrollBody: false,
                          child: _ListaVazia(),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                          sliver: SliverList.separated(
                            itemCount: transacoes.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (_, i) => ItemTransacao(
                              key: ValueKey(transacoes[i].id),
                              transacao: transacoes[i],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const BarraInferiorResumo(),
          ],
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: FloatingActionButton(
          tooltip: 'Nova transação',
          onPressed: () => DialogoTransacao.mostrar(context),
          child: const Icon(Icons.add, size: 30),
        ),
      ),
    );
  }
}

/// Botões Docs, Gráficos, Exportar, Categorias e Resetar.
class _AcoesCabecalho extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provedor = context.read<FinancasProvedor>();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _BotaoAcao(
          icone: Icons.menu_book_outlined,
          rotulo: 'Docs',
          aoTocar: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const TelaDocs())),
        ),
        _BotaoAcao(
          icone: Icons.bar_chart,
          rotulo: 'Gráficos',
          aoTocar: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const TelaGraficos())),
        ),
        _BotaoAcao(
          icone: Icons.file_download_outlined,
          rotulo: 'Exportar',
          aoTocar: () async {
            final mensagens = ScaffoldMessenger.of(context);
            try {
              await provedor.exportarCsv();
            } catch (_) {
              mensagens.showSnackBar(const SnackBar(
                  content: Text('Não foi possível exportar os dados.')));
            }
          },
        ),
        _BotaoAcao(
          icone: Icons.label_outline,
          rotulo: 'Categorias',
          aoTocar: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const TelaCategorias())),
        ),
        _BotaoAcao(
          icone: Icons.delete_outline,
          rotulo: 'Resetar',
          cor: CoresApp.vermelho,
          aoTocar: () => _confirmarReset(context),
        ),
      ],
    );
  }

  Future<void> _confirmarReset(BuildContext context) async {
    final provedor = context.read<FinancasProvedor>();
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Resetar dados'),
        content: const Text(
          'Todas as receitas e despesas serão apagadas definitivamente. '
          'As categorias serão mantidas. Deseja continuar?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: CoresApp.vermelho),
            child: const Text('Apagar tudo'),
          ),
        ],
      ),
    );
    if (confirmou == true) await provedor.resetar();
  }
}

class _BotaoAcao extends StatelessWidget {
  final IconData icone;
  final String rotulo;
  final VoidCallback aoTocar;
  final Color? cor;

  const _BotaoAcao({
    required this.icone,
    required this.rotulo,
    required this.aoTocar,
    this.cor,
  });

  @override
  Widget build(BuildContext context) {
    final corFinal = cor ?? Colors.white70;
    return OutlinedButton.icon(
      onPressed: aoTocar,
      icon: Icon(icone, size: 17),
      label: Text(rotulo),
      style: OutlinedButton.styleFrom(
        foregroundColor: corFinal,
        side: BorderSide(
          color: cor == null ? CoresApp.borda : cor!.withValues(alpha: 0.5),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        visualDensity: VisualDensity.compact,
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
      ),
    );
  }
}

class _ListaVazia extends StatelessWidget {
  const _ListaVazia();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.receipt_long_outlined,
              size: 48, color: CoresApp.textoSecundario),
          SizedBox(height: 12),
          Text(
            'Nenhuma transação neste mês',
            style: TextStyle(color: CoresApp.textoSecundario),
          ),
          SizedBox(height: 4),
          Text(
            'Toque no botão + para adicionar.',
            style: TextStyle(color: CoresApp.textoSecundario, fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}
