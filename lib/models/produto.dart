class Produto{
  final String nome;
  final String descricao;
  final double preco;
  final String imagePath;
  final String fornecedorId;
  
  int quantidade;


  Produto({
    required this.nome,
    required this.descricao,
    required this.preco,
    required this.imagePath,
    this.quantidade = 1,
    required this.fornecedorId,

  });

  Map<String, dynamic> toMap() {
    return {
      'nome': nome,
      'descricao': descricao,
      'preco': preco,
      'imagePath': imagePath, 
      'quantidade': quantidade,
      'fornecedorId': fornecedorId,
    };
  }
  
 
  factory Produto.fromMap(Map<String, dynamic> map) {
    return Produto(
      nome: (map['nome'] as String?) ?? 'Produto sem nome',
      descricao: (map['descricao'] as String?) ?? 'descrição indisponível',
      imagePath: (map['imagePath'] as String?) ?? '',
      preco:(map['preco'] as num? ?? 0.0).toDouble(),
      quantidade: (map['quantidade'] as num? ?? 1).toInt(),
      fornecedorId: map['fornecedorId'] ?? '',
    );
  }
}