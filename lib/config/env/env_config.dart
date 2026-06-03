import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Reads environment variables loaded from `.env` (never log secret values).
class EnvConfig {
  EnvConfig._();

  static Map<String, String> get _safeEnv =>
      dotenv.isInitialized ? dotenv.env : <String, String>{};

  static String _read(String key) => _safeEnv[key]?.trim() ?? '';

  static String get openAiApiKey => _read('OPENAI_API_KEY');

  static String get openAiModel {
    final String model = _read('OPENAI_MODEL');
    return model.isNotEmpty ? model : 'gpt-4.1-mini';
  }

  static int get openAiTimeoutSeconds {
    final String? value = _safeEnv['OPENAI_TIMEOUT_SECONDS'];
    return int.tryParse(value ?? '') ?? 60;
  }

  static bool get useProxyApi {
    final String raw = (_safeEnv['USE_PROXY_API'] ?? '').trim().toLowerCase();
    return raw == 'true' || raw == '1';
  }

  static String get proxyBaseUrl => _read('PROXY_BASE_URL');

  static String get jiraBaseUrl => _read('JIRA_BASE_URL');

  static String get jiraEmail => _read('JIRA_EMAIL');

  static String get jiraApiToken => _read('JIRA_API_TOKEN');

  static bool get hasOpenAiApiKey => openAiApiKey.isNotEmpty;

  static bool get hasJiraCredentials =>
      jiraBaseUrl.isNotEmpty && jiraEmail.isNotEmpty && jiraApiToken.isNotEmpty;
}
