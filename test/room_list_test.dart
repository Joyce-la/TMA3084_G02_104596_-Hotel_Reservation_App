import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/room_list_page.dart';
import 'package:hotel_reservation_app/room_type.dart';

Future<void> pumpRooms(
  WidgetTester tester, {
  RoomPreference preferred = RoomPreference.family,
}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;

  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      home: RoomListPage(
        preferred: preferred,
        guests: 2,
        checkIn: '30 Nov 2026',
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Set<String> visibleRoomImages(WidgetTester tester) {
  return tester
      .widgetList<Image>(find.byType(Image))
      .map((image) => image.image)
      .map(assetNameFromProvider)
      .whereType<String>()
      .toSet();
}

String? assetNameFromProvider(ImageProvider<Object> provider) {
  while (provider is ResizeImage) {
    provider = provider.imageProvider;
  }

  return provider is AssetImage ? provider.assetName : null;
}

List<ExpansionPanel> panels(WidgetTester tester) {
  return tester
      .widget<ExpansionPanelList>(find.byType(ExpansionPanelList))
      .children;
}

void main() {
  testWidgets('preferred Family Room is expanded initially', (tester) async {
    await pumpRooms(tester);

    expect(panels(tester).map((panel) => panel.isExpanded), [
      false,
      false,
      true,
    ]);
  });

  testWidgets('tapping a collapsed header opens that panel', (tester) async {
    await pumpRooms(tester);

    await tester.tap(find.text('Single Room'));
    await tester.pumpAndSettle();

    expect(panels(tester).map((panel) => panel.isExpanded), [
      true,
      false,
      true,
    ]);
  });

  testWidgets('each expanded room shows only its two assigned photos', (
    tester,
  ) async {
    await pumpRooms(tester);
    await tester.pumpAndSettle();

    expect(visibleRoomImages(tester), {
      'assets/images/family_room_1.jpg',
      'assets/images/family_room_2.jpg',
    });
    expect(find.text('PREFERRED'), findsOneWidget);

    await tester.tap(find.text('Family Room'));
    await tester.pumpAndSettle();
    expect(visibleRoomImages(tester), isEmpty);

    await tester.tap(find.text('Single Room'));
    await tester.pumpAndSettle();
    expect(visibleRoomImages(tester), {
      'assets/images/single_room_1.jpg',
      'assets/images/single_room_2.jpg',
    });
    expect(find.text('PREFERRED'), findsOneWidget);

    await tester.tap(find.text('Single Room'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Double Room'));
    await tester.pumpAndSettle();
    expect(visibleRoomImages(tester), {
      'assets/images/double_room_1.jpg',
      'assets/images/double_room_2.jpg',
    });
    expect(find.text('PREFERRED'), findsOneWidget);
  });
}
