import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../services/onboarding_service.dart';
import '../../dashboard/screens/dashboard_screen.dart';

/// Anamnesis screen - Health intake form
class AnamnesisScreen extends StatefulWidget {
  const AnamnesisScreen({super.key});

  @override
  State<AnamnesisScreen> createState() => _AnamnesisScreenState();
}

class _AnamnesisScreenState extends State<AnamnesisScreen> {
  final _formKey = GlobalKey<FormState>();
  final _onboardingService = OnboardingService();
  
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _targetWeightController = TextEditingController();
  final _medicalHistoryController = TextEditingController();
  final _allergiesController = TextEditingController();
  final _wakeTimeController = TextEditingController();
  final _bedTimeController = TextEditingController();
  
  String? _selectedActivityLevel;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _targetWeightController.dispose();
    _medicalHistoryController.dispose();
    _allergiesController.dispose();
    _wakeTimeController.dispose();
    _bedTimeController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedActivityLevel == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select activity level')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final success = await _onboardingService.saveAnamnesis(
        name: _nameController.text,
        age: int.parse(_ageController.text),
        height: double.parse(_heightController.text),
        weight: double.parse(_weightController.text),
        targetWeight: double.parse(_targetWeightController.text),
        medicalHistory: _medicalHistoryController.text.isEmpty 
            ? null 
            : _medicalHistoryController.text,
        allergies: _allergiesController.text.isEmpty 
            ? null 
            : _allergiesController.text,
        wakeTime: _wakeTimeController.text,
        bedTime: _bedTimeController.text,
        activityLevel: _selectedActivityLevel!,
      );

      if (!mounted) return;

      if (success) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const DashboardScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to save. Please try again.')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Health Information'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                'Tell us about yourself',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'This helps us create a personalized plan for you',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),
              // Name
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) => 
                    value?.isEmpty ?? true ? 'Please enter your name' : null,
              ),
              const SizedBox(height: 16),
              // Age
              TextFormField(
                controller: _ageController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Age',
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Please enter your age';
                  final age = int.tryParse(value!);
                  if (age == null || age < 1 || age > 120) {
                    return 'Please enter a valid age';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Height
              TextFormField(
                controller: _heightController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Height (cm)',
                  prefixIcon: Icon(Icons.height),
                ),
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Please enter height';
                  final height = double.tryParse(value!);
                  if (height == null || height < 50 || height > 250) {
                    return 'Please enter valid height (50-250 cm)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Weight
              TextFormField(
                controller: _weightController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Current Weight (kg)',
                  prefixIcon: Icon(Icons.monitor_weight),
                ),
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Please enter weight';
                  final weight = double.tryParse(value!);
                  if (weight == null || weight < 20 || weight > 300) {
                    return 'Please enter valid weight (20-300 kg)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Target Weight
              TextFormField(
                controller: _targetWeightController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Target Weight (kg)',
                  prefixIcon: Icon(Icons.flag),
                ),
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Please enter target weight';
                  final target = double.tryParse(value!);
                  if (target == null || target < 20 || target > 300) {
                    return 'Please enter valid target weight';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Medical History
              TextFormField(
                controller: _medicalHistoryController,
                decoration: const InputDecoration(
                  labelText: 'Medical History (Optional)',
                  hintText: 'e.g., Thyroid, BP, Diabetes',
                  prefixIcon: Icon(Icons.medical_services),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              // Allergies
              TextFormField(
                controller: _allergiesController,
                decoration: const InputDecoration(
                  labelText: 'Food Allergies (Optional)',
                  prefixIcon: Icon(Icons.warning),
                ),
              ),
              const SizedBox(height: 16),
              // Wake Time
              TextFormField(
                controller: _wakeTimeController,
                decoration: const InputDecoration(
                  labelText: 'Wake-up Time',
                  hintText: 'e.g., 06:00',
                  prefixIcon: Icon(Icons.wb_sunny),
                ),
                validator: (value) => 
                    value?.isEmpty ?? true ? 'Please enter wake-up time' : null,
              ),
              const SizedBox(height: 16),
              // Bed Time
              TextFormField(
                controller: _bedTimeController,
                decoration: const InputDecoration(
                  labelText: 'Bedtime',
                  hintText: 'e.g., 22:00',
                  prefixIcon: Icon(Icons.bedtime),
                ),
                validator: (value) => 
                    value?.isEmpty ?? true ? 'Please enter bedtime' : null,
              ),
              const SizedBox(height: 16),
              // Activity Level
              DropdownButtonFormField<String>(
                value: _selectedActivityLevel,
                decoration: const InputDecoration(
                  labelText: 'Activity Level',
                  prefixIcon: Icon(Icons.fitness_center),
                ),
                items: AppConstants.activityLevels.map((level) {
                  return DropdownMenuItem(
                    value: level,
                    child: Text(level),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedActivityLevel = value);
                },
                validator: (value) => 
                    value == null ? 'Please select activity level' : null,
              ),
              const SizedBox(height: 32),
              // Submit Button
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submitForm,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Continue'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

