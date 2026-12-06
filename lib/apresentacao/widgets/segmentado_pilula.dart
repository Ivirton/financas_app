import 'package:flutter/material.dart';

import '../../nucleo/tema/tema_app.dart';


class SegmentadoPilula<T> extends StatelessWidget {
  final List<T> valores;
  final String Function(T) rotulo;
  final T selecionado;
  final ValueChanged<T> aoSelecionar;


  final Color Function(T)? corSelecionado;

 
  final bool expandido;

  const SegmentadoPilula({
    super.key,
    required this.valores,
    required this.rotulo,
    required this.selecionado,
    required this.aoSelecionar,
    this.corSelecionado,
    this.expandido = false,
  });

  @override
  Widget build(BuildContext context) {
    final itens = valores.map((valor) {
      final ativo = valor == selecionado;
      final item = GestureDetector(
        onTap: () => aoSelecionar(valor),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(
            horizontal: expandido ? 8 : 14,
            vertical: expandido ? 11 : 8,
          ),
          decoration: BoxDecoration(
            color: ativo
                ? (corSelecionado?.call(valor) ?? CoresApp.fundo)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            rotulo(valor),
            style: TextStyle(
              fontSize: expandido ? 14 : 12.5,
              fontWeight: ativo ? FontWeight.w600 : FontWeight.w500,
              color: ativo ? Colors.white : CoresApp.textoSecundario,
            ),
          ),
        ),
      );
      return expandido ? Expanded(child: item) : item;
    }).toList();

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: CoresApp.superficieAlta,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: itens),
    );
  }
}
