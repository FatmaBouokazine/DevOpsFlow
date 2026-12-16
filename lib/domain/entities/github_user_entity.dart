class GithubUserEntity {
  final int id;
  final String login;
  final String name;
  final String? email;
  final String avatarUrl;
  final String htmlUrl;
  final int publicRepos;
  final int totalPrivateRepos;

  const GithubUserEntity({
    required this.id,
    required this.login,
    required this.name,
    this.email,
    required this.avatarUrl,
    required this.htmlUrl,
    this.publicRepos = 0,
    this.totalPrivateRepos = 0,
  });
}
