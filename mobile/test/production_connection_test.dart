import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/api.dart';
import 'package:mobile/main.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('release URL ignores build and saved server overrides', () {
    expect(
      Api.baseUrlForBuild(
        release: true,
        configured: 'https://old.example.com/api/',
      ),
      Api.productionBaseUrl,
    );
    expect(
      Api.serverUrlForBuild(
        release: true,
        savedUrl: 'http://192.168.1.10:8000/api/',
      ),
      Api.productionBaseUrl,
    );
  });

  test(
    'registration, login, discovery and bookings use one API host',
    () async {
      final requests = <Uri>[];
      final api = Api(
        client: MockClient((request) async {
          requests.add(request.url);
          if (request.url.path.endsWith('/auth/login/')) {
            return http.Response('{"access":"token","refresh":"refresh"}', 200);
          }
          if (request.url.path.endsWith('/me/')) {
            return http.Response('{"id":1,"role":"customer"}', 200);
          }
          return http.Response('{}', 200);
        }),
      );
      await api.post('auth/register/', {'username': 'tester'});
      await api.login('tester', 'password');
      await api.get('categories/');
      await api.get('professionals/');
      await api.post('bookings/', {'professional': 1});

      expect(requests.map((uri) => uri.origin).toSet(), {
        Uri.parse(api.serverUrl).origin,
      });
      expect(requests.every((uri) => uri.path.startsWith('/api/')), isTrue);
      expect(requests.map((uri) => uri.path), contains('/api/bookings/'));
    },
  );

  testWidgets('a stalled request times out with a useful error', (
    tester,
  ) async {
    final pending = Completer<http.Response>();
    final api = Api(client: MockClient((_) => pending.future));
    final check = expectLater(
      api.get('categories/'),
      throwsA(
        isA<ApiException>().having(
          (error) => error.message,
          'message',
          contains('timed out'),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 31));
    await check;
  });

  testWidgets('startup error offers retry and recovers', (tester) async {
    if (!Api.verifyApiOnStartup) return;
    var healthCalls = 0;
    final api = Api(
      client: MockClient((request) async {
        if (request.url.path.endsWith('/health/')) {
          healthCalls++;
          return http.Response(
            healthCalls == 1
                ? '{"detail":"Temporarily unavailable."}'
                : jsonEncode({'service': 'SkillConnect', 'status': 'ok'}),
            healthCalls == 1 ? 503 : 200,
          );
        }
        return http.Response('{}', 200);
      }),
    );
    await api.initialize();
    expect(api.ready, isTrue);
    expect(api.startupError, contains('Temporarily unavailable'));

    await tester.pumpWidget(SkillConnectApp(api: api));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Try again'));
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(healthCalls, 2);
    expect(api.startupError, isNull);
    expect(find.text('Try again'), findsNothing);
  });
}
