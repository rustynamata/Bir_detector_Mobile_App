import 'package:flutter/material.dart';
import 'pages/main_page.dart';
import 'pages/history_page.dart';
import 'pages/settings_page.dart';
import 'pages/connections_page.dart';
import 'pages/wifi_settings_page.dart';
import 'pages/mqtt_settings_page.dart';
import 'pages/detection_detail_page.dart';
import 'services/mqtt_service.dart';

void main() async {
  debugPrint('[APP] Starting Flutter application...');

    WidgetsFlutterBinding.ensureInitialized();

    final mqtt = MqttService();

    runApp(const MyApp());

    mqtt.connect(
      broker: 'localhost',  // your ESP32 broker IP
      port: 1883,
      clientId: 'flutter_client',
    );

}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    debugPrint('[APP] Building MaterialApp...');
    return MaterialApp(
      title: 'A-NOVA App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.green, useMaterial3: true),
      initialRoute: '/main_page', // ✅ set initial page
      routes: {
        '/main_page': (context) => const MainPage(),
        '/history_page': (context) => const HistoryPage(),
        '/settings': (context) => const SettingsPage(),
        '/connections': (context) => const ConnectionsPage(),
        '/wifi_settings': (context) => const WifiSettingsPage(),
        '/mqtt_settings': (context) => const MqttSettingsPage(),
        '/detection_detail': (context) {
          final detection =
              ModalRoute.of(context)!.settings.arguments as Map<String, String>;
          return DetectionDetailPage(detection: detection);
        },
      },
    );
  }
}
