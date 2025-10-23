import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../services/mqtt_service.dart';
import 'package:mqtt_client/mqtt_client.dart';

class DetectionCoordinatesService {
  final ValueNotifier<Map<String, dynamic>> coordinates = ValueNotifier({});

  DetectionCoordinatesService() {
    final mqtt = MqttService();
    mqtt.isConnected.addListener(() {
      if (mqtt.isConnected.value) {
        mqtt.subscribe('esp32/detections');
      }
    });
    mqtt.messages.listen((msg) {
      if (msg.topic == 'esp32/detections') {
        final MqttPublishMessage payloadMsg = msg.payload as MqttPublishMessage;
        final text = MqttPublishPayload.bytesToStringAsString(payloadMsg.payload.message);
        coordinates.value = jsonDecode(text);
      }
    });
  }
}
