import 'package:rick_and_morty_location_explorer/features/locations/data/models/location_model.dart';
import 'package:rick_and_morty_location_explorer/features/locations/presentation/widgets/location_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('LocationCard displays correct information', (WidgetTester tester) async {
    final location = LocationModel(
      id: 1,
      name: 'Earth',
      type: 'Planet',
      dimension: 'C-137',
      residents: [],
      url: '',
      created: '',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LocationCard(location: location),
        ),
      ),
    );

    expect(find.text('Earth'), findsOneWidget);
    expect(find.text('Planet'), findsOneWidget);
    expect(find.text('C-137'), findsOneWidget);
  });
}
