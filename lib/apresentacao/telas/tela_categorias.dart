import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../nucleo/tema/tema_app.dart';
import '../provedores/financas_provedor.dart';

/// Tela para cadastrar e remover categorias de despesas.
class TelaCategorias extends StatelessWidget {
  const TelaCategorias({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<FinancasProvedor>();

    return Scaffold(
      appBar: AppBar(title: const Text('Categorias')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: p.categorias.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (_, i) {
          final categoria = p.categorias[i];
          return Card(
            child: ListTile(
              leading: const Icon(Icons.label_outline,
                  color: CoresApp.textoSecundario),
              title: Text(categoria.nome),
              trailing: IconButton(
                tooltip: 'Excluir categoria',
                icon: const Icon(Icons.delete_outline,
                    color: CoresApp.vermelho),
                onPressed: () => p.excluirCategoria(categoria),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _novaCategoria(context),
        icon: const Icon(Icons.add),
        label: const Text('Nova categoria'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  Future<void> _novaCategoria(BuildContext context) async {
    final provedor = context.read<FinancasProvedor>();
    final mensagens = ScaffoldMessenger.of(context);
    final controlador = TextEditingController();

    final nome = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nova categoria'),
        content: TextField(
          controller: controlador,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: 'Ex: Pets'),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controlador.text),
            child: const Text('Adicionar'),
          ),
        ],
      ),
    );

    if (nome == null || nome.trim().isEmpty) return;
    final criada = await provedor.adicionarCategoria(nome);
    if (!criada) {
      mensagens.showSnackBar(
          const SnackBar(content: Text('Essa categoria já existe.')));
    }
  }
}
