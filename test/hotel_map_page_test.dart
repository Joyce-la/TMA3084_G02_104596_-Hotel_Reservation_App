import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hotel_reservation_app/map/hotel_map_page.dart';
import 'package:material_ui/material_ui.dart';

const hotels = <Map<String, dynamic>>[
  {
    'name': 'Near Hotel',
    'location': 'Kota Samarahan',
    'latitude': 1.4605,
    'longitude': 110.4281,
  },
  {
    'name': 'Far Hotel',
    'location': 'Kuching',
    'latitude': 1.4606,
    'longitude': 110.4282,
  },
  {'name': 'No coordinates'},
];

Position position(double latitude, double longitude) => Position(
  longitude: longitude,
  latitude: latitude,
  timestamp: DateTime(2026, 12, 7),
  accuracy: 1,
  altitude: 0,
  altitudeAccuracy: 1,
  heading: 0,
  headingAccuracy: 1,
  speed: 0,
  speedAccuracy: 1,
);

Future<void> pumpMap(
  WidgetTester tester, {
  Stream<List<Map<String, dynamic>>>? hotelStream,
  Future<List<Map<String, dynamic>>> Function()? loadHotels,
  Future<bool> Function()? locationServiceEnabled,
  Future<LocationPermission> Function()? checkPermission,
  Future<LocationPermission> Function()? requestPermission,
  Future<Position> Function()? getPosition,
  Future<bool> Function()? openSettings,
  double Function(double, double, double, double)? calculateDistance,
}) async {
  tester.view.physicalSize = const Size(900, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      home: HotelMapPage(
        watchHotels: () => hotelStream ?? Stream.value(const []),
        loadHotels: loadHotels ?? (() async => hotels),
        locationServiceEnabled: locationServiceEnabled ?? (() async => true),
        checkLocationPermission:
            checkPermission ?? (() async => LocationPermission.whileInUse),
        requestLocationPermission:
            requestPermission ?? (() async => LocationPermission.whileInUse),
        getCurrentPosition:
            getPosition ?? (() async => position(1.4604, 110.4280)),
        openAppSettings: openSettings ?? (() async => true),
        calculateDistance: calculateDistance ?? ((_, _, _, _) => 25),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('renders map controls and locates FCSIT', (tester) async {
    await pumpMap(tester);

    expect(find.text('Hotel Location Map'), findsOneWidget);
    expect(find.byType(FlutterMap), findsOneWidget);
    for (final tooltip in [
      'Zoom in',
      'Zoom out',
      'Rotate left',
      'Rotate right',
      'Locate FCSIT',
      'Locate Me',
      'Find Nearest Hotel',
    ]) {
      expect(find.byTooltip(tooltip), findsOneWidget);
    }

    await tester.tap(find.byTooltip('Locate FCSIT'));
    await tester.pump();
    expect(find.text('FCSIT, Universiti Malaysia Sarawak'), findsOneWidget);

    await tester.tap(find.byTooltip('Zoom in'));
    await tester.pump();
    await tester.tap(find.byTooltip('Zoom out'));
    await tester.pump();
    await tester.tap(find.byTooltip('Rotate left'));
    await tester.pump();
    await tester.tap(find.byTooltip('Rotate right'));
    await tester.pump();
    await tester.tap(find.text('FCSIT').last);
    await tester.pump();
  });

  testWidgets('shows hotel markers and excludes hotels without coordinates', (
    tester,
  ) async {
    await pumpMap(tester, hotelStream: Stream.value(hotels));
    await tester.pump();

    expect(find.byIcon(Icons.location_on), findsNWidgets(2));
    expect(find.byType(MarkerLayer), findsNWidgets(2));
  });

  testWidgets('handles Firestore stream errors without markers', (
    tester,
  ) async {
    await pumpMap(tester, hotelStream: Stream.error(StateError('offline')));
    await tester.pump();
    expect(find.byIcon(Icons.location_on), findsNothing);
  });

  testWidgets('reports disabled location services', (tester) async {
    await pumpMap(tester, locationServiceEnabled: () async => false);
    await tester.tap(find.byTooltip('Locate Me'));
    await tester.pumpAndSettle();
    expect(
      find.text('Location services are disabled. Please enable GPS.'),
      findsOneWidget,
    );
    expect(find.byTooltip('Locate Me'), findsOneWidget);
  });

  testWidgets('requests permission and reports a denial', (tester) async {
    var requested = false;
    await pumpMap(
      tester,
      checkPermission: () async => LocationPermission.denied,
      requestPermission: () async {
        requested = true;
        return LocationPermission.denied;
      },
    );
    await tester.tap(find.byTooltip('Locate Me'));
    await tester.pumpAndSettle();
    expect(requested, isTrue);
    expect(
      find.text('Location permission denied. Please allow location access.'),
      findsOneWidget,
    );
  });

  testWidgets('opens settings for permanent denial', (tester) async {
    var openedSettings = false;
    await pumpMap(
      tester,
      checkPermission: () async => LocationPermission.deniedForever,
      openSettings: () async {
        openedSettings = true;
        return true;
      },
    );
    await tester.tap(find.byTooltip('Locate Me'));
    await tester.pumpAndSettle();
    expect(openedSettings, isTrue);
    expect(find.textContaining('permanently denied'), findsOneWidget);
  });

  testWidgets('shows current location marker after successful GPS lookup', (
    tester,
  ) async {
    await pumpMap(tester, getPosition: () async => position(1.5, 110.5));
    await tester.tap(find.byTooltip('Locate Me'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.my_location), findsNWidgets(2));
    expect(find.text('Your current location has been found.'), findsOneWidget);
  });

  testWidgets('reports GPS errors and resets the loading state', (
    tester,
  ) async {
    await pumpMap(
      tester,
      getPosition: () async => throw StateError('GPS failure'),
    );
    await tester.tap(find.byTooltip('Locate Me'));
    await tester.pumpAndSettle();
    expect(
      find.text('Unable to retrieve your location. Please try again.'),
      findsOneWidget,
    );
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('finds nearest valid hotel and handles empty hotel lists', (
    tester,
  ) async {
    var loads = 0;
    await pumpMap(
      tester,
      loadHotels: () async {
        loads++;
        return hotels;
      },
    );
    await tester.tap(find.byTooltip('Locate Me'));
    await tester.pumpAndSettle();
    ScaffoldMessenger.of(tester.element(find.byType(HotelMapPage)))
        .hideCurrentSnackBar();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Find Nearest Hotel'));
    await tester.pumpAndSettle();
    expect(loads, 1);
    expect(find.byType(SnackBar), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await pumpMap(
      tester,
      loadHotels: () async => [
        {'name': 'Invalid'},
      ],
    );
    await tester.tap(find.byTooltip('Locate Me'));
    await tester.pumpAndSettle();
    ScaffoldMessenger.of(tester.element(find.byType(HotelMapPage)))
        .hideCurrentSnackBar();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Find Nearest Hotel'));
    await tester.pumpAndSettle();
    expect(
      find.text('No hotels with valid coordinates were found.'),
      findsOneWidget,
    );
  });

  testWidgets('reports errors while finding a nearest hotel', (tester) async {
    var attemptedLoad = false;
    await pumpMap(
      tester,
      loadHotels: () async {
        attemptedLoad = true;
        throw StateError('Firestore failure');
      },
    );
    await tester.tap(find.byTooltip('Locate Me'));
    await tester.pumpAndSettle();
    ScaffoldMessenger.of(tester.element(find.byType(HotelMapPage)))
        .hideCurrentSnackBar();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Find Nearest Hotel'));
    await tester.pumpAndSettle();
    expect(attemptedLoad, isTrue);
  });

  testWidgets('stops nearest-hotel lookup when location cannot be found', (
    tester,
  ) async {
    await pumpMap(tester, locationServiceEnabled: () async => false);
    await tester.tap(find.byTooltip('Find Nearest Hotel'));
    await tester.pumpAndSettle();
    expect(
      find.text('Location services are disabled. Please enable GPS.'),
      findsOneWidget,
    );
    expect(find.textContaining('Nearest hotel:'), findsNothing);
  });

  testWidgets('ignores repeated locate taps while a request is pending', (
    tester,
  ) async {
    final positionCompleter = Completer<Position>();
    await pumpMap(tester, getPosition: () => positionCompleter.future);
    await tester.tap(find.byTooltip('Locate Me'));
    await tester.pump();
    await tester.tap(find.byTooltip('Locate Me'));
    await tester.pump();
    positionCompleter.complete(position(1.5, 110.5));
    await tester.pumpAndSettle();
    expect(find.text('Your current location has been found.'), findsOneWidget);
  });
}
