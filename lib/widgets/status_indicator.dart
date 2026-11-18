import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Status indicator widget (Green/Yellow/Red)
class StatusIndicator extends StatelessWidget {
  final String status; // 'green', 'yellow', 'red'
  final double size;

  const StatusIndicator({
    super.key,
    required this.status,
    this.size = 12.0,
  });

  Color get _color {
    switch (status.toLowerCase()) {
      case 'green':
        return AppTheme.statusGreen;
      case 'yellow':
        return AppTheme.statusYellow;
      case 'red':
        return AppTheme.statusRed;
      default:
        return AppTheme.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _color,
        shape: BoxShape.circle,
      ),
    );
  }
}
