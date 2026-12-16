import '../../domain/entities/github_user_entity.dart';

class GithubUserModel extends GithubUserEntity {
  const GithubUserModel({
    required super.id,
    required super.login,
    required super.name,
    super.email,
    required super.avatarUrl,
    required super.htmlUrl,
    super.publicRepos,
    super.totalPrivateRepos,
  });

  factory GithubUserModel.fromJson(Map<String, dynamic> json) {
    return GithubUserModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      login: json['login'] as String? ?? '',
      name: json['name'] as String? ?? json['login'] as String? ?? 'GitHub User',
      email: json['email'] as String?,
      avatarUrl: json['avatar_url'] as String? ?? '',
      htmlUrl: json['html_url'] as String? ?? '',
      publicRepos: (json['public_repos'] as num?)?.toInt() ?? 0,
      totalPrivateRepos: (json['total_private_repos'] as num?)?.toInt() ?? 0,
    );
  }
}
