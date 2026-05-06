import 'package:flutter/material.dart';

import '../../../models/uploaded_document.dart';

class UploadedFileCard extends StatelessWidget {
  const UploadedFileCard({required this.document, super.key});

  final UploadedDocument document;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(document.name, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Row(
              children: <Widget>[
                const Icon(Icons.description_outlined, size: 16),
                const SizedBox(width: 6),
                Text(document.extension.toUpperCase()),
                const SizedBox(width: 14),
                const Icon(Icons.sd_storage_outlined, size: 16),
                const SizedBox(width: 6),
                Text(_formatSize(document.sizeInBytes)),
              ],
            ),
          ],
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
