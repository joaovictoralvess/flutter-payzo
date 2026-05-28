import 'package:flutter/material.dart';

import '../services/cliente_service.dart';
import '../theme/app_colors.dart';
import 'admin_clientes_screen.dart';
import 'machines_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();

  final senhaController = TextEditingController();

  bool carregando = false;

  Future<void> fazerLogin() async {
    setState(() {
      carregando = true;
    });

    final cliente = await ClienteService.login(
      email: emailController.text.trim(),

      senha: senhaController.text.trim(),
    );

    setState(() {
      carregando = false;
    });

    if (cliente == null) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,

          content: Text("Login inválido"),
        ),
      );

      return;
    }

    if (!mounted) {
      return;
    }

    Navigator.pushReplacement(
      context,

      MaterialPageRoute(
        builder: (_) => MachinesScreen(
          accessToken: cliente.accessToken,

          userId: cliente.userId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),

          child: Center(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),

                    decoration: BoxDecoration(
                      color: AppColors.card,

                      borderRadius: BorderRadius.circular(34),

                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.18),

                          blurRadius: 30,

                          spreadRadius: 1,
                        ),
                      ],
                    ),

                    child: Image.asset(
                      "assets/logoIcone.png",

                      width: 130,

                      height: 130,
                    ),
                  ),

                  const SizedBox(height: 28),

                  const Text(
                    "PAYZO",

                    style: TextStyle(
                      color: AppColors.text,

                      fontSize: 40,

                      fontWeight: FontWeight.w900,

                      letterSpacing: 1.5,
                    ),
                  ),

                  const SizedBox(height: 50),

                  TextField(
                    controller: emailController,

                    style: const TextStyle(color: AppColors.text),

                    decoration: InputDecoration(
                      hintText: "E-mail",

                      hintStyle: const TextStyle(color: Colors.white54),

                      prefixIcon: const Icon(
                        Icons.email,

                        color: AppColors.primary,
                      ),

                      filled: true,

                      fillColor: AppColors.card,

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),

                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  TextField(
                    controller: senhaController,

                    obscureText: true,

                    style: const TextStyle(color: AppColors.text),

                    decoration: InputDecoration(
                      hintText: "Senha",

                      hintStyle: const TextStyle(color: Colors.white54),

                      prefixIcon: const Icon(
                        Icons.lock,

                        color: AppColors.primary,
                      ),

                      filled: true,

                      fillColor: AppColors.card,

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),

                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 34),

                  SizedBox(
                    width: double.infinity,

                    height: 60,

                    child: ElevatedButton(
                      onPressed: carregando ? null : fazerLogin,

                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,

                        foregroundColor: Colors.white,

                        elevation: 0,

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22),
                        ),
                      ),

                      child: carregando
                          ? const SizedBox(
                              width: 26,

                              height: 26,

                              child: CircularProgressIndicator(
                                color: Colors.white,

                                strokeWidth: 2.5,
                              ),
                            )
                          : const Text(
                              "ENTRAR",

                              style: TextStyle(
                                fontSize: 20,

                                fontWeight: FontWeight.bold,

                                letterSpacing: 1,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  SizedBox(
                    width: double.infinity,

                    height: 56,

                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.push(
                          context,

                          MaterialPageRoute(
                            builder: (_) => const AdminClientesScreen(),
                          ),
                        );
                      },

                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.primary),

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22),
                        ),
                      ),

                      child: const Text(
                        "CADASTRE-SE",

                        style: TextStyle(
                          color: AppColors.primary,

                          fontWeight: FontWeight.bold,

                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
