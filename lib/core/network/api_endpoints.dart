import '../config/app_config.dart';

class ApiEndpoints {
  ApiEndpoints._();

  static String get baseUrl => AppConfig.baseApiUrl;
  static String get generateRequirements =>
      AppConfig.shouldUseProxyEndpoint
          ? '$baseUrl/v1/generate-requirements'
          : '$baseUrl/v1/chat/completions';
}
