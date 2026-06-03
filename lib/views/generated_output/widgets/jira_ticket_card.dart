import 'package:flutter/material.dart';

import '../../../models/jira_ticket.dart';

class JiraTicketCard extends StatelessWidget {
  const JiraTicketCard({
    required this.ticket,
    required this.onCopy,
    required this.onReorganize,
    super.key,
    this.isReorganizing = false,
  });

  final JiraTicket ticket;
  final VoidCallback onCopy;
  final VoidCallback onReorganize;
  final bool isReorganizing;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colors.outlineVariant),
          gradient: LinearGradient(
            colors: <Color>[
              colors.surface,
              colors.surfaceContainerHighest.withValues(alpha: 0.25),
            ],
          ),
        ),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          title: Text(
            ticket.title,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Wrap(
              spacing: 8,
              children: <Widget>[
                _Tag(label: ticket.type),
                _Tag(label: ticket.priority),
                if (ticket.clarificationRequired)
                  const _Tag(label: 'Clarification Needed'),
              ],
            ),
          ),
          children: <Widget>[
            Align(
              alignment: Alignment.centerLeft,
              child: Text(ticket.description),
            ),
            const SizedBox(height: 12),
            _ListSection(
              title: 'Acceptance Criteria',
              items: ticket.acceptanceCriteria,
            ),
            _ListSection(
              title: 'Technical Notes',
              items: ticket.technicalNotes,
            ),
            _ListSection(title: 'Dependencies', items: ticket.dependencies),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                OutlinedButton.icon(
                  onPressed: onCopy,
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text('Copy'),
                ),
                const SizedBox(width: 10),
                FilledButton.icon(
                  onPressed: isReorganizing ? null : onReorganize,
                  icon: isReorganizing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.auto_fix_high_rounded, size: 18),
                  label: Text(
                    isReorganizing ? 'Reorganizing...' : 'Reorganize',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(
          context,
        ).colorScheme.primaryContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(label, style: Theme.of(context).textTheme.labelMedium),
      ),
    );
  }
}

class _ListSection extends StatelessWidget {
  const _ListSection({required this.title, required this.items});

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          ...items.map(
            (String item) => Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text('- $item'),
            ),
          ),
        ],
      ),
    );
  }
}
