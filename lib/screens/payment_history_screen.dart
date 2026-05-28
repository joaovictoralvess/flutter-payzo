import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../services/mqtt_service.dart';
import '../services/pdf_service.dart';
import '../theme/app_colors.dart';

class PaymentHistoryScreen extends StatefulWidget {
  final String accessToken;
  final String storeId;
  final String machineName;

  const PaymentHistoryScreen({
    super.key,
    required this.accessToken,
    required this.storeId,
    required this.machineName,
  });

  @override
  State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {
  late Future<List<dynamic>> pagamentos;

  DateTime? dataInicial;
  DateTime? dataFinal;

  @override
  void initState() {
    super.initState();
    pagamentos = buscarPagamentos();
  }

  Future<List<dynamic>> buscarPagamentos() async {
    final response = await http.get(
      Uri.parse(
        "https://api.mercadopago.com/v1/payments/search"
        "?sort=date_created"
        "&criteria=desc"
        "&limit=50",
      ),
      headers: {"Authorization": "Bearer ${widget.accessToken}"},
    );

    if (response.statusCode != 200) {
      return [];
    }

    final data = jsonDecode(response.body);
    final List lista = data["results"] ?? [];

    return lista.where((p) {
      return p["store_id"]?.toString() == widget.storeId;
    }).toList();
  }

  void atualizarPagamentos() {
    setState(() {
      pagamentos = buscarPagamentos();
    });
  }

  String formatarData(String dataIso) {
    try {
      final dataUtc = DateTime.parse(dataIso).toUtc();

      final dataBrasil = dataUtc.subtract(const Duration(hours: 3));

      return DateFormat("dd/MM/yyyy 'às' HH:mm").format(dataBrasil);
    } catch (e) {
      return dataIso;
    }
  }

  List<dynamic> aplicarFiltroData(List<dynamic> listaOriginal) {
    return listaOriginal.where((pagamento) {
      if (dataInicial == null || dataFinal == null) {
        return true;
      }

      final dataString = pagamento["date_created"]?.toString();

      if (dataString == null) {
        return false;
      }

      final dataPagamento = DateTime.parse(
        dataString,
      ).toUtc().subtract(const Duration(hours: 3));

      return dataPagamento.isAfter(
            dataInicial!.subtract(const Duration(seconds: 1)),
          ) &&
          dataPagamento.isBefore(dataFinal!.add(const Duration(seconds: 1)));
    }).toList();
  }

  Future<void> selecionarFiltroData() async {
    final inicio = await showDatePicker(
      context: context,
      initialDate: dataInicial ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (inicio == null) return;

    final fim = await showDatePicker(
      context: context,
      initialDate: dataFinal ?? inicio,
      firstDate: inicio,
      lastDate: DateTime.now(),
    );

    if (fim == null) return;

    setState(() {
      dataInicial = DateTime(inicio.year, inicio.month, inicio.day, 0, 0, 0);

      dataFinal = DateTime(fim.year, fim.month, fim.day, 23, 59, 59);
    });
  }

  void limparFiltroData() {
    setState(() {
      dataInicial = null;
      dataFinal = null;
    });
  }

  String textoFiltro() {
    if (dataInicial == null || dataFinal == null) {
      return "FILTRAR POR DATA";
    }

    return "${DateFormat("dd/MM").format(dataInicial!)} até ${DateFormat("dd/MM").format(dataFinal!)}";
  }

  String formatarTipo(Map pagamento) {
    final metodo = pagamento["payment_method_id"]?.toString().toLowerCase();
    final tipo = pagamento["payment_type_id"]?.toString().toLowerCase();

    if (metodo == "pix" || tipo == "bank_transfer") {
      return "PIX";
    }

    if (tipo == "credit_card") {
      return "Cartão de crédito";
    }

    if (tipo == "debit_card") {
      return "Cartão de débito";
    }

    return tipo ?? "Pagamento";
  }

  IconData iconePagamento(Map pagamento) {
    final tipo = formatarTipo(pagamento).toLowerCase();

    if (tipo.contains("pix")) {
      return Icons.pix;
    }

    if (tipo.contains("cartão")) {
      return Icons.credit_card;
    }

    return Icons.payments;
  }

  Color corStatus(String status) {
    if (status == "approved") {
      return AppColors.success;
    }

    if (status == "cancelled" || status == "rejected") {
      return Colors.redAccent;
    }

    return AppColors.secondary;
  }

  String traduzirStatus(String status) {
    switch (status) {
      case "approved":
        return "Aprovado";
      case "pending":
        return "Pendente";
      case "cancelled":
        return "Cancelado";
      case "rejected":
        return "Rejeitado";
      case "refunded":
        return "Estornado";
      default:
        return status;
    }
  }

  Future<void> abrirCreditoRemoto() async {
    final controller = TextEditingController(text: "0");

    final creditos = await showDialog<int>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.card,
          title: const Text(
            "Crédito remoto",
            style: TextStyle(color: AppColors.text),
          ),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: AppColors.text),
            decoration: InputDecoration(
              labelText: "Quantidade",
              labelStyle: const TextStyle(color: Colors.white70),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Colors.white24),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Cancelar"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              onPressed: () {
                final valor = int.tryParse(controller.text);

                if (valor == null || valor <= 0) {
                  return;
                }

                Navigator.pop(context, valor);
              },
              child: const Text("Enviar"),
            ),
          ],
        );
      },
    );

    if (creditos == null) return;

    final sucesso = await MqttService.enviarCreditoRemoto(
      storeId: widget.storeId,
      creditos: creditos,
    );

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: sucesso ? AppColors.success : Colors.red,
        content: Text(
          sucesso ? "Crédito remoto enviado" : "Erro ao enviar crédito",
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.background,
        iconTheme: const IconThemeData(color: AppColors.text),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Histórico",
              style: TextStyle(
                color: AppColors.text,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              widget.machineName,
              style: const TextStyle(color: Colors.white54, fontSize: 13),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: atualizarPagamentos,
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: pagamentos,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          final listaOriginal = snapshot.data ?? [];
          final lista = aplicarFiltroData(listaOriginal);

          if (lista.isEmpty) {
            return Center(
              child: Text(
                dataInicial == null
                    ? "Nenhum pagamento encontrado"
                    : "Nenhum pagamento nesse período",
                style: const TextStyle(color: AppColors.text),
              ),
            );
          }

          double total = 0;

          for (final pagamento in lista) {
            final status = pagamento["status"]?.toString() ?? "";

            if (status == "approved") {
              total += (pagamento["transaction_amount"] ?? 0).toDouble();
            }
          }

          return Column(
            children: [
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(18),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xff0F766E), Color(0xff134E4A)],
                  ),
                  borderRadius: BorderRadius.circular(26),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Total aprovado",
                      style: TextStyle(color: Colors.white70, fontSize: 15),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "R\$ ${total.toStringAsFixed(2)}",
                      style: const TextStyle(
                        color: AppColors.text,
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "${lista.length} pagamento(s) encontrado(s)",
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: selecionarFiltroData,
                        icon: const Icon(
                          Icons.calendar_month,
                          color: Colors.white,
                        ),
                        label: Text(
                          textoFiltro(),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.card,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                      ),
                    ),

                    if (dataInicial != null && dataFinal != null) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: TextButton.icon(
                          onPressed: limparFiltroData,
                          icon: const Icon(Icons.close, color: Colors.white70),
                          label: const Text(
                            "LIMPAR FILTRO",
                            style: TextStyle(
                              color: Colors.white70,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: abrirCreditoRemoto,
                        icon: const Icon(Icons.flash_on, color: Colors.white),
                        label: const Text(
                          "CRÉDITO REMOTO",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.card,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          await PdfService.gerarHistoricoPdf(
                            machineName: widget.machineName,
                            pagamentos: lista,
                          );
                        },
                        icon: const Icon(
                          Icons.picture_as_pdf,
                          color: Colors.white,
                        ),
                        label: const Text(
                          "GERAR PDF",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xff334155),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    atualizarPagamentos();
                  },
                  child: ListView.builder(
                    itemCount: lista.length,
                    itemBuilder: (context, index) {
                      final pagamento = lista[index];

                      final valor = pagamento["transaction_amount"] ?? 0;
                      final status = pagamento["status"]?.toString() ?? "-";
                      final data = pagamento["date_created"]?.toString() ?? "-";
                      final tipo = formatarTipo(pagamento);

                      return Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 8,
                        ),
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: Colors.white10),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Icon(
                                iconePagamento(pagamento),
                                color: AppColors.primary,
                                size: 30,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "R\$ ${valor.toString()}",
                                    style: const TextStyle(
                                      color: AppColors.text,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    tipo,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    formatarData(data),
                                    style: const TextStyle(
                                      color: Colors.white38,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: corStatus(status).withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                traduzirStatus(status),
                                style: TextStyle(
                                  color: corStatus(status),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
