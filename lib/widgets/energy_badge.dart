import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Energy level badge widget
class EnergyBadge extends StatelessWidget {
  final String energy; // 'high', 'medium', 'low'

  const EnergyBadge({
    super.key,
    required this.energy,
  });

  String get _label {
    switch (energy.toLowerCase()) {
      case 'high':
        return 'High Energy';
      case 'medium':
        return 'Medium Energy';
      case 'low':
        return 'Low Energy';
      default:
        return energy;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingM,
        vertical: AppTheme.spacingXS,
      ),
      decoration: BoxDecoration(
        color: AppTheme.getEnergyColor(energy).withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusS),
        border: Border.all(
          color: AppTheme.getEnergyColor(energy),
          width: 1,
        ),
      ),
      child: Text(
        _label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppTheme.getEnergyColor(energy),
        ),
      ),
    );
  }
}
