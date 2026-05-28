import 'package:flutter/material.dart';

import '../models/cliente.dart';
import '../services/cliente_service.dart';
import '../theme/app_colors.dart';

class AddClienteScreen extends StatefulWidget {
  const AddClienteScreen({super.key});

  @override
  State<AddClienteScreen> createState() => _AddClienteScreenState();
}

class _AddClienteScreenState extends State<AddClienteScreen> {
  final nome = TextEditingController();
  final email = TextEditingController();
  final senha = TextEditingController();
  final accessToken = TextEditingController();
  final userId = TextEditingController();

  bool salvando = false;

  Future<void> salvar() async {
    if (nome.text.isEmpty ||
        email.text.isEmpty ||
        senha.text.isEmpty ||
        accessToken.text.isEmpty ||
        userId.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Preencha todos os campos")));
      return;
    }

    setState(() {
      salvando = true;
    });

    final cliente = Cliente(
      nome: nome.text.trim(),
      email: email.text.trim(),
      senha: senha.text.trim(),
      accessToken: accessToken.text.trim(),
      userId: userId.text.trim(),
    );

    await ClienteService.salvarCliente(cliente);

    if (!mounted) return;

    setState(() {
      salvando = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Cliente cadastrado com sucesso")),
    );

    Navigator.pop(context);
  }

  Widget campo({
    required String label,
    required TextEditingController controller,
    bool senhaCampo = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        obscureText: senhaCampo,
        style: const TextStyle(color: AppColors.text),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          filled: true,
          fillColor: AppColors.card,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text(
          "Adicionar Cliente",
          style: TextStyle(color: AppColors.text),
        ),
        iconTheme: const IconThemeData(color: AppColors.text),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            campo(label: "Nome", controller: nome),
            campo(label: "Email", controller: email),
            campo(label: "Senha", controller: senha, senhaCampo: true),
            campo(label: "Access Token Mercado Pago", controller: accessToken),
            campo(label: "User ID Mercado Pago", controller: userId),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: salvando ? null : salvar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: Text(
                  salvando ? "Salvando..." : "SALVAR CLIENTE",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
