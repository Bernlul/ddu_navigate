import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ddu_navigate/main.dart';
import 'package:ddu_navigate/screens/destination_details_screen.dart';
import 'package:ddu_navigate/screens/navigation_screen.dart';
import 'package:ddu_navigate/screens/search_screen.dart';
import 'package:ddu_navigate/models/campus_models.dart';
import 'package:ddu_navigate/services/campus_data_service.dart';
import 'package:ddu_navigate/services/location_service.dart';
import 'package:ddu_navigate/services/ddu_osm_data.dart';
import 'package:ddu_navigate/widgets/location_permission_dialog.dart';
import 'package:latlong2/latlong.dart' hide Path;

void main() {
  testWidgets('DDU Navigate full onboarding to home flow test', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const DduNavigateApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Verify Onboarding Screen is visible
    expect(find.text('DDU Navigate'), findsWidgets);
    expect(find.text('Find Your Way Around Campus'), findsOneWidget);

    // Scroll to and tap 'Get Started'
    final getStartedFinder = find.text('Get Started');
    await tester.ensureVisible(getStartedFinder);
    await tester.tap(getStartedFinder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Dismiss permission prompt if open
    final exploreManuallyFinder = find.text('Explore Manually');
    if (exploreManuallyFinder.evaluate().isNotEmpty) {
      await tester.tap(exploreManuallyFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    // Verify Home Screen loaded
    expect(find.text('Campus Map'), findsWidgets);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  testWidgets('Bottom navigation tabs switch smoothly', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const DduNavigateApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Enter app through onboarding
    final getStartedFinder = find.text('Get Started');
    await tester.ensureVisible(getStartedFinder);
    await tester.tap(getStartedFinder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Dismiss permission prompt if open
    final exploreManuallyFinder = find.text('Explore Manually');
    if (exploreManuallyFinder.evaluate().isNotEmpty) {
      await tester.tap(exploreManuallyFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    // Switch to Saved tab
    await tester.tap(find.text('Saved'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Saved Places'), findsOneWidget);

    // Switch to Profile tab
    await tester.tap(find.text('Profile'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Student Profile & Settings'), findsOneWidget);
  });

  testWidgets('SearchScreen opens and filters campus buildings', (WidgetTester tester) async {
    final dataService = CampusDataService();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchScreen(dataService: dataService),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(TextField), findsOneWidget);

    // Enter search query
    await tester.enterText(find.byType(TextField), 'Library');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.textContaining('Library'), findsWidgets);
  });

  testWidgets('DestinationDetailsScreen displays info and starts navigation', (WidgetTester tester) async {
    final dataService = CampusDataService();
    final building = dataService.allBuildings.first;

    await tester.pumpWidget(
      MaterialApp(
        home: DestinationDetailsScreen(
          building: building,
          dataService: dataService,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(building.name), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);

    // Tap Start navigation button
    await tester.tap(find.text('Start'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Verify Navigation Screen opens
    expect(find.byType(NavigationScreen), findsOneWidget);
    expect(find.text('End Route'), findsOneWidget);
  });

  test('LocationService calculations: distance, bearing, and campus coordinates', () {
    final locService = LocationService();

    const p1 = LatLng(9.61915, 41.84022); // DDU Main Gate
    const p2 = LatLng(9.62182, 41.84275); // DDU Main Library

    final distance = locService.calculateDistanceMeters(p1, p2);
    expect(distance, greaterThan(200));
    expect(distance, lessThan(600));

    final walkMinutes = locService.calculateWalkingMinutes(p1, p2);
    expect(walkMinutes, greaterThanOrEqualTo(2));
    expect(walkMinutes, lessThanOrEqualTo(10));

    final bearing = locService.calculateBearing(p1, p2);
    expect(bearing, greaterThan(0));
    expect(bearing, lessThan(90)); // North-East direction
  });

  test('Campus Buildings have valid geographic coordinates at Dire Dawa University', () {
    final dataService = CampusDataService();
    expect(dataService.allBuildings.length, greaterThanOrEqualTo(10));

    for (final building in dataService.allBuildings) {
      // DDU is in Ethiopia: Lat ~ 9.61-9.63, Lng ~ 41.83-41.85
      expect(building.latitude, greaterThan(9.61));
      expect(building.latitude, lessThan(9.63));
      expect(building.longitude, greaterThan(41.83));
      expect(building.longitude, lessThan(41.85));
      expect(building.coordinates, isA<LatLng>());
    }
  });

  test('Official Campus Gates (Wana, Toni, Mermessa) are included in OpenStreetMap dataset', () {
    expect(DduOsmData.allGates.length, equals(3));
    expect(DduOsmData.wanaGate.name, contains('Wana Gate'));
    expect(DduOsmData.toniGate.name, contains('Toni Gate'));
    expect(DduOsmData.mermessaGate.name, contains('Mermessa Gate'));

    expect(DduOsmData.wanaGate.category, equals(BuildingCategory.gates));
    expect(DduOsmData.toniGate.category, equals(BuildingCategory.gates));
    expect(DduOsmData.mermessaGate.category, equals(BuildingCategory.gates));
  });

  test('LocationService accurately detects campus boundary and Out-of-Service condition', () {
    final locService = LocationService();

    // Wana Gate is inside campus
    expect(DduOsmData.isInsideCampus(LocationService.dduWanaGate), isTrue);

    // Far outside coordinates (e.g., Addis Ababa or Dire Dawa downtown outside campus)
    const outsidePoint = LatLng(9.60000, 41.82000);
    expect(DduOsmData.isInsideCampus(outsidePoint), isFalse);

    // Test simulation toggle
    locService.setManualCampusLocation(LocationService.dduWanaGate);
    expect(locService.isOutOfService, isFalse);

    locService.toggleOutsideCampusSimulation();
    expect(locService.isOutOfService, isTrue);

    // Reset back to inside campus
    locService.setManualCampusLocation(LocationService.dduWanaGate);
    expect(locService.isOutOfService, isFalse);
  });

  testWidgets('LocationPermissionDialog renders with explanation, highlights and buttons', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: LocationPermissionDialog(),
        ),
      ),
    );
    await tester.pump();

    // Verify Title & Description
    expect(find.text('Enable Campus Location'), findsOneWidget);
    expect(find.textContaining('Dire Dawa University'), findsWidgets);

    // Verify Value Props
    expect(find.text('Know exactly where you are in the campus'), findsOneWidget);
    expect(find.text('Fast access to Wana, Toni & Mermessa gates'), findsOneWidget);
    expect(find.text('Alerts you if you are outside campus boundaries'), findsOneWidget);

    // Verify Action Buttons
    expect(find.text('Allow Location Access'), findsOneWidget);
    expect(find.text('Explore Manually'), findsOneWidget);
  });

  test('LocationService identifies nearest building on campus and calculates distance', () {
    final locService = LocationService();

    // When at Wana Gate, nearest building should be Wana Gate
    locService.setManualCampusLocation(LocationService.dduWanaGate);
    expect(locService.nearestBuilding, isNotNull);
    expect(locService.nearestBuilding!.id, equals('ddu-gate-wana'));
    expect(locService.distanceToNearestBuildingMeters, lessThan(10.0));

    // When at Central Library coordinates, nearest building should be Library
    const libLocation = LatLng(9.62143, 41.84258);
    locService.setManualCampusLocation(libLocation);
    expect(locService.nearestBuilding, isNotNull);
    expect(locService.nearestBuilding!.id, equals('ddu-lib-01'));
    expect(locService.distanceToNearestBuildingMeters, lessThan(15.0));
  });
}
