class AppConfig {
  static const String openAiBaseUrl = 'https://api.openai.com/v1';

  static const String textModel = String.fromEnvironment(
    'OPENAI_TEXT_MODEL',
    defaultValue: 'gpt-4.1-mini',
  );

  static const String imageModel = String.fromEnvironment(
    'OPENAI_IMAGE_MODEL',
    defaultValue: 'gpt-image-1',
  );

  static const String apiKeyFromEnv = String.fromEnvironment('OPENAI_API_KEY');

  static const String defaultLevel = 'B2';
  static const String defaultTheme = 'Project Communication';
  static const String learnerProfile =
      'Vietnamese working professional improving English for meetings, deadlines, and client communication.';
}
