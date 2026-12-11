import 'dart:convert';
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import 'push.dart';
import 'demo.dart';
import 'credentials.dart';

typedef Json = Map<String, dynamic>;

class ApiException implements Exception {
  final String message;
  final int status;
  ApiException(this.message, [this.status = 0]);
  @override
  String toString() => message;
}

class Api extends ChangeNotifier {
  static const productionBaseUrl =
      'https://skillconnectbackend-production-ad02a376.up.railway.app/api/';
  static const demoAvailable = bool.fromEnvironment(
    'DEMO_AVAILABLE',
    defaultValue: !kReleaseMode,
  );
  static const verifyApiOnStartup = bool.fromEnvironment(
    'VERIFY_API_ON_STARTUP',
    defaultValue: kReleaseMode,
  );
  late final PushService push = PushService(this);
  static String baseUrlForBuild({
    required bool release,
    required String configured,
  }) {
    if (release) return productionBaseUrl;
    if (configured.isNotEmpty) {
      return configured.endsWith('/') ? configured : '$configured/';
    }
    return 'http://localhost:8000/api/';
  }

  static final String baseUrl = baseUrlForBuild(
    release: kReleaseMode,
    configured: const String.fromEnvironment('API_URL'),
  );
  static String serverUrlForBuild({
    required bool release,
    required String savedUrl,
  }) => release ? productionBaseUrl : savedUrl;
  final http.Client client;
  String _serverUrl = baseUrl;
  String get serverUrl =>
      serverUrlForBuild(release: kReleaseMode, savedUrl: _serverUrl);
  set serverUrl(String value) => _serverUrl = value;
  final FlutterSecureStorage storage;
  String? _access;
  String? _refresh;
  Future<void>? _refreshing;
  Json? user;
  bool ready = false;
  bool connecting = false;
  String? startupError;
  bool demoMode = false;
  int demoGeneration = 0;
  String themeModePreference = 'system';
  DemoStore? _demo;
  bool get signedIn => user != null;
  bool get isProfessional => user?['role'] == 'professional';
  SavedLogins get savedLogins => SavedLogins(storage, serverUrl);

  static Duration _connectionTimeout(String url) => const Duration(seconds: 30);

  Api({http.Client? client, FlutterSecureStorage? storage})
    : client = client ?? http.Client(),
      storage = storage ?? const FlutterSecureStorage();

  Uri uri(String path, [Json? query]) {
    if (serverUrl.isEmpty) {
      throw ApiException('Set your server address in Server connection first.');
    }
    return Uri.parse('$serverUrl$path')
        .replace(queryParameters: query?.map((k, v) => MapEntry(k, '$v')));
  }

  Future<void> initialize() async {
    if (connecting) return;
    connecting = true;
    startupError = null;
    notifyListeners();
    try {
      final savedTheme = await storage.read(key: 'theme_mode');
      if (const {'system', 'light', 'dark'}.contains(savedTheme)) {
        themeModePreference = savedTheme!;
      }
      final savedServer = await storage.read(key: 'server_url');
      final managedUrl = await storage.read(key: 'managed_api_url');
      if (kReleaseMode) {
        serverUrl = baseUrl;
        if (managedUrl != baseUrl ||
            savedServer != null && savedServer != baseUrl) {
          await clearSession();
        }
        if (savedServer != null) await storage.delete(key: 'server_url');
        if (managedUrl != baseUrl) {
          await storage.write(key: 'managed_api_url', value: baseUrl);
        }
      } else {
        final needsNewServer =
            const bool.fromEnvironment('RESET_SAVED_SERVER') &&
            managedUrl != baseUrl;
        final needsHostedServer =
            !const bool.fromEnvironment('ALLOW_HTTP') &&
            Uri.parse(baseUrl).scheme == 'https' &&
            Uri.tryParse(savedServer ?? '')?.scheme == 'http';
        serverUrl = needsHostedServer || needsNewServer
            ? baseUrl
            : savedServer ?? baseUrl;
        if (needsHostedServer || needsNewServer) {
          await clearSession();
          if (serverUrl.isEmpty) {
            await storage.delete(key: 'server_url');
          } else {
            await storage.write(key: 'server_url', value: serverUrl);
          }
        }
        if (needsNewServer) {
          await storage.write(key: 'managed_api_url', value: baseUrl);
        }
      }
      final savedDemo = demoAvailable
          ? await storage.read(key: 'demo_enabled')
          : 'false';
      if (savedDemo == 'true' ||
          savedDemo == null && const bool.fromEnvironment('DEMO_MODE')) {
        await startDemo();
        return;
      }
      if (verifyApiOnStartup) await verifyConnection();
      await push.initialize();
      _access = await storage.read(key: 'access');
      _refresh = await storage.read(key: 'refresh');
      if (_access != null) {
        user = await get('me/');
        await push.restoreForUser();
      }
    } catch (e) {
      startupError = e is ApiException && e.status == 401
          ? 'Your session expired. Please sign in again.'
          : e is ApiException
          ? e.message
          : 'Could not connect to SkillConnect. Check your internet connection and try again.';
      if (e is ApiException && e.status == 401) await clearSession();
    } finally {
      connecting = false;
      ready = true;
      notifyListeners();
    }
  }

  Future<void> setThemeMode(String mode) async {
    if (!const {'system', 'light', 'dark'}.contains(mode)) return;
    themeModePreference = mode;
    notifyListeners();
    await storage.write(key: 'theme_mode', value: mode);
  }

  Future<void> verifyConnection() async {
    final health = await get('health/');
    if (health is! Map || health['service'] != 'SkillConnect') {
      throw ApiException('The server returned an unexpected response.');
    }
  }

  dynamic decode(http.Response response) {
    dynamic value;
    try {
      value = response.body.isEmpty ? null : jsonDecode(response.body);
    } catch (_) {
      throw ApiException(
        'The server returned an unexpected response.',
        response.statusCode,
      );
    }
    if (response.statusCode >= 400) {
      String describe(dynamic v) {
        if (v is Map) {
          return v.entries
              .map(
                (e) =>
                    '${e.key == 'detail' || e.key == 'non_field_errors' ? '' : '${e.key}: '}${describe(e.value)}',
              )
              .join('\n');
        }
        if (v is List) return v.map(describe).join(' ');
        return '$v';
      }

      throw ApiException(describe(value), response.statusCode);
    }
    return value;
  }

  Future<void> refreshSession() async {
    if (_refresh == null) throw ApiException('Please sign in again.', 401);
    try {
      final response = await client
          .post(
            uri('auth/refresh/'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'refresh': _refresh}),
          )
          .timeout(_connectionTimeout(serverUrl));
      final data = decode(response) as Json;
      _access = data['access'];
      _refresh = data['refresh'] ?? _refresh;
      await saveTokens();
    } on TimeoutException {
      throw ApiException('Connection timed out. Please try again.');
    } on ApiException catch (e) {
      if (e.status == 401) await clearSession();
      rethrow;
    } catch (_) {
      throw ApiException(
        'Cannot reach SkillConnect. Check your internet connection and try again.',
      );
    }
  }

  Future<dynamic> request(
    String method,
    String path, {
    Json? body,
    Json? query,
    bool retry = true,
  }) async {
    if (demoMode) {
      try {
        final result = _demo!.handle(method, path, body: body, query: query);
        if (user != null && _demo!.userId == null) {
          user = null;
          notifyListeners();
        }
        return result;
      } finally {
        // Attempts and read receipts also change local state.
        await storage.write(
          key: 'demo_state_v1',
          value: jsonEncode(_demo!.state),
        );
      }
    }
    final req = http.Request(method, uri(path, query));
    req.headers['Content-Type'] = 'application/json';
    if (_access != null) req.headers['Authorization'] = 'Bearer $_access';
    if (body != null) req.body = jsonEncode(body);
    http.Response response;
    try {
      response = await client
          .send(req)
          .then(http.Response.fromStream)
          .timeout(_connectionTimeout(serverUrl));
    } on TimeoutException {
      throw ApiException('Connection timed out. Please try again.');
    } catch (_) {
      throw ApiException(
        'Cannot reach SkillConnect. Check your internet connection and try again.',
      );
    }
    if (response.statusCode == 401 && _refresh != null && retry) {
      _refreshing ??= refreshSession();
      try {
        await _refreshing;
      } finally {
        _refreshing = null;
      }
      return request(method, path, body: body, query: query, retry: false);
    }
    return decode(response);
  }

  Future<dynamic> get(String path, {Json? query}) =>
      request('GET', path, query: query);
  Future<dynamic> post(String path, Json body) =>
      request('POST', path, body: body);
  Future<dynamic> patch(String path, Json body) =>
      request('PATCH', path, body: body);
  Future<dynamic> delete(String path) => request('DELETE', path);

  Future<List<Json>> list(String path, {Json? query}) async {
    final rows = <Json>[];
    var page = int.tryParse('${query?['page'] ?? 1}') ?? 1;
    while (true) {
      final value = await get(path, query: {...?query, 'page': page});
      final items = value is List ? value : value['results'] as List;
      rows.addAll(items.map((e) => Map<String, dynamic>.from(e)));
      if (value is List || value['next'] == null || items.isEmpty) return rows;
      // Build the next request from our own API address, never a response URL.
      page++;
    }
  }

  Future<void> login(String username, String password) async {
    if (demoMode) {
      user = await post('auth/login/', {
        'username': username,
        'password': password,
      });
      notifyListeners();
      return;
    }
    final data = await post('auth/login/', {
      'username': username,
      'password': password,
    });
    _access = data['access'];
    _refresh = data['refresh'];
    await saveTokens();
    user = await get('me/');
    await push.restoreForUser();
    notifyListeners();
  }

  Future<void> switchToSaved(SavedLogin account) async {
    final previousRefresh = _refresh;
    await login(account.identity, account.password);
    if (!demoMode && previousRefresh != null) {
      try {
        await post('auth/logout/', {'refresh': previousRefresh});
      } catch (_) {
        // The previous session expires even if revocation cannot reach the server.
      }
    }
  }

  Future<void> saveTokens() async {
    await storage.write(key: 'access', value: _access);
    await storage.write(key: 'refresh', value: _refresh);
  }

  void updateUser(Json value) {
    user = value;
    notifyListeners();
  }

  Future<void> changeServer(String value) async {
    if (!kDebugMode) {
      throw ApiException('Server settings are unavailable in this build.');
    }
    var url = value.trim();
    if (!url.endsWith('/')) url += '/';
    final parsed = Uri.tryParse(url);
    if (parsed == null ||
        !['http', 'https'].contains(parsed.scheme) ||
        parsed.host.isEmpty ||
        parsed.userInfo.isNotEmpty ||
        parsed.hasQuery ||
        parsed.hasFragment ||
        !parsed.path.endsWith('/api/')) {
      throw ApiException(
        'Enter a server URL ending in /api/, for example https://api.example.com/api/.',
      );
    }
    if (parsed.scheme == 'http' &&
        !const bool.fromEnvironment('ALLOW_HTTP', defaultValue: false)) {
      throw ApiException('This build requires an HTTPS server.');
    }
    try {
      final response = await client
          .get(parsed.resolve('health/'))
          .timeout(_connectionTimeout(url));
      final data = decode(response);
      if (data is! Map || data['service'] != 'SkillConnect') {
        throw ApiException('This address is not a SkillConnect server.');
      }
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        'Could not connect. Check the address and make sure the server is running.',
      );
    }
    if (demoMode) await stopDemo();
    await push.unregister();
    await clearSession();
    serverUrl = url;
    await storage.write(key: 'server_url', value: serverUrl);
    startupError = null;
    notifyListeners();
  }

  Future<void> clearSession() async {
    if (demoMode) {
      _demo!.userId = null;
      user = null;
      await storage.write(
        key: 'demo_state_v1',
        value: jsonEncode(_demo!.state),
      );
      notifyListeners();
      return;
    }
    _access = null;
    _refresh = null;
    user = null;
    await storage.delete(key: 'access');
    await storage.delete(key: 'refresh');
    notifyListeners();
  }

  Future<void> logout() async {
    if (demoMode) return clearSession();
    try {
      await push.unregister();
      if (_refresh != null) await post('auth/logout/', {'refresh': _refresh});
    } finally {
      await clearSession();
    }
  }

  Future<dynamic> uploadPortfolio(
    Json fields, {
    Uint8List? bytes,
    String? filename,
    int? projectId,
  }) async {
    if (demoMode) {
      final fieldsWithImage = {
        ...fields,
        if (bytes != null)
          'image': 'data:image/jpeg;base64,${base64Encode(bytes)}',
      };
      return projectId == null
          ? post('portfolio/', fieldsWithImage)
          : patch('portfolio/$projectId/', fieldsWithImage);
    }
    if (_refresh != null) await refreshSession();
    final req = http.MultipartRequest(
      projectId == null ? 'POST' : 'PATCH',
      uri(projectId == null ? 'portfolio/' : 'portfolio/$projectId/'),
    );
    req.headers['Authorization'] = 'Bearer $_access';
    req.fields.addAll(fields.map((k, v) => MapEntry(k, '$v')));
    if (bytes != null) {
      req.files.add(
        http.MultipartFile.fromBytes('image', bytes, filename: filename),
      );
    }
    try {
      return decode(
        await client
            .send(req)
            .then(http.Response.fromStream)
            .timeout(_connectionTimeout(serverUrl)),
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        'Portfolio upload failed. Check your connection and try again.',
      );
    }
  }

  Future<void> startDemo() async {
    if (!demoAvailable) {
      throw ApiException('This build uses the live SkillConnect server.');
    }
    if (demoMode) return;
    final saved = await storage.read(key: 'demo_state_v1');
    _demo = saved == null
        ? DemoStore.fresh()
        : DemoStore(Map<String, dynamic>.from(jsonDecode(saved)));
    demoMode = true;
    demoGeneration++;
    user = _demo!.userId == null ? null : _demo!.publicUser(_demo!.account());
    startupError = null;
    await storage.write(key: 'demo_enabled', value: 'true');
    await storage.write(key: 'demo_state_v1', value: jsonEncode(_demo!.state));
    notifyListeners();
  }

  Future<void> switchDemoRole(String role) async {
    if (!demoMode) return;
    _demo!.userId = role == 'professional' ? 2 : 1;
    demoGeneration++;
    user = _demo!.publicUser(_demo!.account());
    await storage.write(key: 'demo_state_v1', value: jsonEncode(_demo!.state));
    notifyListeners();
  }

  Future<void> resetDemo() async {
    if (!demoMode) return;
    _demo = DemoStore.fresh();
    demoGeneration++;
    user = _demo!.publicUser(_demo!.account());
    await storage.write(key: 'demo_state_v1', value: jsonEncode(_demo!.state));
    notifyListeners();
  }

  Future<void> stopDemo() async {
    demoMode = false;
    user = null;
    _access = null;
    _refresh = null;
    await storage.write(key: 'demo_enabled', value: 'false');
    await push.initialize();
    notifyListeners();
  }
}
