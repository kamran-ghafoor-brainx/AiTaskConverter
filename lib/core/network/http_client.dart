import 'dart:async';

import 'package:http/http.dart' as http;

import '../constants/app_constants.dart';

class HttpClient {
  HttpClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Duration get timeout =>
      const Duration(seconds: AppConstants.apiTimeoutSeconds);

  Future<http.Response> post(
    Uri uri, {
    Map<String, String>? headers,
    Object? body,
    Duration? timeout,
  }) {
    return _client
        .post(uri, headers: headers, body: body)
        .timeout(timeout ?? this.timeout);
  }

  void dispose() => _client.close();
}
