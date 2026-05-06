import 'package:equatable/equatable.dart';

class JiraTicket extends Equatable {
  const JiraTicket({
    required this.title,
    required this.type,
    required this.priority,
    required this.description,
    required this.acceptanceCriteria,
    required this.technicalNotes,
    required this.dependencies,
    required this.clarificationRequired,
  });

  final String title;
  final String type;
  final String priority;
  final String description;
  final List<String> acceptanceCriteria;
  final List<String> technicalNotes;
  final List<String> dependencies;
  final bool clarificationRequired;

  factory JiraTicket.fromMap(Map<String, dynamic> map) {
    List<String> toStringList(dynamic value) {
      if (value is! List) {
        return <String>[];
      }
      return value.map((dynamic item) => item.toString()).toList();
    }

    return JiraTicket(
      title: map['title']?.toString() ?? '',
      type: map['type']?.toString() ?? 'Task',
      priority: map['priority']?.toString() ?? 'Medium',
      description: map['description']?.toString() ?? '',
      acceptanceCriteria: toStringList(map['acceptance_criteria']),
      technicalNotes: toStringList(map['technical_notes']),
      dependencies: toStringList(map['dependencies']),
      clarificationRequired: map['clarification_required'] == true,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        title,
        type,
        priority,
        description,
        acceptanceCriteria,
        technicalNotes,
        dependencies,
        clarificationRequired,
      ];
}
