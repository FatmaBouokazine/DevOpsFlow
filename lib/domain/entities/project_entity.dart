class ProjectEntity {
  final String id;
  final String ownerId;
  final String name;
  final String description;
  final String repositoryName;
  final bool isPrivate;
  final String defaultBranch;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int pipelineCount;

  const ProjectEntity({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.description,
    required this.repositoryName,
    this.isPrivate = true,
    this.defaultBranch = 'main',
    required this.createdAt,
    required this.updatedAt,
    this.pipelineCount = 0,
  });

  ProjectEntity copyWith({
    String? id,
    String? ownerId,
    String? name,
    String? description,
    String? repositoryName,
    bool? isPrivate,
    String? defaultBranch,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? pipelineCount,
  }) {
    return ProjectEntity(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      description: description ?? this.description,
      repositoryName: repositoryName ?? this.repositoryName,
      isPrivate: isPrivate ?? this.isPrivate,
      defaultBranch: defaultBranch ?? this.defaultBranch,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      pipelineCount: pipelineCount ?? this.pipelineCount,
    );
  }
}
