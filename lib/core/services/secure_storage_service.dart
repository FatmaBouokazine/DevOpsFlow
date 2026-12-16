import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  SecureStorageService._();
  static final SecureStorageService instance = SecureStorageService._();

  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  static const String _keyGithubToken = 'devopsflow_github_pat';
  static const String _keyGithubUsername = 'devopsflow_github_username';

  Future<void> saveGithubToken(String token) async {
    await _storage.write(key: _keyGithubToken, value: token.trim());
  }

  Future<String?> getGithubToken() async {
    return _storage.read(key: _keyGithubToken);
  }

  Future<void> saveGithubUsername(String username) async {
    await _storage.write(key: _keyGithubUsername, value: username.trim());
  }

  Future<String?> getGithubUsername() async {
    return _storage.read(key: _keyGithubUsername);
  }

  Future<bool> hasGithubToken() async {
    final token = await getGithubToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> clearGithubCredentials() async {
    await _storage.delete(key: _keyGithubToken);
    await _storage.delete(key: _keyGithubUsername);
  }
}
