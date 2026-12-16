class GithubWorkflowEntity {
  final int id;
  final String name;
  final String path;
  final String state;
  final String badgeUrl;
  final String htmlUrl;

  const GithubWorkflowEntity({
    required this.id,
    required this.name,
    required this.path,
    required this.state,
    required this.badgeUrl,
    required this.htmlUrl,
  });
}
