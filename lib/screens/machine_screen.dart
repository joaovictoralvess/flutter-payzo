import 'package:flutter/material.dart';

class MachineScreen extends StatelessWidget {
  final String nome;
  final String id;

  const MachineScreen({super.key, required this.nome, required this.id});

  Widget cardInfo(String titulo, String valor, Color cor) {
    return Expanded(
      child: Container(
        height: 110,

        margin: const EdgeInsets.symmetric(horizontal: 5),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius: BorderRadius.circular(18),
        ),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Text(titulo),

            const SizedBox(height: 10),

            Text(
              valor,

              style: TextStyle(
                color: cor,

                fontSize: 24,

                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],

      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,

              padding: const EdgeInsets.only(top: 70, bottom: 30),

              decoration: const BoxDecoration(
                color: Colors.deepPurple,

                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),

                  bottomRight: Radius.circular(30),
                ),
              ),

              child: Column(
                children: [
                  const Icon(Icons.payments, color: Colors.white, size: 60),

                  const SizedBox(height: 20),

                  Text(
                    nome,

                    style: const TextStyle(
                      color: Colors.white,

                      fontSize: 30,

                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(
                    "Store ID: $id",

                    style: const TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),

              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {},

                          child: const Text("Filtros"),
                        ),
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {},

                          child: const Text("Crédito Remoto"),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  Row(
                    children: [
                      cardInfo("Total", "R\$ 44", Colors.deepPurple),

                      cardInfo("Aprovados", "15", Colors.green),

                      cardInfo("Estornados", "0", Colors.red),
                    ],
                  ),

                  const SizedBox(height: 30),

                  Container(
                    padding: const EdgeInsets.all(20),

                    decoration: BoxDecoration(
                      color: Colors.white,

                      borderRadius: BorderRadius.circular(20),
                    ),

                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        Text("PIX", style: TextStyle(fontSize: 22)),

                        SizedBox(height: 10),

                        Text("Último pagamento"),

                        SizedBox(height: 15),

                        Text("Valor: R\$2,00"),

                        Text("Status: Aprovado"),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
