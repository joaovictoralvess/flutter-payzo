import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/cliente.dart';

class ClienteService {
  static const _storage = FlutterSecureStorage();

  static const _key = "clientes";

  static Future<List<Cliente>> listarClientes() async {
    final data = await _storage.read(key: _key);

    if (data == null) {
      return [];
    }

    final List lista = jsonDecode(data);

    return lista.map((item) {
      return Cliente.fromJson(item);
    }).toList();
  }

  static Future<void> salvarCliente(Cliente cliente) async {
    final clientes = await listarClientes();

    clientes.add(cliente);

    final json = clientes.map((c) => c.toJson()).toList();

    await _storage.write(key: _key, value: jsonEncode(json));
  }

  static Future<Cliente?> login({
    required String email,
    required String senha,
  }) async {
    final clientes = await listarClientes();

    for (final cliente in clientes) {
      if (cliente.email == email && cliente.senha == senha) {
        return cliente;
      }
    }

    return null;
  }

  static Future<void> deletarCliente(String email) async {
    final clientes = await listarClientes();

    clientes.removeWhere((cliente) => cliente.email == email);

    final json = clientes.map((c) => c.toJson()).toList();

    await _storage.write(key: _key, value: jsonEncode(json));
  }
}
