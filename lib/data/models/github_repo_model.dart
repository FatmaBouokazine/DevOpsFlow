import '../../domain/entities/github_repo_entity.dart';

class GithubRepoModel extends GithubRepoEntity {
  const GithubRepoModel({
    required super.id,
    required super.name,
    required super.fullName,
    required super.owner,
    required super.ownerAvatarUrl,
    required super.isPrivate,
    super.isFork = false,
    required super.htmlUrl,
    required super.description,
    required super.defaultBranch,
    required super.language,
    required super.stargazersCount,
    required super.forksCount,
    required super.openIssuesCount,
    required super.updatedAt,
  });

  factory GithubRepoModel.fromJson(Map<String, dynamic> json) {
    final ownerMap = json['owner'] as Map<String, dynamic>? ?? {};

    DateTime parseDate(dynamic val) {
      if (val is String) {
        return DateTime.tryParse(val) ?? DateTime.now();
      }
      return DateTime.now();
    }

    return GithubRepoModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? 'Repository',
      fullName: json['full_name'] as String? ?? '',
      owner: ownerMap['login'] as String? ?? '',
      ownerAvatarUrl: ownerMap['avatar_url'] as String? ?? '',
      isPrivate: json['private'] as bool? ?? false,
      isFork: json['fork'] as bool? ?? false,
      htmlUrl: json['html_url'] as String? ?? '',
      description: json['description'] as String? ?? 'No description provided.',
      defaultBranch: json['default_branch'] as String? ?? 'main',
      language: json['language'] as String? ?? 'Dart',
      stargazersCount: (json['stargazers_count'] as num?)?.toInt() ?? 0,
      forksCount: (json['forks_count'] as num?)?.toInt() ?? 0,
      openIssuesCount: (json['open_issues_count'] as num?)?.toInt() ?? 0,
      updatedAt: parseDate(json['updated_at']),
    );
  }
}
