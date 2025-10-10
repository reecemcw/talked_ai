// lib/config/personas_config.dart

import 'package:flutter/material.dart';
import 'package:talked_ai/services/llm/llm_service_interface.dart';

// Import individual persona files
import 'personas/taylor_swift.dart';
import 'personas/borat.dart';
import 'personas/connor_williams.dart';

/// Persona metadata including visual properties
class PersonaConfig {
  final Persona persona;
  final String displayName;
  final String shortName;
  final String imagePath;
  final IconData fallbackIcon;
  final Color color;

  PersonaConfig({
    required this.persona,
    required this.displayName,
    required this.shortName,
    required this.imagePath,
    required this.fallbackIcon,
    required this.color,
  });
}

/// Central registry for all personas
/// To add a new persona:
/// 1. Create lib/config/personas/new_persona.dart (copy one of the existing ones)
/// 2. Import it at the top of this file
/// 3. Add it to the list below (just one line!)
class PersonasConfig {
  static final List<PersonaConfig> allPersonas = [
    TaylorSwiftPersona.config,
    BoratPersona.config,
    ConnorWilliamsPersona.config

  ];

  /// Get all personas as a map (for LLM service)
  static Map<String, Persona> getPersonasMap() {
    return {
      for (var config in allPersonas) config.persona.id: config.persona
    };
  }

  /// Get persona config by ID
  static PersonaConfig? getConfigById(String id) {
    try {
      return allPersonas.firstWhere((config) => config.persona.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Get total number of personas
  static int get count => allPersonas.length;
}