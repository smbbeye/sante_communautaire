import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sante_communautaire/models/conseil_sante.dart';
import 'package:sante_communautaire/widgets/conseil_card.dart';

void main() {
  testWidgets('ConseilCard affiche le titre et le thème du conseil', (tester) async {
    final conseil = ConseilSante(
      id: 1,
      titre: 'Hygiène et eau potable',
      theme: 'Hygiène',
      contenu: 'Faites bouillir l\'eau de boisson.',
      dateAjout: DateTime(2026, 1, 1),
    );

    var tapped = false;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ConseilCard(
          conseil: conseil,
          onTap: () => tapped = true,
        ),
      ),
    ));

    expect(find.text('Hygiène et eau potable'), findsOneWidget);
    expect(find.text('Hygiène'), findsOneWidget);

    await tester.tap(find.byKey(const Key('conseil_1')));
    await tester.pump();

    expect(tapped, isTrue);
  });
}
