import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../nucleo/utilitarios/formatadores.dart';
import '../provedores/financas_provedor.dart';


class SeletorMes extends StatelessWidget {
  const SeletorMes({super.key});

  @override
  Widget build(BuildContext context) {
    final provedor = context.watch<FinancasProvedor>();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          tooltip: 'Mês anterior',
          icon: const Icon(Icons.chevron_left),
          onPressed: provedor.mesAnterior,
        ),
        const SizedBox(width: 12),
        Text(
          Formatadores.mesAno(provedor.mes),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(width: 12),
        IconButton(
          tooltip: 'Próximo mês',
          icon: const Icon(Icons.chevron_right),
          onPressed: provedor.proximoMes,
        ),
      ],
    );
  }
}
