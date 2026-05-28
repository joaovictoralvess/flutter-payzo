import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PdfService {
  static String traduzirTipoPagamento(dynamic pagamento) {
    final metodo = pagamento["payment_method_id"]?.toString().toLowerCase();
    final tipo = pagamento["payment_type_id"]?.toString().toLowerCase();

    if (metodo == "pix" || tipo == "bank_transfer") {
      return "PIX";
    }

    if (tipo == "credit_card") {
      return "Cartão de Crédito";
    }

    if (tipo == "debit_card") {
      return "Cartão de Débito";
    }

    return "Pagamento";
  }

  static String traduzirStatus(dynamic pagamento) {
    final status = pagamento["status"]?.toString();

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
        return "Desconhecido";
    }
  }

  static String formatarData(dynamic pagamento) {
    final data = pagamento["date_created"]?.toString() ?? "-";

    if (data.length < 16) {
      return data;
    }

    final ano = data.substring(0, 4);
    final mes = data.substring(5, 7);
    final dia = data.substring(8, 10);
    final hora = data.substring(11, 16);

    return "$dia/$mes/$ano às $hora";
  }

  static Future<void> gerarHistoricoPdf({
    required String machineName,
    required List<dynamic> pagamentos,
  }) async {
    final pdf = pw.Document();

    double totalAprovado = 0;
    int aprovados = 0;
    int estornados = 0;

    for (final p in pagamentos) {
      final status = p["status"]?.toString() ?? "";

      if (status == "approved") {
        aprovados++;
        totalAprovado += (p["transaction_amount"] ?? 0).toDouble();
      }

      if (status == "refunded") {
        estornados++;
      }
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),

        build: (context) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(18),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromHex("#0F766E"),
              borderRadius: pw.BorderRadius.circular(12),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      "PAYZO",
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      "Relatório de Pagamentos",
                      style: const pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                pw.Text(
                  machineName,
                  style: pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          pw.SizedBox(height: 22),

          pw.Row(
            children: [
              _resumoCard(
                titulo: "Total aprovado",
                valor: "R\$ ${totalAprovado.toStringAsFixed(2)}",
              ),
              pw.SizedBox(width: 10),
              _resumoCard(titulo: "Aprovados", valor: aprovados.toString()),
              pw.SizedBox(width: 10),
              _resumoCard(titulo: "Estornados", valor: estornados.toString()),
            ],
          ),

          pw.SizedBox(height: 24),

          pw.Text(
            "Histórico",
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
              color: PdfColor.fromHex("#111827"),
            ),
          ),

          pw.SizedBox(height: 12),

          pw.TableHelper.fromTextArray(
            headerDecoration: pw.BoxDecoration(
              color: PdfColor.fromHex("#1F2937"),
            ),
            headerStyle: pw.TextStyle(
              color: PdfColors.white,
              fontWeight: pw.FontWeight.bold,
              fontSize: 10,
            ),
            cellStyle: const pw.TextStyle(fontSize: 9),
            cellAlignment: pw.Alignment.centerLeft,
            cellPadding: const pw.EdgeInsets.all(8),
            border: pw.TableBorder.all(
              color: PdfColor.fromHex("#E5E7EB"),
              width: 0.5,
            ),
            headers: ["ID", "Valor", "Tipo", "Status", "Data"],
            data: pagamentos.map((p) {
              return [
                p["id"]?.toString() ?? "-",
                "R\$ ${(p["transaction_amount"] ?? 0).toString()}",
                traduzirTipoPagamento(p),
                traduzirStatus(p),
                formatarData(p),
              ];
            }).toList(),
          ),

          pw.SizedBox(height: 20),

          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text(
              "Gerado pelo Payzo",
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey),
            ),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  static pw.Widget _resumoCard({
    required String titulo,
    required String valor,
  }) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.all(14),
        decoration: pw.BoxDecoration(
          color: PdfColor.fromHex("#F3F4F6"),
          borderRadius: pw.BorderRadius.circular(10),
          border: pw.Border.all(color: PdfColor.fromHex("#E5E7EB")),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              titulo,
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
            ),
            pw.SizedBox(height: 6),
            pw.Text(
              valor,
              style: pw.TextStyle(
                fontSize: 15,
                fontWeight: pw.FontWeight.bold,
                color: PdfColor.fromHex("#111827"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
