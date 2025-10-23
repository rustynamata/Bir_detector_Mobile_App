import 'package:flutter/foundation.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'dart:async';

class MqttService {
  static final MqttService _instance = MqttService._internal();
  factory MqttService() => _instance;
  MqttService._internal();

  late MqttServerClient client;
  final StreamController<MqttReceivedMessage<MqttMessage>> _messageStream = StreamController.broadcast();

  Stream<MqttReceivedMessage<MqttMessage>> get messages => _messageStream.stream;

  final ValueNotifier<bool> isConnected = ValueNotifier(false);

  void addToStream(dynamic data) {
    _messageStream.add(data);
  }

  Future<void> connect({
    required String broker,
    required int port,
    required String clientId,
  }) async {
    client = MqttServerClient(broker, clientId)
      ..port = port
      ..keepAlivePeriod = 60
      ..onConnected = onConnected
      ..onDisconnected = onDisconnected
      ..logging(on: true);

    client.setProtocolV311();

    try {
      await client.connect();
      client.updates?.listen((List<MqttReceivedMessage<MqttMessage>> c) {
        for (var msg in c) {
          _messageStream.add(msg);
        }
      });
    } catch (e) {
      debugPrint('MQTT connection failed: $e');
      isConnected.value = false;
      client.disconnect();
    }
  }

  void onConnected() {
    debugPrint('Connected to MQTT broker');
    isConnected.value = true;

  }

  void onDisconnected() {
    debugPrint('[MQTT] Disconnected — scheduling reconnect...');
    isConnected.value = false;
    _scheduleReconnect();
  }

  void _scheduleReconnect() async {
    await Future.delayed(const Duration(seconds: 5));
    if (client.connectionStatus?.state != MqttConnectionState.connected) {
      debugPrint('[MQTT] Retrying connection...');
      connect(broker: client.server, port: client.port, clientId: client.clientIdentifier);
    }
  }

  void publish(String topic, String payload) {
    if (client.connectionStatus?.state == MqttConnectionState.connected) {
      final builder = MqttClientPayloadBuilder();
      builder.addString(payload);
      client.publishMessage(topic, MqttQos.atMostOnce, builder.payload!);
    } else {
      debugPrint('[MQTT] ⚠️ Skipped publish — not connected');
    }
  }

  void subscribe(String topic) {
    if (client.connectionStatus?.state == MqttConnectionState.connected) {
      client.subscribe(topic, MqttQos.atMostOnce);
      debugPrint('[MQTT] Subscribed to $topic');
    } else {
      debugPrint('[MQTT] ⚠️ Skipped subscribe — not connected');
    }
  }
}