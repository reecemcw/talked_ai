// lib/screens/onboarding/onboarding_screen.dart

import 'package:flutter/material.dart';
import 'package:talked_ai/services/firebase/auth_service.dart';
import 'package:talked_ai/utils/constants.dart';
import 'package:talked_ai/screens/persona_selection_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  final _authService = AuthService();
  
  int _currentPage = 0;
  bool _isLoading = false;

  // User profile data
  String? _selectedAge;
  String? _selectedLocation;
  final List<String> _selectedTopics = [];
  String? _selectedCommunicationStyle;

  void _nextPage() {
    if (_currentPage < 3) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _previousPage() {
    _pageController.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _completeOnboarding() async {
    print('DEBUG: Starting onboarding completion');
    setState(() => _isLoading = true);

    try {
      print('DEBUG: Saving profile data to Firestore...');
      await _authService.completeOnboarding({
        'age': _selectedAge,
        'location': _selectedLocation,
        'helpTopics': _selectedTopics,
        'communicationStyle': _selectedCommunicationStyle,
      });

      print('DEBUG: Profile saved successfully');
      
      if (mounted) {
        print('DEBUG: Navigating to PersonaSelectionScreen');
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const PersonaSelectionScreen(),
          ),
        );
      }
    } catch (e) {
      print('DEBUG: Error completing onboarding: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  bool _canProceed() {
    switch (_currentPage) {
      case 0:
        return _selectedAge != null;
      case 1:
        return _selectedLocation != null && _selectedLocation!.isNotEmpty;
      case 2:
        return _selectedTopics.isNotEmpty;
      case 3:
        return _selectedCommunicationStyle != null;
      default:
        return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Progress Indicator
            LinearProgressIndicator(
              value: (_currentPage + 1) / 4,
              backgroundColor: AppColors.textLight.withOpacity(0.3),
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
            
            // Content
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (page) {
                  setState(() => _currentPage = page);
                },
                children: [
                  _buildAgePage(),
                  _buildLocationPage(),
                  _buildTopicsPage(),
                  _buildCommunicationStylePage(),
                ],
              ),
            ),
            
            // Navigation Buttons
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  if (_currentPage > 0)
                    TextButton(
                      onPressed: _previousPage,
                      child: const Text('Back'),
                    ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: _canProceed() && !_isLoading ? _nextPage : null,
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(_currentPage == 3 ? 'Get Started' : 'Continue'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAgePage() {
    return _OnboardingPage(
      title: 'How old are you?',
      subtitle: 'This helps us personalize your experience',
      child: Column(
        children: AppConstants.ageRanges.map((age) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _OptionCard(
              label: age,
              isSelected: _selectedAge == age,
              onTap: () {
                setState(() => _selectedAge = age);
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLocationPage() {
    return _OnboardingPage(
      title: 'Where are you located?',
      subtitle: 'We use this to provide relevant local resources',
      child: TextField(
        decoration: const InputDecoration(
          labelText: 'City or Region',
          hintText: 'e.g., London, UK',
          prefixIcon: Icon(Icons.location_on_outlined),
        ),
        onChanged: (value) {
          setState(() => _selectedLocation = value);
        },
      ),
    );
  }

  Widget _buildTopicsPage() {
    return _OnboardingPage(
      title: 'What would you like help with?',
      subtitle: 'Select all that apply',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: AppConstants.helpTopics.map((topic) {
          final isSelected = _selectedTopics.contains(topic);
          return FilterChip(
            label: Text(topic),
            selected: isSelected,
            onSelected: (selected) {
              setState(() {
                if (selected) {
                  _selectedTopics.add(topic);
                } else {
                  _selectedTopics.remove(topic);
                }
              });
            },
            selectedColor: AppColors.primary.withOpacity(0.2),
            checkmarkColor: AppColors.primary,
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCommunicationStylePage() {
    return _OnboardingPage(
      title: 'How would you like to communicate?',
      subtitle: 'Choose your preferred conversation style',
      child: Column(
        children: AppConstants.communicationStyles.map((style) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _OptionCard(
              label: style,
              isSelected: _selectedCommunicationStyle == style,
              onTap: () {
                setState(() => _selectedCommunicationStyle = style);
              },
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _OnboardingPage({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 32),
          Text(title, style: AppTextStyles.h2),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: AppTextStyles.bodySecondary,
          ),
          const SizedBox(height: 32),
          child,
        ],
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _OptionCard({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withOpacity(0.1) : Colors.white,
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.textLight,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.body.copyWith(
                  color: isSelected ? AppColors.primary : AppColors.textPrimary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: AppColors.primary,
              ),
          ],
        ),
      ),
    );
  }
}