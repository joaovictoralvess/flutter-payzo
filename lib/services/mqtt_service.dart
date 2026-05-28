import 'dart:convert';

import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

class MqttService {
  static Future<bool> enviarCreditoRemoto({
    required String storeId,
    required int creditos,
  }) async {
    const broker = "broker.hivemq.com";
    const topic = "r-j-l-payzo-app/renato_almeida";

    final client = MqttServerClient(
      broker,
      "payzo-app-${DateTime.now().millisecondsSinceEpoch}",
    );

    client.port = 1883;
    client.logging(on: false);
    client.keepAlivePeriod = 20;

    try {
      await client.connect();

      if (client.connectionStatus?.state != MqttConnectionState.connected) {
        client.disconnect();
        return false;
      }

      final mensagem = {
        "comando": "credito-remoto",
        "creditoRemoto": creditos.toString(),
        "storeId": storeId,
      };

      final builder = MqttClientPayloadBuilder();

      builder.addString(jsonEncode(mensagem));

      client.publishMessage(topic, MqttQos.atLeastOnce, builder.payload!);

      client.disconnect();

      return true;
    } catch (e) {
      client.disconnect();
      return false;
    }
  }
}
