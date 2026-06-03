import 'package:flutter/foundation.dart';

import '../core/errors/app_failure.dart';
import '../core/errors/error_mapper.dart';
import '../core/utils/output_formatter.dart';
import '../core/utils/result.dart';
import '../models/ai_requirement_output.dart';
import '../models/extracted_requirement.dart';
import '../models/jira_ticket.dart';
import '../models/uploaded_document.dart';
import '../shared/services/ai_generation_service.dart';
import '../shared/services/clipboard_service.dart';
import '../shared/services/document_picker_service.dart';
import '../shared/services/document_text_extractor_service.dart';
import 'brief_converter_state.dart';

class BriefConverterViewModel extends ChangeNotifier {
  BriefConverterViewModel({
    required DocumentPickerService documentPickerService,
    required DocumentTextExtractorService documentTextExtractorService,
    required AiGenerationService aiGenerationService,
    required ClipboardService clipboardService,
  }) : _documentPickerService = documentPickerService,
       _documentTextExtractorService = documentTextExtractorService,
       _aiGenerationService = aiGenerationService,
       _clipboardService = clipboardService;

  final DocumentPickerService _documentPickerService;
  final DocumentTextExtractorService _documentTextExtractorService;
  final AiGenerationService _aiGenerationService;
  final ClipboardService _clipboardService;

  BriefConverterState _state = const BriefConverterState();

  BriefConverterState get state => _state;
  UploadedDocument? get selectedDocument => _state.selectedDocument;
  ExtractedRequirement? get extractedRequirement => _state.extractedRequirement;
  AiRequirementOutput? get aiOutput => _state.aiOutput;
  BriefConverterStatus get status => _state.status;
  String? get errorMessage => _state.errorMessage;
  String? get copiedMessage => _state.copiedMessage;
  bool get isLoading => _state.isLoading;
  int? get reorganizingTicketIndex => _state.reorganizingTicketIndex;

  Future<void> pickExtractAndAnalyzeDocument() async {
    if (isLoading) {
      return;
    }

    _updateState(
      _state.copyWith(
        status: BriefConverterStatus.pickingDocument,
        clearError: true,
        clearCopiedMessage: true,
      ),
    );

    final Result<UploadedDocument> pickResult = await _documentPickerService
        .pickDocument();
    await pickResult.fold(
      onSuccess: (UploadedDocument document) async {
        _updateState(
          _state.copyWith(
            selectedDocument: document,
            status: BriefConverterStatus.extractingText,
            clearError: true,
          ),
        );

        final Result<ExtractedRequirement> extractResult =
            await _documentTextExtractorService.extractText(document);
        await extractResult.fold(
          onSuccess: (ExtractedRequirement extracted) async {
            _updateState(
              _state.copyWith(
                extractedRequirement: extracted,
                status: BriefConverterStatus.generatingRequirements,
                clearError: true,
              ),
            );

            final Result<AiRequirementOutput> generateResult =
                await _aiGenerationService.generateRequirements(
                  extracted.extractedText,
                );

            generateResult.fold(
              onSuccess: (AiRequirementOutput output) {
                _updateState(
                  _state.copyWith(
                    aiOutput: output,
                    status: BriefConverterStatus.generationSuccess,
                    clearError: true,
                  ),
                );
              },
              onFailure: (AppFailure failure) {
                _updateState(
                  _state.copyWith(
                    status: BriefConverterStatus.failure,
                    errorMessage: ErrorMapper.toMessage(failure),
                  ),
                );
              },
            );
          },
          onFailure: (AppFailure failure) async {
            _updateState(
              _state.copyWith(
                status: BriefConverterStatus.failure,
                errorMessage: ErrorMapper.toMessage(failure),
              ),
            );
          },
        );
      },
      onFailure: (AppFailure failure) async {
        final String message = ErrorMapper.toMessage(failure);
        final bool isCancel =
            failure is UnknownFailure &&
            failure.message.toLowerCase().contains('canceled');
        _updateState(
          _state.copyWith(
            status: BriefConverterStatus.failure,
            errorMessage: isCancel ? null : message,
          ),
        );
      },
    );
  }

  Future<void> copyFullOutput() async {
    final AiRequirementOutput? output = _state.aiOutput;
    if (output == null) {
      return;
    }

    final Result<void> result = await _clipboardService.copyText(
      OutputFormatter.formatFullOutput(output),
    );
    result.fold(
      onSuccess: (_) {
        _updateState(
          _state.copyWith(
            copiedMessage: 'Output copied successfully.',
            clearError: true,
          ),
        );
      },
      onFailure: (AppFailure failure) {
        _updateState(
          _state.copyWith(errorMessage: ErrorMapper.toMessage(failure)),
        );
      },
    );
  }

  Future<void> copyTicket(JiraTicket ticket) async {
    final Result<void> result = await _clipboardService.copyText(
      ticket.description,
    );
    result.fold(
      onSuccess: (_) {
        _updateState(
          _state.copyWith(
            copiedMessage: 'Ticket copied successfully.',
            clearError: true,
          ),
        );
      },
      onFailure: (AppFailure failure) {
        _updateState(
          _state.copyWith(errorMessage: ErrorMapper.toMessage(failure)),
        );
      },
    );
  }

  Future<void> reorganizeTicketAt(int index) async {
    final AiRequirementOutput? output = _state.aiOutput;
    if (output == null || index < 0 || index >= output.jiraTickets.length) {
      return;
    }
    if (_state.reorganizingTicketIndex != null) {
      return;
    }

    final JiraTicket originalTicket = output.jiraTickets[index];
    _updateState(
      _state.copyWith(reorganizingTicketIndex: index, clearError: true),
    );

    final Result<JiraTicket> result = await _aiGenerationService
        .reorganizeTicket(
          ticket: originalTicket,
          projectSummary: output.projectSummary,
        );

    result.fold(
      onSuccess: (JiraTicket updatedTicket) {
        final List<JiraTicket> updatedTickets = List<JiraTicket>.from(
          output.jiraTickets,
        );
        updatedTickets[index] = updatedTicket;
        _updateState(
          _state.copyWith(
            aiOutput: output.copyWith(jiraTickets: updatedTickets),
            copiedMessage: 'Ticket reorganized successfully.',
            clearError: true,
            clearReorganizingTicket: true,
          ),
        );
      },
      onFailure: (AppFailure failure) {
        _updateState(
          _state.copyWith(
            errorMessage: ErrorMapper.toMessage(failure),
            clearReorganizingTicket: true,
          ),
        );
      },
    );
  }

  void reset() {
    _updateState(const BriefConverterState());
  }

  void _updateState(BriefConverterState newState) {
    if (_state == newState) {
      return;
    }
    _state = newState;
    notifyListeners();
  }
}
