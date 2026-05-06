import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';

import '../core/config/env_config.dart';
import '../core/constants/ai_prompt_templates.dart';
import '../core/constants/app_constants.dart';
import '../core/errors/app_failure.dart';
import '../core/network/api_endpoints.dart';
import '../core/network/http_client.dart';
import '../core/utils/result.dart';
import '../models/ai_requirement_output.dart';
import '../models/jira_ticket.dart';

class AiGenerationService {
  AiGenerationService({HttpClient? httpClient})
      : _httpClient = httpClient ?? HttpClient();

  final HttpClient _httpClient;

  Future<Result<AiRequirementOutput>> generateRequirements(
    String extractedText,
  ) async {
    final String apiKey = EnvConfig.openAiApiKey;
    _debug(
      'generateRequirements started. extractedLength=${extractedText.length}, apiKeyPresent=${apiKey.isNotEmpty}',
    );
    if (apiKey.isEmpty) {
      return const FailureResult<AiRequirementOutput>(MissingApiKeyFailure());
    }

    try {
      final Uri uri = Uri.parse(ApiEndpoints.generateRequirements);
      _debug('Calling endpoint: $uri');
      final Map<String, String> headers = <String, String>{
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      };

      final String body = jsonEncode(<String, dynamic>{
        'model': AppConstants.openAiModel,
        'temperature': AppConstants.aiTemperature,
        'messages': <Map<String, String>>[
          <String, String>{
            'role': 'system',
            'content': AiPromptTemplates.requirementsToJiraJson,
          },
          <String, String>{'role': 'user', 'content': extractedText},
        ],
      });

      final response = await _httpClient.post(
        uri,
        headers: headers,
        body: body,
        timeout: Duration(seconds: EnvConfig.openAiTimeoutSeconds),
      );
      _debug('HTTP status: ${response.statusCode}');

      if (response.statusCode >= 500) {
        _debug('Failure mapped: ServerFailure');
        return const FailureResult<AiRequirementOutput>(ServerFailure());
      }
      if (response.statusCode == 401 || response.statusCode == 403) {
        _debug('Failure mapped: InvalidApiConfigurationFailure');
        return const FailureResult<AiRequirementOutput>(
          InvalidApiConfigurationFailure(),
        );
      }
      if (response.statusCode == 429) {
        _debug('Failure mapped: RateLimitFailure');
        return const FailureResult<AiRequirementOutput>(RateLimitFailure());
      }
      if (response.statusCode >= 400) {
        _debug('Failure mapped: UnknownFailure for non-network 4xx');
        return FailureResult<AiRequirementOutput>(
          UnknownFailure(message: 'Request failed with status ${response.statusCode}.'),
        );
      }
      if (response.body.trim().isEmpty) {
        _debug('Failure mapped: InvalidAiResponseFailure (empty body)');
        return const FailureResult<AiRequirementOutput>(InvalidAiResponseFailure());
      }

      final Map<String, dynamic> payload =
          jsonDecode(response.body) as Map<String, dynamic>;
      final Map<String, dynamic> parsedOutput = _extractOutputPayload(payload);
      _debug('AI response parsed successfully.');
      return Success<AiRequirementOutput>(
        AiRequirementOutput.fromMap(parsedOutput),
      );
    } on SocketException {
      _debug('Failure mapped: NetworkFailure (SocketException)');
      return const FailureResult<AiRequirementOutput>(NetworkFailure());
    } on HttpException {
      _debug('Failure mapped: NetworkFailure (HttpException)');
      return const FailureResult<AiRequirementOutput>(NetworkFailure());
    } on TimeoutException {
      _debug('Failure mapped: TimeoutFailure');
      return const FailureResult<AiRequirementOutput>(TimeoutFailure());
    } on FormatException {
      _debug('Failure mapped: InvalidAiResponseFailure (FormatException)');
      return const FailureResult<AiRequirementOutput>(InvalidAiResponseFailure());
    } on TypeError {
      _debug('Failure mapped: InvalidAiResponseFailure (TypeError)');
      return const FailureResult<AiRequirementOutput>(InvalidAiResponseFailure());
    } on Exception {
      _debug('Failure mapped: UnknownFailure (generic exception)');
      return const FailureResult<AiRequirementOutput>(UnknownFailure());
    }
  }

  Future<Result<JiraTicket>> reorganizeTicket({
    required JiraTicket ticket,
    required String projectSummary,
  }) async {
    final String apiKey = EnvConfig.openAiApiKey;
    _debug(
      'reorganizeTicket started. apiKeyPresent=${apiKey.isNotEmpty}, ticketTitleLength=${ticket.title.length}',
    );
    if (apiKey.isEmpty) {
      return const FailureResult<JiraTicket>(MissingApiKeyFailure());
    }

    try {
      final Uri uri = Uri.parse(ApiEndpoints.generateRequirements);
      _debug('Calling endpoint: $uri');
      final Map<String, String> headers = <String, String>{
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      };

      final Map<String, dynamic> ticketJson = <String, dynamic>{
        'title': ticket.title,
        'type': ticket.type,
        'priority': ticket.priority,
        'description': ticket.description,
        'acceptance_criteria': ticket.acceptanceCriteria,
        'technical_notes': ticket.technicalNotes,
        'dependencies': ticket.dependencies,
        'clarification_required': ticket.clarificationRequired,
      };

      final String body = jsonEncode(<String, dynamic>{
        'model': AppConstants.openAiModel,
        'temperature': AppConstants.aiTemperature,
        'messages': <Map<String, String>>[
          <String, String>{
            'role': 'system',
            'content': AiPromptTemplates.reorganizeTicketJson,
          },
          <String, String>{
            'role': 'user',
            'content':
                'Project summary:\n$projectSummary\n\nTicket:\n${jsonEncode(ticketJson)}',
          },
        ],
      });

      final response = await _httpClient.post(
        uri,
        headers: headers,
        body: body,
        timeout: Duration(seconds: EnvConfig.openAiTimeoutSeconds),
      );
      _debug('HTTP status: ${response.statusCode}');

      if (response.statusCode >= 500) {
        return const FailureResult<JiraTicket>(ServerFailure());
      }
      if (response.statusCode == 401 || response.statusCode == 403) {
        return const FailureResult<JiraTicket>(InvalidApiConfigurationFailure());
      }
      if (response.statusCode == 429) {
        return const FailureResult<JiraTicket>(RateLimitFailure());
      }
      if (response.statusCode >= 400) {
        return FailureResult<JiraTicket>(
          UnknownFailure(message: 'Request failed with status ${response.statusCode}.'),
        );
      }

      final Map<String, dynamic> payload =
          jsonDecode(response.body) as Map<String, dynamic>;
      final Map<String, dynamic> parsedOutput = _extractOutputPayload(payload);
      return Success<JiraTicket>(JiraTicket.fromMap(parsedOutput));
    } on SocketException {
      return const FailureResult<JiraTicket>(NetworkFailure());
    } on HttpException {
      return const FailureResult<JiraTicket>(NetworkFailure());
    } on TimeoutException {
      return const FailureResult<JiraTicket>(TimeoutFailure());
    } on FormatException {
      return const FailureResult<JiraTicket>(InvalidAiResponseFailure());
    } on TypeError {
      return const FailureResult<JiraTicket>(InvalidAiResponseFailure());
    } on Exception {
      return const FailureResult<JiraTicket>(UnknownFailure());
    }
  }

  Map<String, dynamic> _extractOutputPayload(Map<String, dynamic> payload) {
    if (payload.containsKey('project_summary')) {
      return payload;
    }
    if (payload.containsKey('title') && payload.containsKey('description')) {
      return payload;
    }

    final List<dynamic> choices = payload['choices'] as List<dynamic>? ?? <dynamic>[];
    if (choices.isEmpty || choices.first is! Map<String, dynamic>) {
      throw const FormatException('Missing AI choices');
    }
    final Map<String, dynamic> firstChoice = choices.first as Map<String, dynamic>;
    final Map<String, dynamic> message =
        firstChoice['message'] as Map<String, dynamic>? ?? <String, dynamic>{};
    final String rawContent = message['content']?.toString() ?? '';
    if (rawContent.trim().isEmpty) {
      throw const FormatException('Empty content');
    }

    final String cleanedJson = _stripCodeFences(rawContent);
    return jsonDecode(cleanedJson) as Map<String, dynamic>;
  }

  String _stripCodeFences(String value) {
    String output = value.trim();
    if (output.startsWith('```')) {
      output = output.replaceFirst(RegExp(r'^```(?:json)?\s*'), '');
      output = output.replaceFirst(RegExp(r'\s*```$'), '');
    }
    return output.trim();
  }

  void _debug(String message) {
    if (kDebugMode) {
      debugPrint('[AiGenerationService] $message');
    }
  }
}
