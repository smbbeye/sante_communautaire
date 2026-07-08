import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sante_communautaire/main.dart' as app;

/// Test d'intégration validant le parcours principal de l'application :
/// ouverture -> onglet "Rendez-vous" -> création d'un nouveau rendez-vous
/// -> retour à la liste -> vérification qu'il apparaît bien "à venir".
///
/// À exécuter sur un émulateur/simulateur ou un appareil réel :
///   flutter test integration_test/parcours_rendez_vous_test.dart
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Parcours : créer un rendez-vous depuis l\'accueil', (tester) async {
    app.main();
    await tester.pumpAndSettle(const Duration(seconds: 2));

    // 1. Depuis l'accueil, on va sur l'onglet "RDV".
    await tester.tap(find.text('RDV'));
    await tester.pumpAndSettle();

    expect(find.text('Mes rendez-vous'), findsOneWidget);

    // 2. On ouvre le formulaire de création.
    await tester.tap(find.text('Nouveau rendez-vous'));
    await tester.pumpAndSettle();

    // 3. On sélectionne un centre de santé (données de démonstration).
    await tester.tap(find.byType(DropdownButtonFormField<dynamic>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Centre de santé Yoff').last);
    await tester.pumpAndSettle();

    // 4. On saisit le motif.
    await tester.enterText(find.byType(TextFormField).first, 'Consultation de suivi');

    // 5. On confirme (date/heure par défaut du sélecteur système).
    await tester.tap(find.text('Choisir une date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Choisir une heure'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Confirmer le rendez-vous'));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    // 6. Le rendez-vous nouvellement créé apparaît dans la liste "à venir".
    expect(find.text('Consultation de suivi'), findsOneWidget);
  });
}
