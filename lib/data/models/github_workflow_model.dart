import '../../domain/entities/github_workflow_entity.dart';

class GithubWorkflowModel extends GithubWorkflowEntity {
  const GithubWorkflowModel({
    required super.id,
    required super.name,
    required super.path,
    required super.state,
    required super.badgeUrl,
    required super.htmlUrl,
  });

  factory GithubWorkflowModel.fromJson(Map<String, dynamic> json) {
    return GithubWorkflowModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? 'Workflow',
      path: json['path'] as String? ?? '',
      state: json['state'] as String? ?? 'active',
      badgeUrl: json['badge_url'] as String? ?? '',
      htmlUrl: json['html_url'] as String? ?? '',
    );
  }
}
