import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../nucleo/tema/tema_app.dart';
import '../../nucleo/utilitarios/formatadores.dart';
import '../provedores/financas_provedor.dart';

/// Barra fixa no rodapé com o total de despesas, receitas e saldo.
class BarraInferiorResumo extends StatelessWidget {
  const BarraInferiorResumo({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<FinancasProvedor>();

    return Container(
      decoration: const BoxDecoration(
        color: CoresApp.superficie,
        border: Border(top: BorderSide(color: CoresApp.borda)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _Bloco('Total despesas', p.totalDespesas, CoresApp.vermelho),
              _Bloco('Receitas', p.totalReceitas, CoresApp.verde,
                  alinhamento: CrossAxisAlignment.center),
              _Bloco(
                'Saldo',
                p.saldo,
                p.saldo < 0 ? CoresApp.vermelho : CoresApp.verde,
                alinhamento: CrossAxisAlignment.end,
                grande: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Bloco extends StatelessWidget {
  final String titulo;
  final double valor;
  final Color cor;
  final CrossAxisAlignment alinhamento;
  final bool grande;

  const _Bloco(
    this.titulo,
    this.valor,
    this.cor, {
    this.alinhamento = CrossAxisAlignment.start,
    this.grande = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alinhamento,
      children: [
        Text(
          titulo,
          style: const TextStyle(fontSize: 11.5, color: CoresApp.textoSecundario),
        ),
        const SizedBox(height: 2),
        Text(
          Formatadores.moeda(valor),
          style: TextStyle(
            fontSize: grande ? 18 : 14,
            fontWeight: FontWeight.w700,
            color: cor,
          ),
        ),
      ],
    );
  }
}
