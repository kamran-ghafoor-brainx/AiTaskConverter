import 'package:equatable/equatable.dart';

import '../models/ai_requirement_output.dart';
import '../models/extracted_requirement.dart';
import '../models/uploaded_document.dart';

enum BriefConverterStatus {
  initial,
  pickingDocument,
  extractingText,
  extractionSuccess,
  generatingRequirements,
  generationSuccess,
  failure,
}

class BriefConverterState extends Equatable {
  const BriefConverterState({
    this.selectedDocument,
    this.extractedRequirement,
    this.aiOutput,
    this.status = BriefConverterStatus.initial,
    this.errorMessage,
    this.copiedMessage,
    this.reorganizingTicketIndex,
  });

  final UploadedDocument? selectedDocument;
  final ExtractedRequirement? extractedRequirement;
  final AiRequirementOutput? aiOutput;
  final BriefConverterStatus status;
  final String? errorMessage;
  final String? copiedMessage;
  final int? reorganizingTicketIndex;

  bool get isLoading =>
      status == BriefConverterStatus.pickingDocument ||
      status == BriefConverterStatus.extractingText ||
      status == BriefConverterStatus.generatingRequirements;

  BriefConverterState copyWith({
    UploadedDocument? selectedDocument,
    ExtractedRequirement? extractedRequirement,
    AiRequirementOutput? aiOutput,
    BriefConverterStatus? status,
    String? errorMessage,
    String? copiedMessage,
    int? reorganizingTicketIndex,
    bool clearError = false,
    bool clearCopiedMessage = false,
    bool clearReorganizingTicket = false,
  }) {
    return BriefConverterState(
      selectedDocument: selectedDocument ?? this.selectedDocument,
      extractedRequirement: extractedRequirement ?? this.extractedRequirement,
      aiOutput: aiOutput ?? this.aiOutput,
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      copiedMessage: clearCopiedMessage
          ? null
          : (copiedMessage ?? this.copiedMessage),
      reorganizingTicketIndex: clearReorganizingTicket
          ? null
          : (reorganizingTicketIndex ?? this.reorganizingTicketIndex),
    );
  }

  @override
  List<Object?> get props => <Object?>[
        selectedDocument,
        extractedRequirement,
        aiOutput,
        status,
        errorMessage,
        copiedMessage,
        reorganizingTicketIndex,
      ];
}
