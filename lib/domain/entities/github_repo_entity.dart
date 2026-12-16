class GithubRepoEntity {
  final int id;
  final String name;
  final String fullName;
  final String owner;
  final String ownerAvatarUrl;
  final bool isPrivate;
  final bool isFork;
  final String htmlUrl;
  final String description;
  final String defaultBranch;
  final String language;
  final int stargazersCount;
  final int forksCount;
  final int openIssuesCount;
  final DateTime updatedAt;

  const GithubRepoEntity({
    required this.id,
    required this.name,
    required this.fullName,
    required this.owner,
    required this.ownerAvatarUrl,
    required this.isPrivate,
    this.isFork = false,
    required this.htmlUrl,
    required this.description,
    required this.defaultBranch,
    required this.language,
    required this.stargazersCount,
    required this.forksCount,
    required this.openIssuesCount,
    required this.updatedAt,
  });
}
