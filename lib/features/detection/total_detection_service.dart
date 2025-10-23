//import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../services/mqtt_service.dart';
import 'package:mqtt_client/mqtt_client.dart';

class TotalDetectionService {
  final ValueNotifier<int> totalDetection = ValueNotifier(0);

  TotalDetectionService() {
    final mqtt = MqttService();
    mqtt.isConnected.addListener(() {
      if (mqtt.isConnected.value) {
        mqtt.subscribe('esp32/totaldetections');
      }
    });
    mqtt.messages.listen((msg) {
      final topic = msg.topic;
      if (topic == 'esp32/totaldetections') {
        final payload = (msg.payload as MqttPublishMessage).payload.message;
        final text = MqttPublishPayload.bytesToStringAsString(payload);
        totalDetection.value = int.tryParse(text) ?? 0;
      }
    });
  }
}
