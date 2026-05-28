import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

import '../services/mercado_pago_service.dart';
import '../theme/app_colors.dart';
import 'payment_history_screen.dart';
import 'login_screen.dart';

class MachinesScreen extends StatefulWidget {
  final String accessToken;
  final String userId;

  const MachinesScreen({
    super.key,
    required this.accessToken,
    required this.userId,
  });

  @override
  State<MachinesScreen> createState() => _MachinesScreenState();
}

class _MachinesScreenState extends State<MachinesScreen> {
  late Future<List<dynamic>> maquinas;

  MqttServerClient? statusClient;
  Timer? timerStatus;

  final Map<String, DateTime> ultimoStatus = {};

  @override
  void initState() {
    super.initState();

    maquinas = MercadoPagoService.buscarCaixas(
      token: widget.accessToken,
      userId: widget.userId,
    );

    conectarStatusMQTT();

    timerStatus = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  Future<void> conectarStatusMQTT() async {
    final client = MqttServerClient(
      "broker.hivemq.com",
      "payzo-status-${DateTime.now().millisecondsSinceEpoch}",
    );

    client.port = 1883;
    client.logging(on: false);
    client.keepAlivePeriod = 20;

    try {
      await client.connect();

      if (client.connectionStatus?.state != MqttConnectionState.connected) {
        client.disconnect();
        return;
      }

      client.subscribe("r-j-l-payzo-app/status/+", MqttQos.atMostOnce);

      client.updates?.listen((event) {
        final mensagem = event.first.payload as MqttPublishMessage;

        final payload = MqttPublishPayload.bytesToStringAsString(
          mensagem.payload.message,
        );

        final json = jsonDecode(payload);

        final storeId = json["storeId"]?.toString();

        if (storeId == null) return;

        setState(() {
          ultimoStatus[storeId] = DateTime.now();
        });
      });

      statusClient = client;
    } catch (e) {
      client.disconnect();
    }
  }

  bool estaOnline(String storeId) {
    final ultimo = ultimoStatus[storeId];

    if (ultimo == null) {
      return false;
    }

    final diferenca = DateTime.now().difference(ultimo);

    return diferenca.inSeconds <= 25;
  }

  @override
  void dispose() {
    timerStatus?.cancel();
    statusClient?.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.background,

        title: const Text(
          "Minhas Máquinas",
          style: TextStyle(color: AppColors.text, fontWeight: FontWeight.bold),
        ),

        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),

            child: Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,

                  foregroundColor: Colors.white,

                  elevation: 0,

                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),

                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,

                    MaterialPageRoute(builder: (_) => const LoginScreen()),

                    (route) => false,
                  );
                },

                child: const Text(
                  "SAIR",

                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),

      body: FutureBuilder<List<dynamic>>(
        future: maquinas,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          final lista = snapshot.data ?? [];

          if (lista.isEmpty) {
            return const Center(
              child: Text(
                "Nenhuma máquina encontrada",
                style: TextStyle(color: AppColors.text),
              ),
            );
          }

          return ListView.builder(
            itemCount: lista.length,
            itemBuilder: (context, index) {
              final maquina = lista[index];

              final nome = maquina["name"]?.toString() ?? "Máquina";
              final storeId = maquina["store_id"]?.toString() ?? "";
              final externalId = maquina["external_id"]?.toString() ?? "-";

              final online = estaOnline(storeId);

              return Container(
                margin: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PaymentHistoryScreen(
                            accessToken: widget.accessToken,
                            storeId: storeId,
                            machineName: nome,
                          ),
                        ),
                      );
                    },
                    child: Ink(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 65,
                            height: 65,
                            decoration: BoxDecoration(
                              color: online
                                  ? AppColors.success.withOpacity(0.15)
                                  : Colors.redAccent.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Icon(
                              Icons.storefront,
                              color: online
                                  ? AppColors.success
                                  : Colors.redAccent,
                              size: 34,
                            ),
                          ),

                          const SizedBox(width: 18),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  nome,
                                  style: const TextStyle(
                                    color: AppColors.text,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 8),

                                Text(
                                  "Store ID: $storeId",
                                  style: const TextStyle(color: Colors.white70),
                                ),

                                const SizedBox(height: 3),

                                Text(
                                  "Caixa: $externalId",
                                  style: const TextStyle(color: Colors.white38),
                                ),

                                const SizedBox(height: 10),

                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: online
                                        ? AppColors.success.withOpacity(0.15)
                                        : Colors.redAccent.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    online ? "Online" : "Offline",
                                    style: TextStyle(
                                      color: online
                                          ? AppColors.success
                                          : Colors.redAccent,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const Icon(
                            Icons.arrow_forward_ios,
                            color: Colors.white54,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
