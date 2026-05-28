class Cliente {
  final String nome;
  final String email;
  final String senha;
  final String accessToken;
  final String userId;

  Cliente({
    required this.nome,
    required this.email,
    required this.senha,
    required this.accessToken,
    required this.userId,
  });

  Map<String, dynamic> toJson() {
    return {
      "nome": nome,
      "email": email,
      "senha": senha,
      "accessToken": accessToken,
      "userId": userId,
    };
  }

  factory Cliente.fromJson(Map<String, dynamic> json) {
    return Cliente(
      nome: json["nome"],
      email: json["email"],
      senha: json["senha"],
      accessToken: json["accessToken"],
      userId: json["userId"],
    );
  }
}
