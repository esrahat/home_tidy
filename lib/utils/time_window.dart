/// Utility for time window detection
class TimeWindow {
  static const String morning = 'morning';
  static const String midday = 'midday';
  static const String afterWork = 'after_work';
  static const String evening = 'evening';
  static const String beforeSleep = 'before_sleep';

  /// Get current time window based on hour of day
  static String getCurrentWindow() {
    final hour = DateTime.now().hour;
    
    if (hour >= 5 && hour < 9) return morning;
    if (hour >= 9 && hour < 12) return midday;
    if (hour >= 12 && hour < 17) return midday;
    if (hour >= 17 && hour < 20) return afterWork;
    if (hour >= 20 && hour < 23) return evening;
    return beforeSleep;
  }

  /// Get next available time window
  static String getNextWindow(List<String> selectedWindows) {
    final current = getCurrentWindow();
    final allWindows = [morning, midday, afterWork, evening, beforeSleep];
    
    final currentIndex = allWindows.indexOf(current);
    if (currentIndex == -1) return selectedWindows.first;
    
    // Find next selected window
    for (int i = 1; i < allWindows.length; i++) {
      final nextIndex = (currentIndex + i) % allWindows.length;
      final nextWindow = allWindows[nextIndex];
      if (selectedWindows.contains(nextWindow)) {
        return nextWindow;
      }
    }
    
    return selectedWindows.first;
  }

  /// Get display name for time window
  static String getDisplayName(String window) {
    switch (window) {
      case morning:
        return 'Morning';
      case midday:
        return 'Midday';
      case afterWork:
        return 'After Work';
      case evening:
        return 'Evening';
      case beforeSleep:
        return 'Before Sleep';
      default:
        return window;
    }
  }
}
