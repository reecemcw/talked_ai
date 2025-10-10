// lib/services/llm/openai_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'llm_service_interface.dart';

class OpenAIService implements LLMServiceInterface {
  final String apiKey;
  final String model;
  final String baseUrl;
  final Map<String, Persona> personas;

  OpenAIService({
    required this.apiKey,
    this.model = 'gpt-4o-mini',
    this.baseUrl = 'https://api.openai.com/v1',
    required this.personas,
  });

  @override
  Future<LLMResponse> sendMessage({
    required String message,
    required String personaId,
    List<ChatMessage>? conversationHistory,
  }) async {
    try {
      final persona = personas[personaId];
      if (persona == null) {
        throw Exception('Persona not found: $personaId');
      }

      // Build messages array
      final messages = _buildMessages(
        systemPrompt: persona.systemPrompt,
        userMessage: message,
        history: conversationHistory,
      );

      final response = await http.post(
        Uri.parse('$baseUrl/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': model,
          'messages': messages,
          'temperature': 0.7,
          'max_tokens': 500,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return LLMResponse(
          content: data['choices'][0]['message']['content'],
          modelUsed: data['model'],
          tokensUsed: data['usage']['total_tokens'],
          timestamp: DateTime.now(),
        );
      } else {
        return LLMResponse(
          content: '',
          modelUsed: model,
          tokensUsed: 0,
          timestamp: DateTime.now(),
          error: 'API Error: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      return LLMResponse(
        content: '',
        modelUsed: model,
        tokensUsed: 0,
        timestamp: DateTime.now(),
        error: 'Exception: $e',
      );
    }
  }

  @override
  Stream<String> sendMessageStream({
    required String message,
    required String personaId,
    List<ChatMessage>? conversationHistory,
  }) async* {
    try {
      final persona = personas[personaId];
      if (persona == null) {
        throw Exception('Persona not found: $personaId');
      }

      final messages = _buildMessages(
        systemPrompt: persona.systemPrompt,
        userMessage: message,
        history: conversationHistory,
      );

      final request = http.Request(
        'POST',
        Uri.parse('$baseUrl/chat/completions'),
      );

      request.headers.addAll({
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      });

      request.body = jsonEncode({
        'model': model,
        'messages': messages,
        'temperature': 0.7,
        'max_tokens': 500,
        'stream': true,
      });

      final streamedResponse = await request.send();
      
      await for (var chunk in streamedResponse.stream.transform(utf8.decoder)) {
        final lines = chunk.split('\n');
        for (var line in lines) {
          if (line.startsWith('data: ') && !line.contains('[DONE]')) {
            try {
              final data = jsonDecode(line.substring(6));
              final content = data['choices'][0]['delta']['content'];
              if (content != null) {
                yield content;
              }
            } catch (_) {}
          }
        }
      }
    } catch (e) {
      yield 'Error: $e';
    }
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
        Uri.parse('$baseUrl/models'),
        headers: {'Authorization': 'Bearer $apiKey'},
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  List<Map<String, String>> _buildMessages({
    required String systemPrompt,
    required String userMessage,
    List<ChatMessage>? history,
  }) {
    final messages = <Map<String, String>>[];

    // Add system prompt
    messages.add({
      'role': 'system',
      'content': systemPrompt,
    });

    // Add conversation history (last 10 messages for context)
    if (history != null && history.isNotEmpty) {
      final recentHistory = history.length > 10 
          ? history.sublist(history.length - 10) 
          : history;
      
      for (var msg in recentHistory) {
        messages.add({
          'role': msg.role,
          'content': msg.content,
        });
      }
    }

    // Add current user message
    messages.add({
      'role': 'user',
      'content': userMessage,
    });

    return messages;
  }
}