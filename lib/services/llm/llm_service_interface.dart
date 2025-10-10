// lib/services/llm/llm_service_interface.dart

import 'package:flutter/foundation.dart';

/// Abstract interface for LLM services
/// This allows easy switching between OpenAI, Claude, Gemini, etc.
abstract class LLMServiceInterface {
  /// Send a message and get a response
  Future<LLMResponse> sendMessage({
    required String message,
    required String personaId,
    List<ChatMessage>? conversationHistory,
  });

  /// Stream responses for real-time typing effect
  Stream<String> sendMessageStream({
    required String message,
    required String personaId,
    List<ChatMessage>? conversationHistory,
  });

  /// Get available models
  List<String> getAvailableModels();

  /// Validate API configuration
  Future<bool> validateConnection();
}

/// Standardized response format
class LLMResponse {
  final String content;
  final String modelUsed;
  final int tokensUsed;
  final DateTime timestamp;
  final String? error;

  LLMResponse({
    required this.content,
    required this.modelUsed,
    required this.tokensUsed,
    required this.timestamp,
    this.error,
  });

  bool get hasError => error != null;
}

/// Standardized message format
class ChatMessage {
  final String role; // 'user', 'assistant', 'system'
  final String content;
  final DateTime timestamp;

  ChatMessage({
    required this.role,
    required this.content,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'role': role,
        'content': content,
        'timestamp': timestamp.toIso8601String(),
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        role: json['role'],
        content: json['content'],
        timestamp: DateTime.parse(json['timestamp']),
      );
}

/// Persona configuration
class Persona {
  final String id;
  final String name;
  final String description;
  final String systemPrompt;
  final String communicationStyle;
  final String iconPath;

  Persona({
    required this.id,
    required this.name,
    required this.description,
    required this.systemPrompt,
    required this.communicationStyle,
    required this.iconPath,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'systemPrompt': systemPrompt,
        'communicationStyle': communicationStyle,
        'iconPath': iconPath,
      };

  factory Persona.fromJson(Map<String, dynamic> json) => Persona(
        id: json['id'],
        name: json['name'],
        description: json['description'],
        systemPrompt: json['systemPrompt'],
        communicationStyle: json['communicationStyle'],
        iconPath: json['iconPath'],
      );
}