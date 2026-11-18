import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/user_preferences.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/time_window.dart';
import 'main_navigation.dart';

/// Onboarding flow screen
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _currentStep = 0;
  
  // Step 2: Time windows
  final Set<String> _selectedWindows = {};
  
  // Step 3: Energy levels
  final Map<String, String> _energyByWindow = {};
  
  // Step 4: Priority zones
  final Set<String> _priorityZones = {};
  
  // Step 5: Household
  bool _hasKids = false;
  bool _hasPets = false;
  String _messBaseline = 'medium';
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    // Initialize energy levels
    for (final window in [
      TimeWindow.morning,
      TimeWindow.midday,
      TimeWindow.afterWork,
      TimeWindow.evening,
      TimeWindow.beforeSleep,
    ]) {
      _energyByWindow[window] = 'medium';
    }
  }

  void _nextStep() {
    if (_currentStep < 4) {
      setState(() => _currentStep++);
    } else {
      _completeOnboarding();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  Future<void> _completeOnboarding() async {
    final provider = Provider.of<AppProvider>(context, listen: false);
    final zones = provider.zones;

    // Select first 3 zones as priority if none selected
    final priorityZoneIds = _priorityZones.isEmpty
        ? zones.take(3).map((z) => z.id).toList()
        : _priorityZones.toList();

    final preferences = UserPreferences(
      selectedWindows: _selectedWindows.toList(),
      energyByWindow: _energyByWindow,
      preferredMinutesMin: 2,
      preferredMinutesMax: 15,
      priorityZones: priorityZoneIds,
      hasKids: _hasKids,
      hasPets: _hasPets,
      messBaseline: _messBaseline,
      notificationsEnabled: _notificationsEnabled,
    );

    await provider.savePreferences(preferences);
    await StorageService.setOnboardingCompleted();

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MainNavigation()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Step ${_currentStep + 1} of 5'),
        leading: _currentStep > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _previousStep,
              )
            : null,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress indicator
            LinearProgressIndicator(
              value: (_currentStep + 1) / 5,
              backgroundColor: AppTheme.backgroundColor,
              valueColor: AlwaysStoppedAnimation<Color>(
                Theme.of(context).colorScheme.primary,
              ),
            ),
            Expanded(
              child: _buildStepContent(),
            ),
            // Navigation buttons
            Padding(
              padding: const EdgeInsets.all(AppTheme.spacingL),
              child: Row(
                children: [
                  if (_currentStep > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _previousStep,
                        child: const Text('Back'),
                      ),
                    ),
                  if (_currentStep > 0) const SizedBox(width: AppTheme.spacingM),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _canProceed() ? _nextStep : null,
                      child: Text(_currentStep == 4 ? 'Get Started' : 'Next'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _canProceed() {
    switch (_currentStep) {
      case 0:
        return true; // Welcome screen
      case 1:
        return _selectedWindows.isNotEmpty;
      case 2:
        return true; // Energy levels always have defaults
      case 3:
        return true; // Priority zones optional
      case 4:
        return true; // Household info
      default:
        return false;
    }
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildWelcomeStep();
      case 1:
        return _buildTimeWindowsStep();
      case 2:
        return _buildEnergyStep();
      case 3:
        return _buildPriorityZonesStep();
      case 4:
        return _buildHouseholdStep();
      default:
        return const SizedBox();
    }
  }

  Widget _buildWelcomeStep() {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingXL),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.home_outlined,
            size: 100,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: AppTheme.spacingXL),
          Text(
            'Welcome to Home Tidy',
            style: Theme.of(context).textTheme.displayMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.spacingL),
          Text(
            'Your personal assistant for keeping your home fresh and manageable, one small task at a time.',
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTimeWindowsStep() {
    final windows = [
      TimeWindow.morning,
      TimeWindow.midday,
      TimeWindow.afterWork,
      TimeWindow.evening,
      TimeWindow.beforeSleep,
    ];

    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'When are you available?',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppTheme.spacingS),
          Text(
            'Select all time windows when you might do cleaning tasks',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondary,
                ),
          ),
          const SizedBox(height: AppTheme.spacingXL),
          Expanded(
            child: ListView.builder(
              itemCount: windows.length,
              itemBuilder: (context, index) {
                final window = windows[index];
                final isSelected = _selectedWindows.contains(window);
                return Card(
                  color: isSelected
                      ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
                      : null,
                  child: CheckboxListTile(
                    value: isSelected,
                    onChanged: (value) {
                      setState(() {
                        if (value == true) {
                          _selectedWindows.add(window);
                        } else {
                          _selectedWindows.remove(window);
                        }
                      });
                    },
                    title: Text(TimeWindow.getDisplayName(window)),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnergyStep() {
    final windows = _selectedWindows.toList();
    if (windows.isEmpty) {
      return const Center(child: Text('Please select time windows first'));
    }

    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'What\'s your energy level?',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppTheme.spacingS),
          Text(
            'Tell us your typical energy for each time window',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondary,
                ),
          ),
          const SizedBox(height: AppTheme.spacingXL),
          Expanded(
            child: ListView.builder(
              itemCount: windows.length,
              itemBuilder: (context, index) {
                final window = windows[index];
                final currentEnergy = _energyByWindow[window] ?? 'medium';
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.spacingM),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          TimeWindow.getDisplayName(window),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppTheme.spacingM),
                        Row(
                          children: ['low', 'medium', 'high'].map((energy) {
                            final isSelected = currentEnergy == energy;
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppTheme.spacingXS,
                                ),
                                child: ChoiceChip(
                                  label: Text(energy.toUpperCase()),
                                  selected: isSelected,
                                  onSelected: (selected) {
                                    if (selected) {
                                      setState(() {
                                        _energyByWindow[window] = energy;
                                      });
                                    }
                                  },
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityZonesStep() {
    final provider = Provider.of<AppProvider>(context, listen: false);
    final zones = provider.zones;

    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Priority Zones',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppTheme.spacingS),
          Text(
            'Select up to 3 zones you want to focus on most (optional)',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondary,
                ),
          ),
          const SizedBox(height: AppTheme.spacingXL),
          Expanded(
            child: ListView.builder(
              itemCount: zones.length,
              itemBuilder: (context, index) {
                final zone = zones[index];
                final isSelected = _priorityZones.contains(zone.id);
                final canSelect = isSelected || _priorityZones.length < 3;
                return Card(
                  color: isSelected
                      ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
                      : null,
                  child: CheckboxListTile(
                    value: isSelected,
                    onChanged: canSelect
                        ? (value) {
                            setState(() {
                              if (value == true) {
                                _priorityZones.add(zone.id);
                              } else {
                                _priorityZones.remove(zone.id);
                              }
                            });
                          }
                        : null,
                    title: Text(zone.name),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHouseholdStep() {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tell us about your home',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppTheme.spacingXL),
          Card(
            child: SwitchListTile(
              title: const Text('I have kids'),
              value: _hasKids,
              onChanged: (value) => setState(() => _hasKids = value),
            ),
          ),
          Card(
            child: SwitchListTile(
              title: const Text('I have pets'),
              value: _hasPets,
              onChanged: (value) => setState(() => _hasPets = value),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Baseline mess level'),
              subtitle: DropdownButton<String>(
                value: _messBaseline,
                isExpanded: true,
                items: ['low', 'medium', 'high']
                    .map((level) => DropdownMenuItem(
                          value: level,
                          child: Text(level.toUpperCase()),
                        ))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _messBaseline = value);
                  }
                },
              ),
            ),
          ),
          Card(
            child: SwitchListTile(
              title: const Text('Enable notifications'),
              subtitle: const Text('Get gentle reminders for tasks'),
              value: _notificationsEnabled,
              onChanged: (value) =>
                  setState(() => _notificationsEnabled = value),
            ),
          ),
        ],
      ),
    );
  }
}
