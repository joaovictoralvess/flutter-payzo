class Machine {
  final String nome;
  final String id;

  Machine({required this.nome, required this.id});

  factory Machine.fromJson(Map<String, dynamic> json) {
    return Machine(nome: json["nome"], id: json["id"]);
  }
}
