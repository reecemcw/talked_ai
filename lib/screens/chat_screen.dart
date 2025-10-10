// lib/screens/chat/chat_screen.dart

import 'package:flutter/material.dart';
import 'package:talked_ai/services/llm/llm_service_interface.dart';
import 'package:talked_ai/config/personas_config.dart';
import 'package:talked_ai/services/firebase/auth_service.dart';
import 'package:talked_ai/utils/constants.dart';
import 'package:talked_ai/screens/login_screen.dart';
import 'package:talked_ai/screens/persona_selection_screen.dart';

class ChatScreen extends StatelessWidget {
  final Persona persona;
  final PersonaConfig personaConfig;

  const ChatScreen({
    super.key,
    required this.persona,
    required this.personaConfig,
  });

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => const PersonaSelectionScreen(),
              ),
            );
          },
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: personaConfig.color.withOpacity(0.2),
              ),
              child: ClipOval(
                child: Image.asset(
                  personaConfig.imagePath,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Icon(
                      personaConfig.fallbackIcon,
                      size: 20,
                      color: personaConfig.color,
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(personaConfig.displayName),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authService.signOut();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (context) => const LoginScreen(),
                  ),
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: personaConfig.color.withOpacity(0.2),
                ),
                child: ClipOval(
                  child: Image.asset(
                    personaConfig.imagePath,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        Icons.chat_bubble_outline,
                        size: 60,
                        color: personaConfig.color,
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Ready to talk with ${personaConfig.displayName}?',
                style: AppTextStyles.h3,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                persona.description,
                style: AppTextStyles.body,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Chip(
                label: Text(
                  persona.communicationStyle.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                backgroundColor: personaConfig.color.withOpacity(0.2),
              ),
              const SizedBox(height: 48),
              Text(
                'Chat interface with LLM integration coming soon...',
                style: AppTextStyles.bodySecondary,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('LLM chat integration in progress!'),
                    ),
                  );
                },
                icon: const Icon(Icons.send),
                label: const Text('Start Conversation (Coming Soon)'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: personaConfig.color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}