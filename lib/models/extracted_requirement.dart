import 'package:equatable/equatable.dart';

import 'uploaded_document.dart';

class ExtractedRequirement extends Equatable {
  const ExtractedRequirement({
    required this.document,
    required this.extractedText,
    required this.characterCount,
  });

  final UploadedDocument document;
  final String extractedText;
  final int characterCount;

  @override
  List<Object?> get props => <Object?>[document, extractedText, characterCount];
}
