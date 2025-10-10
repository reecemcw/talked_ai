// lib/services/llm/llm_service_factory.dart

import 'llm_service_interface.dart';
import 'openai_service.dart';
import 'package:talked_ai/config/personas_config.dart';

enum LLMProvider {
  openai,
  claude,
  gemini,
}

class LLMServiceFactory {
  /// Create an LLM service based on provider
  static LLMServiceInterface create({
    required LLMProvider provider,
    required String apiKey,
    Map<String, Persona>? personas,
    String? modelOverride,
  }) {
    // Use provided personas or default from config
    final personasMap = personas ?? PersonasConfig.getPersonasMap();
    
    switch (provider) {
      case LLMProvider.openai:
        return OpenAIService(
          apiKey: apiKey,
          model: modelOverride ?? 'gpt-4o-mini',
          personas: personasMap,
        );
      
      case LLMProvider.claude:
        throw UnimplementedError('Claude integration coming soon');
      
      case LLMProvider.gemini:
        throw UnimplementedError('Gemini integration coming soon');
    }
  }

  /// Get default personas (now pulls from centralized config)
  static Map<String, Persona> getDefaultPersonas() {
    return PersonasConfig.getPersonasMap();
  }
}

// Configuration class for easy management
class LLMConfig {
  final LLMProvider provider;
  final String apiKey;
  final String? model;
  final bool streamingEnabled;

  const LLMConfig({
    required this.provider,
    required this.apiKey,
    this.model,
    this.streamingEnabled = true,
  });

  // You can load this from environment variables or Firebase Remote Config
  factory LLMConfig.fromEnvironment() {
    return LLMConfig(
      provider: LLMProvider.openai,
      apiKey: const String.fromEnvironment('OPENAI_API_KEY'),
      model: const String.fromEnvironment('LLM_MODEL', defaultValue: 'gpt-4o-mini'),
    );
  }
}