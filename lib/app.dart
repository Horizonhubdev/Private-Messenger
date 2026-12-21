import 'package:flutter/material.dart';
import 'package:private_messenger/config/app_config.dart';
import 'package:private_messenger/features/home/home_screen.dart';
import 'package:private_messenger/features/onboarding/onboarding_screen.dart';
import 'package:private_messenger/services/backend.dart';

class PrivateMessengerApp extends StatelessWidget {
  const PrivateMessengerApp({super.key, required this.config});
  final AppConfig config;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Private Messenger',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF276EF1)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F8FA),
      ),
      home: Backend.isInitialized ? const HomeScreen() : OnboardingScreen(config: config),
    );
  }
}
