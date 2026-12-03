class Usuario {
  final int? id;
  final String nome, email, senha;
  final String? telefone, cidade, estado;
  Usuario({
    this.id,
    required this.nome,
    required this.email,
    required this.senha,
    this.telefone,
    this.cidade,
    this.estado,
  });
  Map<String, dynamic> toMap() => {
    'id': id,
    'nome': nome,
    'email': email,
    'senha': senha,
    'telefone': telefone,
    'cidade': cidade,
    'estado': estado,
    'data_criacao': DateTime.now().toIso8601String(),
  };
  factory Usuario.fromMap(Map<String, dynamic> m) => Usuario(
    id: m['id'],
    nome: m['nome'],
    email: m['email'],
    senha: m['senha'],
    telefone: m['telefone'],
    cidade: m['cidade'],
    estado: m['estado'],
  );
}
