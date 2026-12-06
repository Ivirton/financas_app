/// Categoria  despesas 
class Categoria {
  final int? id;
  final String nome;

  const Categoria({this.id, required this.nome});



  Map<String, Object?> paraMapa() => {
        if (id != null) 'id': id,
        'nome': nome,
      };



  factory Categoria.deMapa(Map<String, Object?> mapa) => Categoria(
        id: mapa['id'] as int?,
        nome: mapa['nome'] as String,
      );
}
