import '../models/machine.dart';

class MachineService {
  static Future<List<Machine>> buscarMaquinas(String usuario) async {
    await Future.delayed(const Duration(seconds: 1));

    final banco = {
      "renato_almeida": [
        {"nome": "Maquina definitiva", "id": "67193077"},
      ],
    };

    final lista = banco[usuario] ?? [];

    return lista.map((e) => Machine.fromJson(e)).toList();
  }
}
