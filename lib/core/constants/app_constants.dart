class AppConstants {
  static const String appName = 'Private Journal';
  static const String appVersion = '1.0.0';
  
  // Mood options
  static const List<String> moods = [
    'Happy',
    'Sad',
    'Excited',
    'Calm',
    'Anxious',
    'Grateful',
    'Frustrated',
    'Tired',
    'Inspired',
    'Stressed',
    'Content',
    'Lonely',
  ];
  
  // Default tags
  static const List<String> defaultTags = [
    'Personal',
    'Work',
    'Travel',
    'Health',
    'Family',
    'Friends',
    'Goals',
    'Reflection',
  ];
  
  // Storage keys
  static const String keyFirstLaunch = 'first_launch';
  static const String keyThemeMode = 'theme_mode';
  static const String keyAppLockEnabled = 'app_lock_enabled';
  static const String keyEncryptionEnabled = 'encryption_enabled';
  
  // Export formats
  static const String exportMarkdown = 'markdown';
  static const String exportJSON = 'json';
  static const String exportZIP = 'zip';
  static const String exportPDF = 'pdf';
}
