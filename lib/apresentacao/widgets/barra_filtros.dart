import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../nucleo/tema/tema_app.dart';
import '../provedores/financas_provedor.dart';
import 'segmentado_pilula.dart';

/// Filtros por tipo, situação de pagamento e categoria.
class BarraFiltros extends StatelessWidget {
  const BarraFiltros({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<FinancasProvedor>();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          SegmentadoPilula<FiltroTipo>(
            valores: FiltroTipo.values,
            selecionado: p.filtroTipo,
            aoSelecionar: p.definirFiltroTipo,
            rotulo: (v) => switch (v) {
              FiltroTipo.todos => 'Todos',
              FiltroTipo.receitas => 'Receitas',
              FiltroTipo.despesas => 'Despesas',
            },
          ),
          const SizedBox(width: 8),
          SegmentadoPilula<FiltroStatus>(
            valores: FiltroStatus.values,
            selecionado: p.filtroStatus,
            aoSelecionar: p.definirFiltroStatus,
            rotulo: (v) => switch (v) {
              FiltroStatus.todos => 'Status',
              FiltroStatus.pago => 'Pago',
              FiltroStatus.pendente => 'Pendente',
              FiltroStatus.atrasado => 'Atrasado',
            },
          ),
          const SizedBox(width: 8),
          Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: CoresApp.superficieAlta,
              borderRadius: BorderRadius.circular(14),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String?>(
                value: p.categorias.any((c) => c.nome == p.filtroCategoria)
                    ? p.filtroCategoria
                    : null,
                dropdownColor: CoresApp.superficieAlta,
                borderRadius: BorderRadius.circular(10),
                style: const TextStyle(
                  fontSize: 12.5,
                  color: CoresApp.textoSecundario,
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('Categoria: Todas'),
                  ),
                  ...p.categorias.map(
                    (c) => DropdownMenuItem<String?>(
                      value: c.nome,
                      child: Text(c.nome),
                    ),
                  ),
                ],
                onChanged: p.definirFiltroCategoria,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
