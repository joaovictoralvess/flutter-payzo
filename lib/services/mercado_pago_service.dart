import 'dart:convert';

import 'package:http/http.dart' as http;

class MercadoPagoService {
  static Future<List<dynamic>> buscarCaixas({
    required String token,

    required String userId,
  }) async {
    final url = Uri.parse("https://api.mercadopago.com/pos?user_id=$userId");

    print("========== MP ==========");

    final response = await http.get(
      url,

      headers: {"Authorization": "Bearer $token"},
    );

    print(response.statusCode);

    print(response.body);

    if (response.statusCode != 200) {
      return [];
    }

    final data = jsonDecode(response.body);

    return data["results"] ?? [];
  }
}
