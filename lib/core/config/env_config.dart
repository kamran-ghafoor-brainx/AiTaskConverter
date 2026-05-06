import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvConfig {
  EnvConfig._();

  static Map<String, String> get _safeEnv =>
      dotenv.isInitialized ? dotenv.env : <String, String>{};

  static String get openAiApiKey => _safeEnv['OPENAI_API_KEY']?.trim() ?? '';

  static String get openAiModel =>
      _safeEnv['OPENAI_MODEL']?.trim().isNotEmpty == true
          ? _safeEnv['OPENAI_MODEL']!.trim()
          : 'gpt-4.1-mini';

  static int get openAiTimeoutSeconds {
    final String? value = _safeEnv['OPENAI_TIMEOUT_SECONDS'];
    return int.tryParse(value ?? '') ?? 60;
  }

  static bool get useProxyApi {
    final String raw = (_safeEnv['USE_PROXY_API'] ?? '').trim().toLowerCase();
    return raw == 'true' || raw == '1';
  }

  static String get proxyBaseUrl =>
      _safeEnv['PROXY_BASE_URL']?.trim() ?? '';
}
