import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class ServerConfig {
  final String baseUrl;
  final String apiToken;
  final String cfClientId;
  final String cfClientSecret;

  const ServerConfig({
    required this.baseUrl,
    required this.apiToken,
    this.cfClientId = '',
    this.cfClientSecret = '',
  });

  bool get isConfigured => baseUrl.isNotEmpty && apiToken.isNotEmpty;
}

class ServerApi {
  static const _storage = FlutterSecureStorage();
  static const _kUrl = 'server_base_url';
  static const _kToken = 'server_api_token';
  static const _kCfId = 'cf_access_client_id';
  static const _kCfSecret = 'cf_access_client_secret';

  static const _defaultUrl = 'https://node.itkoplak.my.id';
  static const _defaultToken = 'a6dfbdf7d1d2c97b76b3ad7121999788';

  static Future<ServerConfig> loadConfig() async {
    final savedUrl = await _storage.read(key: _kUrl);
    final savedToken = await _storage.read(key: _kToken);
    return ServerConfig(
      baseUrl: (savedUrl == null || savedUrl.isEmpty) ? _defaultUrl : savedUrl,
      apiToken: (savedToken == null || savedToken.isEmpty) ? _defaultToken : savedToken,
      cfClientId: (await _storage.read(key: _kCfId)) ?? '',
      cfClientSecret: (await _storage.read(key: _kCfSecret)) ?? '',
    );
  }

  static Future<void> saveConfig(ServerConfig config) async {
    final cleanUrl = config.baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    await _storage.write(key: _kUrl, value: cleanUrl);
    await _storage.write(key: _kToken, value: config.apiToken.trim());
    await _storage.write(key: _kCfId, value: config.cfClientId.trim());
    await _storage.write(key: _kCfSecret, value: config.cfClientSecret.trim());
  }

  static Future<Map<String, String>> _headers(ServerConfig cfg) async {
    final headers = <String, String>{
      'Authorization': 'Bearer ${cfg.apiToken}',
      'Content-Type': 'application/json',
    };
    if (cfg.cfClientId.isNotEmpty && cfg.cfClientSecret.isNotEmpty) {
      headers['CF-Access-Client-Id'] = cfg.cfClientId;
      headers['CF-Access-Client-Secret'] = cfg.cfClientSecret;
    }
    return headers;
  }

  static Future<Map<String, dynamic>> getJson(String path) async {
    final cfg = await loadConfig();
    if (!cfg.isConfigured) {
      throw Exception('Server belum dikonfigurasi. Buka tab Setelan.');
    }
    final res = await http
        .get(Uri.parse('${cfg.baseUrl}$path'), headers: await _headers(cfg))
        .timeout(const Duration(seconds: 10));
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }
    throw Exception('HTTP ${res.statusCode}: ${res.body}');
  }

  static Future<Map<String, dynamic>> postJson(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final cfg = await loadConfig();
    if (!cfg.isConfigured) {
      throw Exception('Server belum dikonfigurasi. Buka tab Tunnel.');
    }
    final res = await http
        .post(
          Uri.parse('${cfg.baseUrl}$path'),
          headers: await _headers(cfg),
          body: body != null ? jsonEncode(body) : null,
        )
        .timeout(const Duration(seconds: 35));
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }
    throw Exception('HTTP ${res.statusCode}: ${res.body}');
  }

  static Future<Map<String, dynamic>> getHealth() => getJson('/api/health');
  static Future<Map<String, dynamic>> getTasks({String sort = 'cpu'}) =>
      getJson('/api/tasks?sort=$sort');
  static Future<Map<String, dynamic>> killTask(int pid) =>
      postJson('/api/tasks/$pid/kill');
  static Future<Map<String, dynamic>> getProjects() => getJson('/api/projects');
  static Future<Map<String, dynamic>> projectAction(String name, String action) =>
      postJson('/api/projects/$name/$action');
  static Future<Map<String, dynamic>> getProjectLogs(String name) =>
      getJson('/api/projects/$name/logs');
  static Future<Map<String, dynamic>> addProject({
    required String name,
    String repoUrl = '',
    String startCmd = 'node index.js',
    String port = '',
  }) =>
      postJson('/api/projects/add', body: {
        'name': name,
        'repoUrl': repoUrl,
        'startCmd': startCmd,
        'port': port,
      });
  static Future<Map<String, dynamic>> pullProject(String name) =>
      postJson('/api/projects/$name/pull');
  static Future<Map<String, dynamic>> getProjectEnv(String name) =>
      getJson('/api/projects/$name/env');
  static Future<Map<String, dynamic>> saveProjectEnv(String name, String content) =>
      postJson('/api/projects/$name/env', body: {'content': content});
  static Future<Map<String, dynamic>> getDatabases() =>
      getJson('/api/databases');
  static Future<Map<String, dynamic>> backupDatabase(String name) =>
      postJson('/api/databases/$name/backup');
  static Future<Map<String, dynamic>> createDatabase(String name) =>
      postJson('/api/databases/create', body: {'name': name});
  static Future<Map<String, dynamic>> dropDatabase(String name) =>
      postJson('/api/databases/$name/drop');
  static Future<Map<String, dynamic>> queryDatabase(String name, String sql) =>
      postJson('/api/databases/$name/query', body: {'sql': sql});
  static Future<Map<String, dynamic>> execTerminal(String command) =>
      postJson('/api/terminal/exec', body: {'command': command});
  static Future<Map<String, dynamic>> getSshStatus() =>
      getJson('/api/ssh/status');
  static Future<Map<String, dynamic>> toggleSsh() =>
      postJson('/api/ssh/toggle');
  static Future<Map<String, dynamic>> runSpeedtest() =>
      postJson('/api/speedtest');
}
