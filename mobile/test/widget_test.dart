import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/api.dart';
import 'package:mobile/main.dart';
import 'package:mobile/screens/account.dart';
import 'package:mobile/screens/activity.dart';
import 'package:mobile/screens/discover.dart';
import 'package:mobile/ui.dart';
import 'package:latlong2/latlong.dart';

const profile = <String, dynamic>{
  'id': 1,
  'business_name': 'Rahim Electrical Works',
  'name': 'Rahim Uddin',
  'phone': '+8801700000000',
  'bio': 'Reliable electrical care for your home.',
  'skills': 'Wiring, lighting',
  'experience_years': 8,
  'available': true,
  'verified': true,
  'starting_price': '450.00',
  'rating': 4.8,
  'review_count': 12,
  'categories': [
    {'id': 1, 'name': 'Electrician', 'icon': 'bolt'},
  ],
  'areas': [
    {'id': 1, 'name': 'Mirpur', 'latitude': 23.82, 'longitude': 90.36},
  ],
  'portfolio': [],
  'latitude': null,
  'longitude': null,
  'promoted': false,
};

const customerUser = <String, dynamic>{
  'id': 1,
  'username': 'nadia',
  'first_name': 'Nadia',
  'last_name': 'Rahman',
  'role': 'customer',
  'is_staff': false,
  'email': 'n@example.com',
};

Future<void> enterCustomerApp(WidgetTester tester) async {
  if (find.text('Get started').evaluate().isEmpty) {
    expect(find.text('Discover'), findsOneWidget);
    return;
  }
  await tester.ensureVisible(find.text('Get started'));
  await tester.tap(find.text('Get started'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('I need a service'));
  await tester.tap(find.text('I need a service'));
  await tester.pumpAndSettle();
}

Api testApi({
  bool error = false,
  bool Function()? unavailable,
  void Function(http.Request)? inspect,
}) => Api(
  client: MockClient((request) async {
    inspect?.call(request);
    if (error || unavailable?.call() == true) {
      return http.Response(jsonEncode({'detail': 'Server unavailable'}), 503);
    }
    final path = request.url.path;
    final dynamic body = switch (path) {
      '/api/categories/' => profile['categories'],
      '/api/areas/' => profile['areas'],
      '/api/professionals/' => {
        'count': 1,
        'results': [profile],
        'next': null,
        'previous': null,
      },
      '/api/professionals/1/' => profile,
      '/api/professionals/1/reviews/' => {'results': [], 'count': 0},
      '/api/auth/login/' => {
        'access': 'access-value',
        'refresh': 'refresh-value',
      },
      '/api/auth/refresh/' => {
        'access': 'new-access',
        'refresh': 'new-refresh',
      },
      '/api/me/' => {
        'id': 1,
        'username': 'nadia',
        'first_name': 'Nadia',
        'last_name': 'Rahman',
        'role': 'customer',
        'is_staff': false,
        'email': 'n@example.com',
      },
      '/api/bookings/' => {'id': 1},
      _ => {'detail': 'OK'},
    };
    return http.Response(
      jsonEncode(body),
      200,
      headers: {'content-type': 'application/json'},
    );
  }),
);

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));
  testWidgets('Signed-out app opens cover and separate role sign-in paths', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final api = testApi()..ready = true;
    await tester.pumpWidget(SkillConnectApp(api: api));
    await tester.pumpAndSettle();
    expect(find.text('The right help,\nright around you.'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
    expect(find.text('Discover'), findsNothing);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.text('I need a service'), findsOneWidget);
    expect(find.text('I offer services'), findsOneWidget);
    await tester.tap(find.text('I need a service'));
    await tester.pumpAndSettle();
    expect(find.text('Customer sign in'), findsOneWidget);
    expect(find.text('Customer account'), findsOneWidget);
    await tester.ensureVisible(find.text('New here? Create an account'));
    await tester.tap(find.text('New here? Create an account'));
    await tester.pumpAndSettle();
    expect(find.text('Create customer account'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Full name'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Email address'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Phone number'), findsOneWidget);
    expect(find.text('Find services'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Welcome and discovery fit a 320 px phone', (tester) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final api = testApi()..ready = true;
    await tester.pumpWidget(SkillConnectApp(api: api));
    await tester.pumpAndSettle();
    expect(find.text('Get started'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Get started'));
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.text('I offer services'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    final signedInApi = testApi()
      ..ready = true
      ..user = customerUser;
    await tester.pumpWidget(SkillConnectApp(api: signedInApi));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Discovery filters and profile card fit a 320 px phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final searches = <String?>[];
    final api =
        testApi(
            inspect: (request) {
              if (request.url.path == '/api/professionals/') {
                searches.add(request.url.queryParameters['q']);
              }
            },
          )
          ..ready = true
          ..user = customerUser;
    await tester.pumpWidget(SkillConnectApp(api: api));
    await tester.pumpAndSettle();
    final search = find.widgetWithText(TextField, 'Search services');
    await tester.ensureVisible(search);
    await tester.enterText(search, 'Electrician');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(searches.last, 'Electrician');
    await tester.ensureVisible(find.text('More filters'));
    await tester.tap(find.text('More filters'));
    await tester.pumpAndSettle();
    expect(find.text('Sort by'), findsOneWidget);
    expect(find.text('Service area'), findsOneWidget);
    await tester.ensureVisible(find.text('Any rating'));
    await tester.tap(find.text('Any rating'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('4+ stars').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Clear filters'));
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('Any rating'), findsOneWidget);
    expect(searches.last, isNull);
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Rahim Electrical Works'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
  testWidgets('Discovery map fits an area and two company pins on a phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final companies = [
      {...profile, 'latitude': 23.84, 'longitude': 90.37, 'distance_km': 2.4},
      {
        ...profile,
        'id': 2,
        'business_name': 'Dhaka Home Care',
        'latitude': 23.88,
        'longitude': 90.39,
        'distance_km': 7.2,
      },
    ];
    String? opened;
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme(),
        home: Scaffold(
          body: SizedBox(
            height: 390,
            child: ProfessionalMap(
              profiles: companies,
              areaCenter: const LatLng(23.82, 90.36),
              areaName: 'Mirpur',
              offline: true,
              onTap: (company) => opened = company['business_name'] as String,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final map = tester.widget<FlutterMap>(find.byType(FlutterMap));
    expect(map.options.initialCameraFit, isNotNull);
    expect(find.byType(PolylineLayer), findsOneWidget);
    expect(find.text('Area centre'), findsOneWidget);
    expect(find.text('2.4 km'), findsOneWidget);
    expect(find.text('7.2 km'), findsOneWidget);
    await tester.tap(
      find.byTooltip('Rahim Electrical Works, 2.4 km from Mirpur centre'),
    );
    expect(opened, 'Rahim Electrical Works');
    expect(tester.takeException(), isNull);
  });
  testWidgets('A saved customer session opens discovery directly', (
    tester,
  ) async {
    final api = testApi()
      ..ready = true
      ..user = customerUser;
    await tester.pumpWidget(SkillConnectApp(api: api));
    await tester.pumpAndSettle();
    expect(find.text('Get started'), findsNothing);
    expect(find.text('Discover'), findsOneWidget);
  });
  testWidgets('Customer sign-in from the cover opens discovery', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final api = testApi()..ready = true;
    await tester.pumpWidget(SkillConnectApp(api: api));
    await tester.pumpAndSettle();
    await enterCustomerApp(tester);
    expect(find.text('Customer sign in'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email or username'),
      'n@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'ExamplePassword42!',
    );
    await tester.ensureVisible(find.text('Sign in').last);
    await tester.tap(find.text('Sign in').last);
    await tester.pumpAndSettle();
    expect(find.text('Discover'), findsOneWidget);
    expect(find.text('Get started'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  for (final width in [360.0, 1000.0]) {
    testWidgets('Discovery and profile render at $width px', (tester) async {
      tester.view.physicalSize = Size(width, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final api = testApi()
        ..ready = true
        ..user = customerUser;
      await tester.pumpWidget(SkillConnectApp(api: api));
      await tester.pumpAndSettle();
      await enterCustomerApp(tester);
      if (width >= 800) {
        expect(find.byType(NavigationRail), findsOneWidget);
        expect(find.byType(NavigationBar), findsNothing);
      } else {
        expect(find.byType(NavigationBar), findsOneWidget);
      }
      expect(find.text('SkillConnect'), findsOneWidget);
      expect(find.text('A little help.\nRight around here.'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Rahim Electrical Works'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Rahim Electrical Works'));
      await tester.pumpAndSettle();
      expect(find.text('Book service'), findsOneWidget);
      expect(find.text('Request quote'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('Offline phone shows discovery layout and recovers on retry', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var unavailable = true;
    final api = testApi(unavailable: () => unavailable)
      ..ready = true
      ..user = customerUser;
    await tester.pumpWidget(SkillConnectApp(api: api));
    await tester.pumpAndSettle();
    await enterCustomerApp(tester);
    expect(find.text('Could not connect'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    expect(find.text('A little help.\nRight around here.'), findsOneWidget);
    expect(find.text('Find a service'), findsOneWidget);
    expect(find.text('Discover'), findsOneWidget);
    expect(tester.takeException(), isNull);
    unavailable = false;
    await tester.ensureVisible(find.text('Try again'));
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Could not connect'), findsNothing);
    expect(find.text('Rahim Electrical Works'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Login validates empty credentials', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme(),
        home: AuthScreen(api: testApi()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('This field is required.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('App follows the device dark appearance', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final api = testApi()
      ..ready = true
      ..user = customerUser;
    await tester.pumpWidget(SkillConnectApp(api: api));
    await tester.pumpAndSettle();
    await enterCustomerApp(tester);
    final context = tester.element(find.byType(Scaffold).first);
    expect(Theme.of(context).brightness, Brightness.dark);
    expect(Theme.of(context).scaffoldBackgroundColor, darkCanvas);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Appearance menu switches to dark mode and saves it', (
    tester,
  ) async {
    final api = testApi()
      ..ready = true
      ..user = customerUser;
    await tester.pumpWidget(SkillConnectApp(api: api));
    await tester.pumpAndSettle();
    await enterCustomerApp(tester);
    await tester.tap(find.byTooltip('Appearance'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark mode'));
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(Scaffold).first);
    expect(Theme.of(context).brightness, Brightness.dark);
    expect(await api.storage.read(key: 'theme_mode'), 'dark');
    expect(tester.takeException(), isNull);
  });
  testWidgets('Quote request sends selected service and area', (tester) async {
    http.Request? sent;
    final api = testApi(
      inspect: (req) {
        if (req.method == 'POST') sent = req;
      },
    );
    api.user = {'role': 'customer'};
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme(),
        home: ServiceRequestScreen(api: api, profile: profile, isQuote: true),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField),
      'Repair the kitchen lights',
    );
    await tester.tap(find.text('Send quote request'));
    await tester.pumpAndSettle();
    expect(sent?.url.path, '/api/quotes/');
    final body = jsonDecode(sent!.body);
    expect(body['professional'], 1);
    expect(body['category'], 1);
    expect(body['area'], 1);
    expect(body['details'], 'Repair the kitchen lights');
  });
  test('JWT refresh retries requests and persists rotated tokens', () async {
    FlutterSecureStorage.setMockInitialValues({
      'access': 'expired',
      'refresh': 'original',
    });
    final api = Api(
      client: MockClient((req) async {
        if (req.url.path == '/api/auth/refresh/') {
          return http.Response(
            jsonEncode({'access': 'renewed', 'refresh': 'rotated'}),
            200,
          );
        }
        if (req.headers['Authorization'] == 'Bearer expired') {
          return http.Response('{"detail":"Expired"}', 401);
        }
        return http.Response('{"id":1,"role":"customer"}', 200);
      }),
    );
    await api.initialize();
    expect(api.user?['id'], 1);
    expect(await api.storage.read(key: 'refresh'), 'rotated');
    expect(api.ready, isTrue);
  });
}
