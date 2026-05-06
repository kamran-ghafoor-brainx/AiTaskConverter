class AppConstants {
  AppConstants._();

  static const String appName = 'AI Brief to Jira Converter';
  static const List<String> supportedFileExtensions = <String>[
    'pdf',
    'docx',
    'txt',
    'md',
  ];
  static const int maxFileSizeInBytes = 10 * 1024 * 1024;
  static const int minimumExtractedTextLength = 50;
  static const int maximumExtractedTextLength = 50000;
  static const String openAiModel = 'gpt-4.1-mini';
  static const double aiTemperature = 0.2;
  static const int apiTimeoutSeconds = 60;
}
