import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../nucleo/tema/tema_app.dart';
import '../../nucleo/utilitarios/formatadores.dart';
import '../provedores/financas_provedor.dart';

/// Três cartões com receitas, despesas e saldo do mês.
class CartoesResumo extends StatelessWidget {
  const CartoesResumo({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<FinancasProvedor>();
    return Row(
      children: [
        Expanded(
          child: _Cartao('Receitas', p.totalReceitas, CoresApp.verde),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _Cartao('Despesas', p.totalDespesas, CoresApp.vermelho),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _Cartao(
            'Saldo',
            p.saldo,
            p.saldo < 0 ? CoresApp.vermelho : CoresApp.verde,
          ),
        ),
      ],
    );
  }
}

class _Cartao extends StatelessWidget {
  final String titulo;
  final double valor;
  final Color cor;

  const _Cartao(this.titulo, this.valor, this.cor);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        child: Column(
          children: [
            Text(
              titulo,
              style: const TextStyle(
                fontSize: 12.5,
                color: CoresApp.textoSecundario,
              ),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                Formatadores.moeda(valor),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: cor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
