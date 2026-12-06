import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../nucleo/tema/tema_app.dart';
import '../../nucleo/utilitarios/formatadores.dart';
import '../provedores/financas_provedor.dart';

/// Gráficos: despesas por categoria e evolução dos últimos 6 meses.
class TelaGraficos extends StatelessWidget {
  const TelaGraficos({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<FinancasProvedor>();
    final porCategoria = p.despesasPorCategoria;
    final totalDespesas = p.totalDespesas;

    return Scaffold(
      appBar: AppBar(title: Text('Gráficos • ${Formatadores.mesAno(p.mes)}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Despesas por categoria',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: porCategoria.isEmpty
                  ? const Text('Sem despesas neste mês.',
                      style: TextStyle(color: CoresApp.textoSecundario))
                  : Column(
                      children: [
                        for (final entrada in porCategoria.entries)
                          _BarraCategoria(
                            nome: entrada.key,
                            valor: entrada.value,
                            percentual: totalDespesas == 0
                                ? 0
                                : entrada.value / totalDespesas,
                          ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Últimos 6 meses',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          FutureBuilder<List<ResumoMensal>>(
            future: p.resumoUltimosMeses(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              return _GraficoMensal(resumos: snapshot.data!);
            },
          ),
        ],
      ),
    );
  }
}

class _BarraCategoria extends StatelessWidget {
  final String nome;
  final double valor;
  final double percentual;

  const _BarraCategoria({
    required this.nome,
    required this.valor,
    required this.percentual,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(nome)),
              Text(
                '${Formatadores.moeda(valor)}  (${(percentual * 100).toStringAsFixed(0)}%)',
                style: const TextStyle(
                    fontSize: 12.5, color: CoresApp.textoSecundario),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: percentual,
              minHeight: 8,
              color: CoresApp.vermelho,
              backgroundColor: CoresApp.superficieAlta,
            ),
          ),
        ],
      ),
    );
  }
}

class _GraficoMensal extends StatelessWidget {
  final List<ResumoMensal> resumos;

  const _GraficoMensal({required this.resumos});

  @override
  Widget build(BuildContext context) {
    var maximo = 0.0;
    for (final r in resumos) {
      if (r.receitas > maximo) maximo = r.receitas;
      if (r.despesas > maximo) maximo = r.despesas;
    }
    const alturaMaxima = 140.0;

    double altura(double v) =>
        maximo == 0 ? 2 : (v / maximo * alturaMaxima).clamp(2, alturaMaxima);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SizedBox(
              height: alturaMaxima + 24,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (final r in resumos)
                    Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            _Coluna(altura(r.receitas), CoresApp.verde),
                            const SizedBox(width: 4),
                            _Coluna(altura(r.despesas), CoresApp.vermelho),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          Formatadores.mesAbreviado(r.mes),
                          style: const TextStyle(
                              fontSize: 12, color: CoresApp.textoSecundario),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _Legenda('Receitas', CoresApp.verde),
                SizedBox(width: 20),
                _Legenda('Despesas', CoresApp.vermelho),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Coluna extends StatelessWidget {
  final double altura;
  final Color cor;

  const _Coluna(this.altura, this.cor);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      height: altura,
      decoration: BoxDecoration(
        color: cor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
      ),
    );
  }
}

class _Legenda extends StatelessWidget {
  final String texto;
  final Color cor;

  const _Legenda(this.texto, this.cor);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(texto, style: const TextStyle(fontSize: 12.5)),
      ],
    );
  }
}
