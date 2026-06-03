import 'package:flutter/material.dart';

import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../models/extracted_requirement.dart';
import 'widgets/extracted_text_preview_card.dart';

class ExtractedTextPreviewScreen extends StatelessWidget {
  const ExtractedTextPreviewScreen({
    super.key,
    this.requirement,
    this.onAnalyze,
    this.onUploadAnother,
    this.isAnalyzing = false,
    this.errorMessage,
  });

  final ExtractedRequirement? requirement;
  final VoidCallback? onAnalyze;
  final VoidCallback? onUploadAnother;
  final bool isAnalyzing;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final ExtractedRequirement? data = requirement;
    return Scaffold(
      appBar: AppBar(title: const Text('Extracted Text Preview')),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      if (data != null)
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'File Summary',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 10),
                              Text('Name: ${data.document.name}'),
                              Text(
                                'Type: ${data.document.extension.toUpperCase()}',
                              ),
                              Text(
                                'Size: ${_formatSize(data.document.sizeInBytes)}',
                              ),
                              Text('Character count: ${data.characterCount}'),
                            ],
                          ),
                        ),
                      const SizedBox(height: 12),
                      ExtractedTextPreviewCard(text: data?.extractedText ?? ''),
                      const SizedBox(height: 14),
                      if (errorMessage != null && errorMessage!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Text(
                            errorMessage!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      AppButton(
                        label: 'Analyze Requirements',
                        isLoading: isAnalyzing,
                        onPressed: onAnalyze,
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton(
                        onPressed: onUploadAnother,
                        child: const Text('Upload Another Document'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    }
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}
