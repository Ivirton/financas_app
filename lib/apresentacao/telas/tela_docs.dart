import 'package:flutter/material.dart';

import '../../nucleo/tema/tema_app.dart';

/// Tela de ajuda explicando como usar o aplicativo.
class TelaDocs extends StatelessWidget {
  const TelaDocs({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Como usar')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _Secao(
            icone: Icons.add_circle_outline,
            titulo: 'Adicionar transações',
            texto:
                'Toque no botão verde (+). Escolha entre Despesa ou Receita e '
                'informe nome, valor e data de vencimento.',
          ),
          _Secao(
            icone: Icons.repeat,
            titulo: 'Única, Fixa e Parcelada',
            texto:
                'Única: lançamento em uma data só.\n'
                'Fixa: repete o mesmo valor todo mês (ex.: aluguel). '
                'Você escolhe por quantos meses.\n'
                'Parcelada: cria uma parcela por mês (ex.: 1/3, 2/3, 3/3). '
                'O valor informado é o de cada parcela.',
          ),
          _Secao(
            icone: Icons.check_circle_outline,
            titulo: 'Pago, pendente e atrasado',
            texto:
                'Toque no círculo ao lado da transação para marcá-la como paga. '
                'Se a data de vencimento passou e ela não foi paga, aparece '
                'como atrasada.',
          ),
          _Secao(
            icone: Icons.calendar_month_outlined,
            titulo: 'Navegar entre meses',
            texto:
                'Use as setas ao lado do mês para ver os lançamentos de outros '
                'períodos. Os totais mostram receitas, despesas e saldo do mês.',
          ),
          _Secao(
            icone: Icons.filter_list,
            titulo: 'Filtros',
            texto:
                'Filtre a lista por tipo (receitas ou despesas), situação de '
                'pagamento e categoria.',
          ),
          _Secao(
            icone: Icons.more_vert,
            titulo: 'Editar e excluir',
            texto:
                'No menu de três pontos você edita ou exclui o lançamento. '
                'Em fixas e parceladas, pode excluir só a atual ou também as '
                'próximas.',
          ),
          _Secao(
            icone: Icons.save_outlined,
            titulo: 'Seus dados',
            texto:
                'Tudo é salvo no banco de dados do próprio aparelho (SQLite), '
                'funciona sem internet. Use "Exportar" para gerar uma planilha '
                'CSV e "Resetar" para apagar todos os lançamentos.',
          ),
        ],
      ),
    );
  }
}

class _Secao extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String texto;

  const _Secao({
    required this.icone,
    required this.titulo,
    required this.texto,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icone, color: CoresApp.verde),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titulo,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text(texto,
                        style: const TextStyle(
                            color: CoresApp.textoSecundario, height: 1.4)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
