import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_destination_card_app/main.dart' as app;

class Device {
  final Size size;
  final int expectedColumns;
  const Device(this.size, this.expectedColumns);
}

const devices = <String, Device>{
  'Galaxy Fold (folded)': Device(Size(280, 653), 1),
  'iPhone SE': Device(Size(375, 667), 1),
  'iPhone 15': Device(Size(393, 852), 1),
  'Pixel 7': Device(Size(412, 915), 1),
  'iPhone SE landscape': Device(Size(667, 375), 2),
  'iPhone 15 landscape': Device(Size(852, 393), 2),
  'iPad mini': Device(Size(744, 1133), 2),
  'iPad 11in portrait': Device(Size(834, 1194), 2),
  'iPad 11in landscape': Device(Size(1194, 834), 3),
  'iPad Pro 12.9in portrait': Device(Size(1024, 1366), 3),
  'Laptop': Device(Size(1280, 800), 3),
  'Desktop FHD': Device(Size(1920, 1080), 3),
};

int columnsShown(WidgetTester tester) {
  final cards = find.byType(app.DestinationCard);
  final firstTop = tester.getTopLeft(cards.first).dy;
  var count = 0;
  for (var i = 0; i < cards.evaluate().length; i++) {
    if ((tester.getTopLeft(cards.at(i)).dy - firstTop).abs() < 1) count++;
  }
  return count;
}

Future<void> setScreen(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
}

void main() {
  setUpAll(() => HttpOverrides.global = _MockHttpOverrides());

  for (final entry in devices.entries) {
    testWidgets('${entry.key}: no overflow and correct column count',
        (tester) async {
      await setScreen(tester, entry.value.size);
      app.main();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.byType(app.DestinationCard), findsWidgets);
      expect(columnsShown(tester), entry.value.expectedColumns);
    });
  }

  testWidgets('rotating a phone changes the column count', (tester) async {
    await setScreen(tester, const Size(393, 852));
    app.main();
    await tester.pump();
    expect(columnsShown(tester), 1);

    tester.view.physicalSize = const Size(852, 393);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(columnsShown(tester), 2);
  });

  testWidgets('large text scale does not overflow on a small phone',
      (tester) async {
    await setScreen(tester, const Size(375, 667));
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    app.main();
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping favorite toggles icon and tapping Book shows SnackBar',
      (tester) async {
    await setScreen(tester, const Size(412, 915));
    app.main();
    await tester.pump();

    expect(find.byIcon(Icons.favorite_border), findsWidgets);
    await tester.tap(find.byIcon(Icons.favorite_border).first);
    await tester.pump();
    expect(find.byIcon(Icons.favorite), findsOneWidget);

        final bookButton = find.widgetWithText(FilledButton, 'Book').first;
    await tester.ensureVisible(bookButton);
    await tester.tap(bookButton);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Booking Taj Mahal...'), findsOneWidget);

  });
}

class _MockHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _MockHttpClient();
}

class _MockHttpClient implements HttpClient {
  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _MockHttpClientRequest();

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _MockHttpClientRequest implements HttpClientRequest {
  @override
  HttpHeaders get headers => _MockHttpHeaders();

  @override
  Future<HttpClientResponse> close() async => _MockHttpClientResponse();

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _MockHttpHeaders implements HttpHeaders {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _MockHttpClientResponse extends Stream<List<int>>
    implements HttpClientResponse {
  static final _transparentPng = <int>[
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
    0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
    0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
    0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
    0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
    0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
  ];

  @override
  int get statusCode => 200;

  @override
  int get contentLength => _transparentPng.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(void Function(List<int> event)? onData,
      {Function? onError, void Function()? onDone, bool? cancelOnError}) {
    return Stream<List<int>>.fromIterable([_transparentPng]).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}
