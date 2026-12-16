enum ActivityType {
  pipelineRun,
  deployment,
  projectCreated,
  commitPushed,
}

class ActivityEntity {
  final String id;
  final String ownerId;
  final String projectId;
  final String projectName;
  final ActivityType type;
  final String title;
  final String description;
  final String status;
  final DateTime createdAt;

  const ActivityEntity({
    required this.id,
    required this.ownerId,
    required this.projectId,
    required this.projectName,
    required this.type,
    required this.title,
    required this.description,
    required this.status,
    required this.createdAt,
  });

  ActivityEntity copyWith({
    String? id,
    String? ownerId,
    String? projectId,
    String? projectName,
    ActivityType? type,
    String? title,
    String? description,
    String? status,
    DateTime? createdAt,
  }) {
    return ActivityEntity(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      projectId: projectId ?? this.projectId,
      projectName: projectName ?? this.projectName,
      type: type ?? this.type,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
