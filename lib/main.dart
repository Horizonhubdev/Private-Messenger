import 'package:flutter/material.dart';
import 'package:private_messenger/app.dart';
import 'package:private_messenger/config/app_config.dart';
import 'package:private_messenger/services/backend.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = AppConfig.fromEnvironment();
  if (config.hasBackendConfig) {
    await Backend.initialize(config);
  }
  runApp(PrivateMessengerApp(config: config));
}
