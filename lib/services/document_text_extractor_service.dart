import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:xml/xml.dart';

import '../core/constants/app_constants.dart';
import '../core/errors/app_failure.dart';
import '../core/utils/result.dart';
import '../core/utils/text_cleaner.dart';
import '../models/extracted_requirement.dart';
import '../models/uploaded_document.dart';

class DocumentTextExtractorService {
  Future<Result<ExtractedRequirement>> extractText(
    UploadedDocument document,
  ) async {
    _debug('Extracting text for ${document.name} (${document.extension}).');
    try {
      final String extension = document.extension.toLowerCase();
      final List<int> rawBytes = await _readBytes(document);

      if (rawBytes.isEmpty) {
        _debug('Extraction failed: file bytes are empty.');
        return const FailureResult<ExtractedRequirement>(EmptyFileFailure());
      }

      if (extension == 'txt' || extension == 'md') {
        final String text = TextCleaner.sanitize(utf8.decode(rawBytes));
        _debug('Text extracted for txt/md. length=${text.length}.');
        return _toExtracted(document, text);
      }

      if (extension == 'docx') {
        final String text = _extractDocxText(rawBytes);
        _debug('Text extracted for docx. length=${text.length}.');
        return _toExtracted(document, text);
      }

      if (extension == 'pdf') {
        final String text = _extractPdfText(rawBytes);
        if (text.trim().isEmpty) {
          _debug('PDF appears scanned or unreadable.');
          return const FailureResult<ExtractedRequirement>(
            ScannedPdfUnsupportedFailure(),
          );
        }
        _debug('Text extracted for pdf. length=${text.length}.');
        return _toExtracted(document, text);
      }

      return const FailureResult<ExtractedRequirement>(UnsupportedFileFailure());
    } catch (_) {
      _debug('Extraction failed with exception.');
      return const FailureResult<ExtractedRequirement>(TextExtractionFailure());
    }
  }

  Future<List<int>> _readBytes(UploadedDocument document) async {
    if (document.bytes != null && document.bytes!.isNotEmpty) {
      return document.bytes!;
    }
    if (document.path != null && document.path!.isNotEmpty) {
      final File file = File(document.path!);
      return file.readAsBytes();
    }
    return <int>[];
  }

  String _extractDocxText(List<int> bytes) {
    final Archive archive = ZipDecoder().decodeBytes(bytes);
    final ArchiveFile documentXmlFile = archive.files.firstWhere(
      (ArchiveFile file) => file.name == 'word/document.xml',
      orElse: () => ArchiveFile('', 0, <int>[]),
    );
    if (documentXmlFile.size == 0) {
      return '';
    }

    final String xmlContent = utf8.decode(documentXmlFile.content as List<int>);
    final XmlDocument xmlDocument = XmlDocument.parse(xmlContent);
    final Iterable<XmlElement> textNodes = xmlDocument.findAllElements('w:t');
    final String text = textNodes.map((XmlElement e) => e.innerText).join(' ');
    return TextCleaner.sanitize(text);
  }

  String _extractPdfText(List<int> bytes) {
    final PdfDocument document = PdfDocument(inputBytes: bytes);
    try {
      final PdfTextExtractor extractor = PdfTextExtractor(document);
      final String text = extractor.extractText();
      return TextCleaner.sanitize(text);
    } finally {
      document.dispose();
    }
  }

  Result<ExtractedRequirement> _toExtracted(
    UploadedDocument document,
    String text,
  ) {
    if (text.trim().isEmpty) {
      return const FailureResult<ExtractedRequirement>(EmptyFileFailure());
    }

    if (text.length < AppConstants.minimumExtractedTextLength) {
      return const FailureResult<ExtractedRequirement>(
        TextExtractionFailure(message: 'Extracted text is too short.'),
      );
    }

    final String cleaned = TextCleaner.clampLength(
      text,
      AppConstants.maximumExtractedTextLength,
    );

    return Success<ExtractedRequirement>(
      ExtractedRequirement(
        document: document,
        extractedText: cleaned,
        characterCount: cleaned.length,
      ),
    );
  }

  void _debug(String message) {
    if (kDebugMode) {
      debugPrint('[DocumentTextExtractorService] $message');
    }
  }
}
