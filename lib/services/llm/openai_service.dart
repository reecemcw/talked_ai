// lib/services/llm/openai_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:talked_ai/services/llm/llm_service_interface.dart';
// import 'package:talked_ai/config/personas_config.dart';

class OpenAIService implements LLMServiceInterface {
  static const String _baseUrl = 'https://api.openai.com/v1/chat/completions';
  final String _apiKey;
  final String _model;
  final Map<String, Persona>? _personas;

  OpenAIService({
    String? apiKey,
    String? model,
    Map<String, Persona>? personas,
  })  : _apiKey = apiKey ?? dotenv.env['OPENAI_API_KEY'] ?? '',
        _model = model ?? 'gpt-4o-mini',
        _personas = personas {
    if (_apiKey.isEmpty) {
      throw Exception('OPENAI_API_KEY not provided and not found in .env file');
    }
  }

  @override
  Future<LLMResponse> sendMessage({
    required String message,
    required String personaId,
    List<ChatMessage>? conversationHistory,
    Persona? persona,
  }) async {
    final startTime = DateTime.now();

    try {
      // Build messages array
      final messages = <Map<String, dynamic>>[
        {
          'role': 'system',
          'content': _buildSystemPrompt(persona),
        },
        if (conversationHistory != null)
          ...conversationHistory.map((msg) => {
                'role': msg.role,
                'content': msg.content,
              }),
        {
          'role': 'user',
          'content': message,
        },
      ];

      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': _model,
          'messages': messages,
          'temperature': 0.7,
          'max_tokens': 800,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices'][0]['message']['content'] as String;
        final tokensUsed = data['usage']['total_tokens'] as int;

        return LLMResponse(
          content: content,
          modelUsed: _model,
          tokensUsed: tokensUsed,
          timestamp: startTime,
        );
      } else {
        final error = jsonDecode(response.body);
        return LLMResponse(
          content: '',
          modelUsed: _model,
          tokensUsed: 0,
          timestamp: startTime,
          error: 'API Error: ${error['error']['message']}',
        );
      }
    } catch (e) {
      return LLMResponse(
        content: '',
        modelUsed: _model,
        tokensUsed: 0,
        timestamp: startTime,
        error: 'Failed to send message: $e',
      );
    }
  }

  @override
  Stream<String> sendMessageStream({
    required String message,
    required String personaId,
    List<ChatMessage>? conversationHistory,
    Persona? persona,
  }) async* {
    // TODO: Implement streaming for real-time typing effect
    // For now, fall back to regular message
    final response = await sendMessage(
      message: message,
      personaId: personaId,
      conversationHistory: conversationHistory,
      persona: persona,
    );

    if (response.hasError) {
      throw Exception(response.error);
    }

    yield response.content;
  }

  @override
  List<String> getAvailableModels() {
    return [
      'gpt-4o-mini',
      'gpt-4o',
      'gpt-4-turbo',
      'gpt-3.5-turbo',
    ];
  }

  @override
  Future<bool> validateConnection() async {
    try {
      final response = await http.get(
        Uri.parse('https://api.openai.com/v1/models'),
        headers: {
          'Authorization': 'Bearer $_apiKey',
        },
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  String _buildSystemPrompt(Persona? persona) {
    if (persona == null) {
      return 'You are a helpful assistant.';
    }

    // Use the systemPrompt if available, otherwise build a basic one
    if (persona.systemPrompt.isNotEmpty) {
      return persona.systemPrompt;
    }

    // Fallback if systemPrompt is empty
    return '''You are ${persona.name}.

Description: ${persona.description}

Communication Style: ${persona.communicationStyle}

Stay in character and embody these traits in your responses. Be natural and conversational.''';
  }
}