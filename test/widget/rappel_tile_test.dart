import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sante_communautaire/models/medicament.dart';
import 'package:sante_communautaire/widgets/rappel_tile.dart';

void main() {
  testWidgets('RappelTile déclenche onChangerPris au clic sur la case', (tester) async {
    final medicament = Medicament(
      id: 1,
      nom: 'Amoxicilline',
      dosage: '500mg',
      heure: '08:00',
      dateDebut: DateTime.now(),
      dureeJours: 5,
      prisAujourdHui: false,
    );

    bool? valeurRecue;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: RappelTile(
          medicament: medicament,
          onChangerPris: (valeur) => valeurRecue = valeur,
        ),
      ),
    ));

    expect(find.text('Amoxicilline'), findsOneWidget);
    expect(find.byType(Checkbox), findsOneWidget);

    await tester.tap(find.byType(Checkbox));
    await tester.pump();

    expect(valeurRecue, isTrue);
  });
}
