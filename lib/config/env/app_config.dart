import 'env_config.dart';

class AppConfig {
  AppConfig._();

  static bool get useProxyApi => EnvConfig.useProxyApi;
  static bool get hasProxyBaseUrl => EnvConfig.proxyBaseUrl.isNotEmpty;
  static bool get shouldUseProxyEndpoint => useProxyApi && hasProxyBaseUrl;

  static String get baseApiUrl {
    if (shouldUseProxyEndpoint) {
      return EnvConfig.proxyBaseUrl;
    }
    return 'https://api.openai.com';
  }

  static String get openAiApiKey => EnvConfig.openAiApiKey;
  static String get openAiModel => EnvConfig.openAiModel;
  static bool get hasJiraCredentials => EnvConfig.hasJiraCredentials;
}
