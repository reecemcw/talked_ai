// lib/screens/persona/persona_selection_screen.dart

import 'package:flutter/material.dart';
import 'package:talked_ai/config/personas_config.dart';
import 'package:talked_ai/utils/constants.dart';
import 'package:talked_ai/screens/chat/chat_home_screen.dart';

class PersonaSelectionScreen extends StatefulWidget {
  const PersonaSelectionScreen({super.key});

  @override
  State<PersonaSelectionScreen> createState() => _PersonaSelectionScreenState();
}

class _PersonaSelectionScreenState extends State<PersonaSelectionScreen> {
  String? _selectedPersonaId;
  final List<PersonaConfig> _personas = PersonasConfig.allPersonas;

  void _selectPersona(String personaId) {
    setState(() {
      _selectedPersonaId = personaId;
    });
  }

  void _continueToChat() {
    if (_selectedPersonaId == null) return;

    final selectedConfig = _personas.firstWhere(
      (config) => config.persona.id == _selectedPersonaId,
    );

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => ChatScreen(
          persona: selectedConfig.persona,
          personaConfig: selectedConfig,
        ),
      ),
    );
  }

  PersonaConfig? get _selectedConfig {
    if (_selectedPersonaId == null) return null;
    return _personas.firstWhere(
      (config) => config.persona.id == _selectedPersonaId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const SizedBox(height: 24),
                  Text(
                    'Choose Your Counselor',
                    style: AppTextStyles.h2,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Select a counselor that matches your preferred communication style',
                    style: AppTextStyles.bodySecondary,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            // Persona Grid (dynamically adjusts to number of personas)
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 24,
                  childAspectRatio: 0.75,
                ),
                itemCount: _personas.length,
                itemBuilder: (context, index) {
                  final config = _personas[index];
                  final isSelected = _selectedPersonaId == config.persona.id;

                  return _PersonaCard(
                    config: config,
                    isSelected: isSelected,
                    onTap: () => _selectPersona(config.persona.id),
                  );
                },
              ),
            ),

            // Selected Persona Details
            if (_selectedConfig != null)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _selectedConfig!.displayName,
                      style: AppTextStyles.h3,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _selectedConfig!.persona.description,
                      style: AppTextStyles.body,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Chip(
                      label: Text(
                        _selectedConfig!.persona.communicationStyle.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      backgroundColor: _selectedConfig!.color.withOpacity(0.2),
                      labelStyle: TextStyle(color: _selectedConfig!.color),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _continueToChat,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                        backgroundColor: _selectedConfig!.color,
                      ),
                      child: const Text('Start Conversation'),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PersonaCard extends StatelessWidget {
  final PersonaConfig config;
  final bool isSelected;
  final VoidCallback onTap;

  const _PersonaCard({
    required this.config,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          // Avatar Circle
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: config.color.withOpacity(0.1),
              border: Border.all(
                color: isSelected ? config.color : Colors.transparent,
                width: 3,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: config.color.withOpacity(0.3),
                        blurRadius: 12,
                        spreadRadius: 2,
                      ),
                    ]
                  : null,
            ),
            child: ClipOval(
              child: _buildPersonaImage(),
            ),
          ),
          const SizedBox(height: 8),
          // Name
          Text(
            config.shortName,
            style: AppTextStyles.caption.copyWith(
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              color: isSelected ? config.color : AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildPersonaImage() {
    // Try to load image from assets, fallback to icon if not found
    return Image.asset(
      config.imagePath,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        // Fallback to colored icon if image not found
        return Container(
          color: config.color.withOpacity(0.2),
          child: Icon(
            config.fallbackIcon,
            size: 45,
            color: config.color,
          ),
        );
      },
    );
  }
}