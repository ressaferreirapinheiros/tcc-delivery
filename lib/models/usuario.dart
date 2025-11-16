class Usuario {
  String id;
  String nome;
  String email;
  String telefone;
  String endereco;
  String role;

Usuario({
  required this.id,
    required this.nome,
    required this.email,
    required this.telefone,
    required this.endereco,
    this.role = 'Cliente',
  });

  factory Usuario.fromMap(Map<String, dynamic> data, String id) {
    return Usuario(
    id: id, 
    nome: data['nome'] ??'', 
    email: data['email'] ?? '', 
    telefone: data['telefone'] ?? '', 
    endereco: data['endereco' ] ?? '',
    role: data['role'] ?? 'Cliente',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nome': nome,
      'email': email,
      'telefone': telefone,
      'endereco': endereco,
      'role': role,
    };

  }
}